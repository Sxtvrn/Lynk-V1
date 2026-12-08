import processing.serial.*;
import java.util.Collections;

Serial puerto;


ArrayList<Float> alturas = new ArrayList<Float>();
ArrayList<Float> tiempos = new ArrayList<Float>();
ArrayList<Float> alturaReciente = new ArrayList<Float>();
ArrayList<Float> velocidades = new ArrayList<Float>();
ArrayList<Float> aceleraciones = new ArrayList<Float>();

int ultimoSegundo = -1;

boolean apogeoDetectado = false;
boolean contadorInit = false;
int contador2Iniciado = 0; 
boolean bloquearClick = false;
boolean alturaExportar = false;
boolean velocidadExportar  =false;
boolean botonEncendido = false;
PFont titulo;
PFont normal;
PImage backgr;
int alto = 600;
int ancho = 800;
int estado = 0;
int si_pulsado = 0;
int tiempoInicio = 0;
int tiempoReal = 0;
boolean vueloTerminado = false;
float mediaAltura = 0;
boolean resetPulsado = false;
boolean bmp_ok = false;
boolean mpu_ok = false;
boolean nrf_ok = false;
boolean servo_ok = false;

float tiempoFinal = 0;


float angleX = 0;
float angleY = 0;
float altura = 0;
float altura_max = 0;
boolean apogeo = false;
boolean led = false;

float altura_liftoff = 0;

boolean liftoff = false;
boolean liftoffReal = false;
boolean contadorIniciado = false;
int contador = 0;
int tiempoRestante = 0;
int tiempoObjetivo = 10;
float tiempoVuelo = 0;
int tiempo_s = 0;

// BACKS 
 
Boton back = new Boton(23,550,45+32,30,0,"");
Boton back2 = new Boton(30,550,20,20,0,"");
Boton back3  = new Boton(10,570,20,20,0,"");

//PRINCIPAL

Boton testSensores = new Boton(125, 180, 260, 100,3,"SENSORES");
Boton  principal = new Boton(250, 310, 300, 220,3,"LANZAMIENTO");
Boton  datos = new Boton(60, 330, 160, 160,3,"DATOS");
Boton  boton2 = new Boton(415, 180, 260, 100,3,"EYECCIÓN");
Boton  boton3 = new Boton(580, 330, 160, 160,3,"CONFIG");

//SENSORES

Boton sensores1 = new Boton(200,200,400,120,3,"TESTEAR SENSORES");
Boton sensores2 = new Boton(200, 360, 400, 120,3,"RESET");
Boton sensores3 = new Boton(200, 360, 400, 120,3,"RESETEANDO...");

//LANZAMIENTO

Boton launch = new Boton(30, 360, 200, 80,3,"LIFT OFF");

// EYECCION

Boton si = new Boton(250, 350, 300, 80,3,"EYECTAR");

//DATOS

Boton grafica_yt = new Boton(80, 220, 300, 100,3,"GRÁFICA Y/T");
Boton grafica_vt = new Boton(420, 220, 300, 100,3,"GRÁFICA V/T");
Boton grafica_at = new Boton(80, 360, 300, 100,3,"DATOS");
Boton exportar = new Boton(420, 360, 300, 100,3," GRÁFICA A/T");


boolean ok = true;
 




void setup() {
  size(800, 600,P3D);
  surface.setLocation(400, 100); // Ajusta a una posición visible

  titulo = createFont("Orbitron-Bold.ttf",64,true);
  normal = createFont("OpenSans_Condensed-Bold.ttf",64,true);
  backgr = loadImage("space.jpeg");
  puerto = new Serial(this, Serial.list()[0], 9600);  // Cambia COM4 por el tuyo
  puerto.bufferUntil('\n');

}

void draw() {
  textMode(SHAPE);
  //lights();
  background(backgr);
  smooth();
  frameRate(30);
  tittle();
  
  /*if(contadorIniciado){
          tiempo_s = (millis() - contador) / 1000;
          tiempoRestante = tiempoObjetivo - tiempo_s;}*/

  if(estado == 0){
    pantallaPrincipal();
     }
  if(estado == 1){
    sensores();
  }
  if(estado == 2){
  cohete();
  }
  if(estado == 3){
  configuracion();
  }
  if(estado == 4){
  eyeccion();
  }
  if(estado == 5){
  dats();
  }
  if(estado == 6){
    testearSensores();
  }
  if(estado == 7){
    grafica1();
  }
  if(estado == 8){
    grafica2();
  }
  if(estado == 9){
    grafica3();
  }
  if(estado == 10){
    grafica4();
  }
  
  




}

void serialEvent(Serial puerto) {
  String inData = puerto.readStringUntil('\n');
  if (inData != null) {
    println(inData);
    inData = trim(inData);
    String[] valores = split(inData, ',');
    if (valores.length >= 4) {
      angleX = float(valores[0]);
      angleY = float(valores[1]);
      altura = float(valores[2]);
      //altura_max = float(valores[3]);
      //apogeo = boolean(valores[4]);
      led = boolean(valores[3]);
      if(liftoffReal && !vueloTerminado){
        int segundoActual = floor(tiempoVuelo);
          altura_liftoff = float(valores[2]);
          tiempoVuelo = tiempo_s - 10;  
          alturaReciente.add(altura_liftoff);

                  if (segundoActual != ultimoSegundo && segundoActual >= 0) {
          alturas.add(altura_liftoff);
          tiempos.add((float) segundoActual);
          
          // Calcular velocidad si hay al menos 2 puntos
          if (alturas.size() > 1) {
            float y0 = alturas.get(alturas.size() - 2);
            float y1 = alturas.get(alturas.size() - 1);
            float t0 = tiempos.get(tiempos.size() - 2);
            float t1 = tiempos.get(tiempos.size() - 1);

            float deltaY = y1 - y0;
            float deltaT = t1 - t0;
            float velocidad = (deltaT != 0) ? deltaY / deltaT : 0;
            velocidades.add(velocidad);
          } else {
            velocidades.add(0.0);
          }
          
          // Calcular aceleración si hay al menos 2 velocidades
          if (velocidades.size() > 1) {
            float v0 = velocidades.get(velocidades.size() - 2);
            float v1 = velocidades.get(velocidades.size() - 1);
            float t0 = tiempos.get(tiempos.size() - 2);
            float t1 = tiempos.get(tiempos.size() - 1);

            float deltaV = v1 - v0;
            float deltaT = t1 - t0;
            float aceleracion = (deltaT != 0) ? deltaV / deltaT : 0;
            aceleraciones.add(aceleracion);
          } else {
            aceleraciones.add(0.0);
          }

          ultimoSegundo = segundoActual;
        }
          
          if(alturaReciente.size() > 150){
            alturaReciente.remove(0);
          }
          if(verificarEstabilidad() && tiempoVuelo > 20){
            vueloTerminado = true;
            tiempoFinal = tiempoVuelo;
            
          
          
          }
      }
    }
  }
}


void mousePressed() {
  
    if (bloquearClick) return;  

  
  if(estado == 0){
    if(testSensores.click()){
      estado = 1;
      bloquearClick = true;
      return;
    }
    if(principal.click()){
      estado = 2;
      bloquearClick = true;
      return;
    }
    if(boton3.click()) {
      estado = 3;

    }
    if(boton2.click()){
      estado = 4;
 
    }
     if(datos.click()) {
      estado = 5;
      bloquearClick = true;
      return;
    }
  }
  
  if (estado == 1) {
    if(sensores1.click()) {
      estado = 6;
      bloquearClick = true;
      return;
    }
    if(sensores2.click()) {
      tiempoInicio = millis();
      resetPulsado = true;
      bloquearClick = true;
      return;
    }
    if (back.click()) {
      estado = 0;
      bloquearClick = true;
      return;
    }}
  
  if(estado == 2){
     if(launch.click()){
       liftoff = true;
       puerto.write("liftoff\n");
        contador = millis();
          contadorIniciado = true;
       bloquearClick = true;
       return;
     }
         if (back.click()) {
      estado = 0;

    }
  }
  if(estado == 4){
  
    if(si.click()){
    si_pulsado++;
      if(si_pulsado%2 == 0){
        puerto.write("reposicion\n");
        println("servo desactivado");
        } else{
         puerto.write("eyeccion\n");
         println("servo activado");
       }
    }
    if (back.click()) {
      estado = 0;
    }
   }
   
   if(estado == 5){
   
     if(back.click()){estado = 0;}
     if(grafica_yt.click()){
       estado = 7;
       bloquearClick = true;
        return;
      }
      if(grafica_vt.click()){
       estado = 8;
       bloquearClick = true;
        return;
      }
      if(grafica_at.click()){
       estado = 9;
       bloquearClick = true;
        return;
      }
      if(exportar.click()){
        estado = 10;
       bloquearClick = true;
        return;
      }
 }
   
   if(estado == 6){

    if (back.click()) {
      estado = 1;
    }
   }
   if(estado == 7){
        if(back3.click()){estado = 5;}
   }
   if(estado == 8){
        if(back3.click()){estado = 5;}
   }
   if(estado == 9){
        if(back3.click()){estado = 5;}
   }
   if(estado == 10){
        if(back3.click()){estado = 5;}
   }
  
}
void mouseReleased() {
  bloquearClick = false;  // Se desbloquea cuando sueltas el ratón
}

void eyeccion(){
  back.dibujarBack();
  textSize(30);
  fill(255);
  puerto.write("modo_receptor\n");
  text("¿EYECTAR NOSE CONE?",400,250);
  
  if(si_pulsado%2 == 0){
  si.dibujarBoton();
  
  }
  
  else{
    
  si.dibujarBotonPulsado();
  servo_ok = true;
  }
  
  

}

void tittle(){
  textFont(titulo);
  textAlign(CENTER, CENTER);
  textSize(120);
  fill(0,255,150, 100);  // sombra negra semitransparente
  text("SXTVRN", ancho/2 +4, 75+4);
  fill(0, 255, 200);  // cian eléctrico
  text("SXTVRN",ancho/2,75);
}

void pantallaPrincipal(){

  textFont(normal);
  textSize(30);
  
  testSensores.dibujarBoton();
  principal.dibujarBoton();
  datos.dibujarBoton();
  boton2.dibujarBoton();
  boton3.dibujarBoton();

}

void sensores(){
    sensores1.dibujarBoton();
    back.dibujarBack();
       
    if(resetPulsado){
      tiempoReal = millis() - tiempoInicio;
      if(tiempoReal > 1000){
      sensores2.dibujarBoton();
      }else{
      sensores3.dibujarBotonPulsado();
      puerto.write("reset\n");
        }
    }
    else{sensores2.dibujarBoton();}
    
}

void testearSensores(){
      back.dibujarBack();
  fill(255);
  textSize(28);
  text("BMP (altura)", 180,230);
  text("MPU (giroscopio)", 180,400);
  text("NRF (trasmision)", 590,230);
  text("SERVO (eyección)", 590,400);
  if(bmp_ok){dibujarCuadradoVerde(160,260,40,40);}else{dibujarCuadradoRojo(160,270,40,40);}
  if(mpu_ok){dibujarCuadradoVerde(160,440,40,40);}else{dibujarCuadradoRojo(160,440,40,40);}
  if(nrf_ok){dibujarCuadradoVerde(570,260,40,40);}else{dibujarCuadradoRojo(570,270,40,40);}
  if(servo_ok){dibujarCuadradoVerde(570,440,40,40);}else{dibujarCuadradoRojo(570,440,40,40);}
}



boolean verificarEstabilidad() {
  if (alturaReciente.size() < 150) return false;

  float min = Collections.min(alturaReciente);
  float max = Collections.max(alturaReciente);

  return (max - min) < 2; // si tenemos menos de 2 metros de diferencia entre los datos ya sabemos que ha acabado
}


void dats(){
      back.dibujarBack();
      grafica_yt.dibujarBoton();
      grafica_vt.dibujarBoton();
      grafica_at.dibujarBoton();
      exportar.dibujarBoton();
}
void grafica1(){
  graficaAltura_Tiempo_Datos();
  back3.dibujarBack2();
}
void grafica2(){
  graficaVelocidad_Tiempo_Datos();
  back3.dibujarBack2();
}
void grafica3(){
  fill(255);
  textSize(30);
  textAlign(LEFT,CENTER);
  text("○- Altura: " + nf(altura, 1, 2) + " m", 50,180); // Mostrar altura
  text("○- Altura MAX: " + nf(altura_max, 1, 2) + " m", 50, 240); // Mostrar altura
  text("○- Eje Y: " + nf(angleY, 1, 2) + " m", 50, 300); // Mostrar altura
  text("○- Eje X: " + nf(angleX, 1, 2) + " m", 50, 360); // Mostrar altura
  
  back3.dibujarBack2();
}

void grafica4(){
    graficaAceleracion_Tiempo_Datos();

  back3.dibujarBack2();


}
void detectarApogeo(){
  if(!apogeoDetectado && altura_max > altura+4 && tiempoVuelo >7){
  apogeoDetectado = true;
  }
}

void cohete(){
 back.dibujarBack();
   puerto.write("modo_emisor\n");
    pushMatrix();
    translate(400,300);
    rotateX(radians(angleX));
    rotateY(0);
    rotateZ(radians(angleY));  // No usamos Z
    dibujarCohete();
    popMatrix();
    mostrarDatos();
    graficaAngulos();
    graficaAltura_Tiempo();
    calcularAlturaMax();
     
     if(liftoff == false){
     launch.dibujarBoton();
     }
       
     else{
     launch.dibujarBotonPulsado();
    
        if(liftoff && !contadorIniciado){

        }
        
        if(contadorIniciado){
          tiempo_s = (millis() - contador) / 1000;
          tiempoRestante = tiempoObjetivo - tiempo_s;
        
          if(tiempoRestante <= 0){
            stroke(255,255,0);
            strokeWeight(10);
            textSize(80);
            textAlign(LEFT,CENTER);
            
            if(vueloTerminado){
                fill(255,0,0);
                text("FIN",50,500);
                if(!alturaExportar){
                exportarDatos();
                alturaExportar = true;
                }
              
            }
            else{
                fill(0,255,0);
                text("LIFT OFF",30,500);
                liftoffReal  =true;
                
            }
                
         
          }
        
          else{
            stroke(255, 255, 0);      // Amarillo
            strokeWeight(6);
            fill(255);
            textSize(100);
            text(tiempoRestante,130,500);
          }
         }
       if(liftoffReal){
        // puerto.write("liftoff\n");
         textSize(20);
          text("TIEMPO DE VUELO: " + nf(tiempoVuelo,1,0) + " s",300,580);
          detectarApogeo();
          if(apogeoDetectado){
            if(!contadorInit){
             contador2Iniciado = millis();
             contadorInit = true;
            }
           
           int tiempoRes = 5000 - (millis() - contador2Iniciado);
           
          textSize(36);
          textAlign(CENTER,CENTER);
          fill(255,165,0);
          text("APOGEO\nDETECTADO", 700,540);
    

          if(tiempoRes >=0){
            textSize(32);
          fill(255);
                    text("EYECCION PARACAIDAS: " + tiempoRes/1000 + " s",410,540);

          }else{
            fill(0,255,0);
            textSize(40);
                    text("PARACAIDAS EYECTADO!",400,540);

          
          }

          
          }
    
       }
     }
 }
  



void configuracion(){

fill(255);
text("Umbral de apogeo: ",400,300);


}


void calcularAlturaMax(){
  if(altura > altura_max){
  altura_max = altura;
  }
}

void mostrarDatos(){
  fill(255);
  textSize(18);
  textAlign(LEFT,CENTER);
  
  text("Altura: " + nf(altura, 1, 2) + " m", 540,160); // Mostrar altura
  text("Altura MAX: " + nf(altura_max, 1, 2) + " m", 540, 180); // Mostrar altura
  text("Eje Y: " + nf(angleY, 1, 2) + " m", 20, 170); // Mostrar altura
  text("Eje X: " + nf(angleX, 1, 2) + " m", 20, 190); // Mostrar altura
  

}


void dibujarCohete(){
  strokeWeight(0.5);
  stroke(0);

// Cuerpo del cohete
  fill(255, 0, 0);
  cylinder(20, 300);

  // Cono superior
  translate(0, -150, 0);
  fill(200);
  cone(20, 100);
    rotateZ(HALF_PI); 
  translate(270, 0 ,0);
  drawSlantedFin(60,-60,2,50,20);
     rotateZ(PI); 
  drawSlantedFin(60,-60,2,-50,20);
  rotateX(HALF_PI);
  drawSlantedFin(60,-60,2,-50,20);
  rotateX(PI);
  drawSlantedFin(60,-60,2,-50,20);
}

void cylinder(float r, float h) {
  int sides = 24;
  float angle = TWO_PI / sides;
  beginShape(QUAD_STRIP);
  for (int i = 0; i <= sides; i++) {
    float x = cos(angle * i) * r;
    float z = sin(angle * i) * r;
    vertex(x, -h/2, z);
    vertex(x, h/2, z);
  }
  endShape();

  // Tapas
  for (int j = -1; j <= 1; j += 2) {
    beginShape(TRIANGLE_FAN);
    vertex(0, j*h/2, 0);
    for (int i = 0; i <= sides; i++) {
      float x = cos(angle * i) * r;
      float z = sin(angle * i) * r;
      vertex(x, j*h/2, z);
    }
    endShape();
  }
}

void cone(float r, float h) {
  int sides = 24;
  float angle = TWO_PI / sides;

  beginShape(TRIANGLE_FAN);
  vertex(0, -h, 0); // Punta
  for (int i = 0; i <= sides; i++) {
    float x = cos(angle * i) * r;
    float z = sin(angle * i) * r;
    vertex(x, 0, z);
  }
  endShape();
}

void drawSlantedFin(float width, float height, float thickness, float slantOffset,int pos) {
  beginShape(QUADS);
  
  // Parte frontal
  vertex(-width/2, pos, -thickness/2);                            // abajo atrás
  vertex(width/2, pos, -thickness/2);                             // abajo adelante
  vertex(width/2 + slantOffset, -height, -thickness/2);         // arriba adelante desplazado
  vertex(-width/2 + slantOffset, -height, -thickness/2);        // arriba atrás desplazado

  // Parte trasera
  vertex(-width/2, pos, thickness/2);
  vertex(width/2, pos, thickness/2);
  vertex(width/2 + slantOffset, -height, thickness/2);
  vertex(-width/2 + slantOffset, -height, thickness/2);

  // Lateral 1
  vertex(-width/2, pos, -thickness/2);
  vertex(-width/2, pos, thickness/2);
  vertex(-width/2 + slantOffset, -height, thickness/2);
  vertex(-width/2 + slantOffset, -height, -thickness/2);

  // Lateral 2
  vertex(width/2, pos, -thickness/2);
  vertex(width/2, pos, thickness/2);
  vertex(width/2 + slantOffset, -height, thickness/2);
  vertex(width/2 + slantOffset, -height, -thickness/2);

  // Superior
  vertex(-width/2 + slantOffset, -height, -thickness/2);
  vertex(width/2 + slantOffset, -height, -thickness/2);
  vertex(width/2 + slantOffset, -height, thickness/2);
  vertex(-width/2 + slantOffset, -height, thickness/2);

  // Inferior
  vertex(-width/2, pos, -thickness/2);
  vertex(width/2, pos, -thickness/2);
  vertex(width/2, pos, thickness/2);
  vertex(-width/2, pos, thickness/2);

  endShape();
}


void graficaAltura_Tiempo_Datos(){

  //160 DE ALTO Y 250 DE ANCHO
  pushMatrix();
  translate(50, 550);  // ORIGEN
  fill(140,80);
  rect(0,0,700,-400);

    pushMatrix();
    
    fill(250);
    textAlign(CENTER,CENTER);
      textSize(16);
    text("400",-24,-(400/4)*4);
    text("300",-24,-(400/4)*3);
    text("200",-24,-(400/4)*2);
    text("100",-24,-(400/4));
    text("0",-7,7);

    if(vueloTerminado){
    text(nf(tiempoFinal,1,0),350,-200);
    }
    else{    //text(nf(tiempoVuelo,1,0),700,20);
}

    textSize(22);
    text("GRAFICA y/t",350,-410);
        textSize(16);

    text("Tiempo (s) ",350,30);
    rotate(-HALF_PI);
    text("Altura (m) ",500,-30);
    popMatrix();
    strokeWeight(2);
  stroke(255);
  noFill();

  // Ejes
  stroke(255);
  line(0, 0, 700, 0);    // eje X
  line(0, 0, 0, -400);   // eje Y

  // Dibujar la curva
  stroke(0, 255, 0);
  noFill();
  beginShape();
  
  for (int i = 0; i < alturas.size(); i++) {
    float t = tiempos.get(i);
    float h = alturas.get(i);
    
    float x = map(t, 0, tiempoVuelo, 0, 700);       // Escala tiempo (ajustá 10 por tiempo máximo esperado)
    float y = map(h, 0, 4, 0, 400);      // Escala altura (ajustá 300 por altura máxima)
    vertex(x, -y);  // Negativo porque Y en pantalla crece hacia abajo
    
    
    
    
  }
  endShape();

  popMatrix();
}
void graficaVelocidad_Tiempo_Datos(){

  pushMatrix();
  translate(50, 550);  // ORIGEN
  fill(140,80);
  rect(0,0,700,-400);

    pushMatrix();
    
    fill(250);
    textAlign(CENTER,CENTER);
      textSize(16);
   // text("400",-24,-(400/)*4);
    text("300",-24,-(400/3)*3);
    text("200",-24,-(400/3)*2);
    text("100",-24,-(400/3));
    text("0",-7,7);

    if(vueloTerminado){
    text(nf(tiempoFinal,1,0),350,-200);
    }
    else{    //text(nf(tiempoVuelo,1,0),700,20);
}

    textSize(22);
    text("GRAFICA y/t",350,-410);
        textSize(16);

    text("Tiempo (s) ",350,30);
    rotate(-HALF_PI);
    text("Velocidad (m/s) ",500,-30);
    popMatrix();
    strokeWeight(2);
  stroke(255);
  noFill();

  // Ejes
  stroke(255);
  line(0, 0, 700, 0);    // eje X
  line(0, 0, 0, -400);   // eje Y

  // Dibujar la curva
  stroke(0, 255, 0);
  noFill();
  beginShape();
  
  for (int i = 0; i < alturas.size(); i++) {
    
    float velocidad = calcularVelocidad(i);
    float t = tiempos.get(i);
    
    float x = map(t, 0, tiempoVuelo, 0, 700);       // Escala tiempo (ajustá 10 por tiempo máximo esperado)
    float y = map(velocidad, 0, 4, 0, 400);      // Escala altura (ajustá 300 por altura máxima)
    vertex(x, -y);  // Negativo porque Y en pantalla crece hacia abajo
    
    
    
    
  }
  endShape();

  popMatrix();
}

void graficaAceleracion_Tiempo_Datos(){

  pushMatrix();
  translate(50, 550);  // ORIGEN
  fill(140,80);
  rect(0,0,700,-400);

    pushMatrix();
    
    fill(250);
    textAlign(CENTER,CENTER);
      textSize(16);
    text("200",-24,-(400));
    text("150",-24,-(300));
    text("100",-24,-200);
    text("50",-24,-100);
    text("0",-7,7);

    if(vueloTerminado){
    text(nf(tiempoFinal,1,0),350,-200);
    }
    else{    //text(nf(tiempoVuelo,1,0),700,20);
}

    textSize(22);
    text("GRAFICA y/t",350,-410);
        textSize(16);

    text("Tiempo (s) ",350,30);
    rotate(-HALF_PI);
    text("Aceleracion (m/s2) ",500,-30);
    popMatrix();
    strokeWeight(2);
  stroke(255);
  noFill();

  // Ejes
  stroke(255);
  line(0, 0, 700, 0);    // eje X
  line(0, 0, 0, -400);   // eje Y

  // Dibujar la curva
  stroke(0, 255, 0);
  noFill();
  beginShape();
  
  for (int i = 1; i < velocidades.size(); i++) {
    
    float aceleracion = calcularAceleracion(i);
    float t = tiempos.get(i);
    
    float x = map(t, 0, tiempoVuelo, 0, 700);       // Escala tiempo (ajustá 10 por tiempo máximo esperado)
    float y = map(aceleracion, 0, 4, 0, 400);      // Escala altura (ajustá 300 por altura máxima)
    vertex(x, -y);  // Negativo porque Y en pantalla crece hacia abajo
    
    
    
    
  }
  endShape();

  popMatrix();
}

float calcularVelocidad(int i) {
  if (i <= 0 || i >= alturas.size()) return 0;  // Evitar índice fuera de rango
  float delta_y = alturas.get(i) - alturas.get(i - 1);
  float delta_t = tiempos.get(i) - tiempos.get(i - 1);
  if (delta_t == 0) return 0;
  return delta_y;
}


float calcularAceleracion(int i) {
  if (i <= 0 || i >= velocidades.size()) return 0;  // Igual aquí
  float delta_v = velocidades.get(i) - velocidades.get(i - 1);
  float delta_t = tiempos.get(i) - tiempos.get(i - 1);
  if (delta_t == 0) return 0;
  return delta_v;
}


void graficaAltura_Tiempo(){

  //160 DE ALTO Y 250 DE ANCHO
  pushMatrix();
  translate(520, 400);  // ORIGEN
    pushMatrix();
  
    
    fill(250);
    textAlign(CENTER,CENTER);
      textSize(8);
    text("400",-14,-(160/4)*4);
    text("300",-14,-(160/4)*3);
    text("200",-14,-(160/4)*2);
    text("100",-14,-(160/4));
    text("0",-7,7);

    textSize(12);
    text("GRAFICA y/t",110,-190);
    text("Tiempo (s) ",110,30);
    rotate(-HALF_PI);
    text("Altura (m) ",85,-38);
    popMatrix();
  stroke(255);
  noFill();
  //rect(0, -100, 200, 100); // Marco

  // Ejes
  stroke(255);
  line(0, 0, 250, 0);    // eje X
  line(0, 0, 0, -160);   // eje Y

  // Dibujar la curva
  stroke(0, 255, 0);
  noFill();
  beginShape();
  
//  if(liftoff && tiempoVuelo > 20 && media < )
  for (int i = 0; i < alturas.size(); i++) {
    float t = tiempos.get(i);
    float h = alturas.get(i);
    float x = map(t, 0, tiempoVuelo, 0, 250);       // Escala tiempo (ajustá 10 por tiempo máximo esperado)
    float y = map(h, 0, 4, 0, 160);      // Escala altura (ajustá 300 por altura máxima)
          

    vertex(x, -y);  // Negativo porque Y en pantalla crece hacia abajo
  
  }
    endShape();
  

  popMatrix();
}
void graficaAngulos(){
  
  
  translate(0,0);
  strokeWeight(1);
  stroke(255);
  line(20,270,140,270);   // Eje Y
  line(80,270+60,80,270-60);  // Eje X

  float x = map(angleY, -180, 180, 20, 140);
  float y = map(angleX, -180, 180, 270+60, 270-60);
  
  fill(0, 250, 0);
  noStroke();
  ellipse(x,y, 8, 8);


}

void dibujarCuadradoVerde(int x,int y,int w,int h){
fill(0,255,0);
rect(x,y,w,h,4);
}

void dibujarCuadradoRojo(int x, int y, int w,int h){
fill(255,0,0);
rect(x,y,w,h,4);
}

class Boton{
  int x,y,anc,alt,stroke;
  String texto;
  
  Boton(int x,int y,int anc,int alt,int stroke,String texto){
  this.x = x;
  this.y = y;
  this.anc = anc;
  this.alt = alt;
  this.texto = texto;
  this.stroke = stroke;
  }
  
  void dibujarBack(){
    strokeWeight(0);
    fill(255);
    rect(45,560,32,10);
    triangle(45,550,45,580,25,565);
  
  }
  
    void dibujarBack2(){
    strokeWeight(0);
    fill(255);
    circle(20,580,20);
  
  }
  
  void dibujarBoton(){
    if(click()){
      fill(180,0,0,200);
    }
    else{
    fill(255,0,0,200);
    }
    stroke(255,170,0);
    strokeWeight(stroke);
    rect(x,y,anc,alt,12);
    textFont(normal);
    textSize(28);
    textAlign(CENTER,CENTER);
    fill(220);
    text(texto,x+anc/2,y+alt/2);
  }
  void dibujarBotonPulsado(){

    fill(0,255,0,200);
    stroke(255,170,0);
    strokeWeight(stroke);
    rect(x,y,anc,alt,12);
    textFont(normal);
    textSize(28);
    textAlign(CENTER,CENTER);
    fill(220);
    text(texto,x+anc/2,y+alt/2);
  }
  boolean click(){
  
   if(mouseX > x && mouseX < x+anc && mouseY > y && mouseY < y+alt)return true;
   else return false;
  }

}

void exportarDatos() {
  String[] lineas = new String[alturas.size()];
  for (int i = 0; i < alturas.size(); i++) {
    float tiempo = tiempos.get(i);
    float altura = alturas.get(i);
    float velocidad =velocidades.get(i);
    float aceleracion = aceleraciones.get(i);
float velRedondeada = floor(velocidad * 10) / 10.0;
    float aceRedondeada = floor(aceleracion* 10) / 10.0;


    lineas[i] = tiempo + "," + altura + "," + velRedondeada + "," + aceRedondeada;
  }
  saveStrings("datosVuelo.csv", lineas);
}
