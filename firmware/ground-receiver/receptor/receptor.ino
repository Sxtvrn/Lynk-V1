#include <SPI.h>
#include <RH_NRF24.h>	
#include <Adafruit_NeoPixel.h>

#define PIN 6   //TIRA      
#define NUM_LEDS 8    

int uno = 0;
Adafruit_NeoPixel tira(NUM_LEDS, PIN, NEO_GRB + NEO_KHZ800);
RH_NRF24 nrf24;		// y pin digital numero 8 para CE
String inputCommand = "";
String str_altura;
String str_datos;
String str_ang_x;	
String str_ang_y;	
String str_altura_max;
String str_apogeo;
String str_liftoff;
String str_mpu_ok;
String str_bmp_ok;

bool inicioVuelo = false;
int cont = 0;
bool cuentaAtras = false;
float tiempo;
bool liftOff = false;
int botonPulsado = 0;

void setup() 
{
  Serial.begin(9600);	
  
  pinMode(4,INPUT_PULLUP);
  pinMode(5,OUTPUT);
  pinMode(3,OUTPUT);
  tira.begin();

  for(int i = 0; i <= NUM_LEDS; i++) {
    tira.setPixelColor(i, tira.Color(255, 0, 0)); // Rojo
  }
  tira.show();
  if (!nrf24.init())
    Serial.println("fallo de inicializacion");
  if (!nrf24.setChannel(2))	
    Serial.println("fallo en establecer canal");
  if (!nrf24.setRF(RH_NRF24::DataRate250kbps, RH_NRF24::TransmitPower0dBm)) 
    Serial.println("fallo en opciones RF"); 			
  else{Serial.println("Receptor Incializado");}	   
}

void loop()
{

    uint8_t buf[64];			// buffer de 5 posiciones
    uint8_t buflen = sizeof(buf);	// obtiene longitud del buffer

    botonPulsado = digitalRead(4);
    if(botonPulsado == 0 && !liftOff){
        liftOff = true;
    }

    
    //MODO RECEPTOR

    if (nrf24.recv(buf, &buflen))	// si hay informacion valida disponible
    { 

        if(inicioVuelo){

          //ACTIVAMOS EL TRANSISTOR PARA EL IGNITER

            digitalWrite(3,HIGH);
        }

        if(liftOff){ //SI OBTENMOS EL COMANDO DESPEGUE DESDE PROCESSING, EMPIEZA LA CUENTA ATRAS

          if(!cuentaAtras){
          tiempo = millis();
          cuentaAtras = true;
        }

        float tiempoRest = (10000 - (millis() - tiempo))/1000;

    for (int i = 0; i < 8; i++) {
      //VAMOS CAMBIANDO A NARANJE LOS LEDS POR CADA SEGUNDO
        if (tiempoRest <= (8 - i) && tiempoRest >0) {
            tira.setPixelColor(i, tira.Color(255, 120, 0)); // NARANJA
        }
    }
    if (tiempoRest <= 0) {
      inicioVuelo = true;
        for (int i = 0; i < 8; i++) {
            tira.setPixelColor(i, tira.Color(0, 255, 0)); // Verde
        }
    }
    tira.show();
    }

      if(uno == 0){
        Serial.println("Emisor OK!");
        delay(1000);
        uno++;
      }
      
      if (buflen < sizeof(buf)) {
        buf[buflen] = '\0';  // Agregamos el null terminator
      } else {
        buf[sizeof(buf) - 1] = '\0';  // Por seguridad
      }
        str_datos = String((char*)buf);  // convierte buffer a String

        int index1 = str_datos.indexOf(',');                  // primera coma
        int index2 = str_datos.indexOf(',', index1 + 1);      // segunda coma

      if (index1 > 0 && index2 > index1) {
          str_ang_x = str_datos.substring(0, index1);
          str_ang_y = str_datos.substring(index1 + 1, index2);
          str_altura = str_datos.substring(index2 + 1);}




      Serial.print(str_ang_x);	
      Serial.print(",");
      Serial.print(str_ang_y);	
      Serial.print(",");
      Serial.print(str_altura);
      Serial.print(",");
      Serial.println(liftOff);

    } //FIN MODO RECEPTOR

      if (Serial.available() > 0) {
    char c = Serial.read();
    if (c == '\n') {
      // Comando completo recibido
      inputCommand.trim();

      if (inputCommand == "liftoff") {
        
        liftOff = true;

      }
      if (inputCommand == "eyeccion") {

        const char* mensaje = "eyeccion";
        nrf24.send((uint8_t*)mensaje, strlen(mensaje));
        nrf24.waitPacketSent();
        
      }
     if (inputCommand == "reposicion") {

        const char* mensaje3 = "reposicion";
        nrf24.send((uint8_t*)mensaje3, strlen(mensaje3));
        nrf24.waitPacketSent();
             digitalWrite(5, HIGH); // enciende LED
      }
      if (inputCommand == "modo_emisor") {
       const char* mensaje1 = "modo_emisor";
        nrf24.send((uint8_t*)mensaje1, strlen(mensaje1));
        nrf24.waitPacketSent();
      }
      if (inputCommand == "modo_receptor") {
       
       const char* mensaje2 = "modo_receptor";
        nrf24.send((uint8_t*)mensaje2, strlen(mensaje2));
        nrf24.waitPacketSent();
      }

      if (inputCommand == "reset") {
       
       const char* mensaje4 = "reset";
        nrf24.send((uint8_t*)mensaje4, strlen(mensaje4));
        nrf24.waitPacketSent();
      }

      // Limpia para el próximo comando
      inputCommand = "";
    } else {
      inputCommand += c;
    }
  }
}