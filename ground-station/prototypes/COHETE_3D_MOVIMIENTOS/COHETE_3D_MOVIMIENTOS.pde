import processing.serial.*;

Serial myPort;
float angleX = 0;
float angleY = 0;
float altura = 0;
float altura_max = 0;
boolean apogeo = false;

void setup() {
  size(800, 800, P3D);
  println(Serial.list());  // Muestra puertos disponibles. Solo necesitas la primera vez
  myPort = new Serial(this, Serial.list()[0], 9600);  // Cambia el índice si es necesario
  myPort.bufferUntil('\n');
}

void draw() {
  background(0);
  lights();
  
  fill(255);
  textSize(20);
  translate(width/2, height/2, 0);
  
  text("Altura: " + nf(altura, 1, 2) + " m", -380,-350); // Mostrar altura
  text("Altura MAX: " + nf(altura_max, 1, 2) + " m", -380, -330); // Mostrar altura
  text("Eje Y: " + nf(angleY, 1, 2) + " m", -380, -280); // Mostrar altura
  text("Eje X: " + nf(angleX, 1, 2) + " m", -380, -300); // Mostrar altura 

  //translate(width/2, height/2, 0);

  rotateX(radians(angleX));
  rotateY(0);
  rotateZ(radians(angleY));  // No usamos Z

  drawRocket();
}

void serialEvent(Serial myPort) {
  String inData = myPort.readStringUntil('\n');
  if (inData != null) {
    println(inData);
    inData = trim(inData);
    String[] valores = split(inData, ',');
    if (valores.length == 5) {
      angleX = float(valores[0]);
      angleY = float(valores[1]);
      altura = float(valores[2]);
      altura_max = float(valores[3]);
      apogeo = boolean(valores[4]);
    }
  }
}


void drawRocket() {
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

// Funciones para figuras 3D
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
