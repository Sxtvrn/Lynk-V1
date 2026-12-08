#include <Adafruit_BMP280.h>
#include <SPI.h>	
#include <RH_NRF24.h>	
#include "I2Cdev.h"
#include "MPU6050.h"
#include "Wire.h"
#include <Servo.h>

MPU6050 sensor;
Adafruit_BMP280 bmp; 
Servo servo;

bool modoEmisorActivado = false;
float altura_inicial = 0;
float altura_relativa = 0;
float altura_actual = 0;
float altura_max = 0;
float altura_prev = 0;
bool apogeo_detectado = false;

int ax, ay, az;
int gx, gy, gz;

long tiempo_prev;
float dt;
float ang_x, ang_y;
float ang_x_prev, ang_y_prev;

// ANGULOS FILTRADOS

float ang_roll = 0.0;
float ang_pitch = 0.0;

RH_NRF24 nrf24;
String str_datos;

void setup() 
{
  Serial.begin(9600);	
  Wire.begin();
  servo.attach(3);
  pinMode(4,OUTPUT); //LED DE LA PLACA
  digitalWrite(4,HIGH);
  servo.write(40); // Posicion incial del servo

  //NRF

  if (!nrf24.init())		
    Serial.println("fallo de inicializacion");
  if (!nrf24.setChannel(2))	// si falla establecer canal
    Serial.println("fallo en establecer canal");
  if (!nrf24.setRF(RH_NRF24::DataRate250kbps, RH_NRF24::TransmitPower0dBm)) // si falla opciones 
    Serial.println("fallo en opciones RF");

 // TEST DE SENSORES //

  //MPU6050

  sensor.initialize();  
  if (sensor.testConnection()) {
    Serial.println("\n\nMPU OK");
    delay(300);
   }else Serial.println("Error al iniciar el giroscopio");

  //BMP280

  if (!bmp.begin(0x76)) {
    Serial.println("Error al inciar el altímetro");
    while (1);   // sin altímetro no se continúa
  } else {
    Serial.println("BMP OK");
    delay(300);
  }

    //ESTABLECEMOS ALTURA INCIAL A CERO

    delay(500);
    altura_inicial = bmp.readAltitude(1013.25);
    Serial.print("Altura base establecida en: ");
    Serial.print(altura_inicial);
    Serial.println(" m");
    delay(500);
        Serial.println("MODO RECEPTOR ACTIVO");

}

void loop()
{
 

      uint8_t buf[32];
      uint8_t buflen = sizeof(buf);

      if (nrf24.recv(buf, &buflen)) {
        buf[buflen] = '\0';
        String comandoRecibido = String((char*)buf);
        comandoRecibido.trim();

        if (comandoRecibido == "modo_receptor") {
          modoEmisorActivado = false;
         // Serial.println("Modo Receptor recibido en medio del modo emisor");
          return; // salir del loop para volver a modo receptor
        }
      }

    //**********    MPU 6050    ************

    // Leer las aceleraciones y velocidades angulares

    sensor.getAcceleration(&ax, &ay, &az);
    sensor.getRotation(&gx, &gy, &gz);
    dt = (millis()-tiempo_prev)/1000.0;
    tiempo_prev=millis();

//  PRIMERO BUSCAMO NUESTRO EJE EN EL QUE HAY 1G (EJE VERTICAL)

int16_t axAbs = abs(ax), ayAbs = abs(ay), azAbs = abs(az);
enum {UP_X, UP_Y, UP_Z} up;
if (axAbs >= ayAbs && axAbs >= azAbs) up = UP_X;
else if (ayAbs >= axAbs && ayAbs >= azAbs) up = UP_Y;
else up = UP_Z;

// MAPEAMOS LAS NUEVAS VARIABLES

float axv, ayv, azv;       // acelerómetros remapeados
float gxv, gyv, gzv;       // giros remapeados (mismos ejes virtuales)

switch (up) {
  case UP_X:
    // X físico es vertical -> pásalo a Z virtual
    azv = ax;  ayv = ay;  axv = az;   // permuta para tener Zv “arriba”
    gzv = gx;  gyv = gy;  gxv = gz;   // misma permuta para gyro
    break;
  case UP_Y:
    // Y físico es vertical
    azv = ay;  ayv = az;  axv = ax;
    gzv = gy;  gyv = gz;  gxv = gx;
    break;
  case UP_Z:
  default:
    // Caso “normal” (Z físico ya es vertical)
    azv = az;  ayv = ay;  axv = ax;
    gzv = gz;  gyv = gy;  gxv = gx;
    break;
}


const float RAD2DEG = 57.2957795f;
float accel_roll  = atan2(ayv, azv) * RAD2DEG;                     
float accel_pitch = atan2(-axv, sqrtf(ayv*ayv + azv*azv)) * RAD2DEG; 

ang_roll  = 0.98f * (ang_roll  + (gxv / 131.0f) * dt) + 0.02f * accel_roll;
ang_pitch= 0.98f * (ang_pitch + (gyv / 131.0f) * dt) + 0.02f * accel_pitch;
  

  if(!modoEmisorActivado){
    uint8_t buf[64];			// buffer de 5 posiciones
    uint8_t buflen = sizeof(buf);	// obtiene longitud del buffer

    if (nrf24.recv(buf, &buflen)) {
      buf[buflen] = '\0'; // aseguramos que sea string
      String comandoRecibido = String((char*)buf);

      if (comandoRecibido == "eyeccion") {
        servo.write(140); 
        Serial.println("Servo activado por eyección");
      }
      if (comandoRecibido == "reposicion") {
        servo.write(40); 
        Serial.println("Servo Reposicionado");
      }
      if (comandoRecibido == "modo_emisor") {
        modoEmisorActivado = true;
        //Serial.println("Modo Emisor ON");
        delay(300);
      }
      if (comandoRecibido == "reset") {
          asm volatile ("jmp 0"); // Reinicia el Arduino
          Serial.println("resetenado...");
          delay(200);
      }
    }
  }
  else{

  
   //****************    BMP280    ***************
  
    altura_actual = bmp.readAltitude(1013.25);
    altura_relativa = altura_actual - altura_inicial;

    // Actualizar altura máxima
    if (altura_relativa > altura_max) {
      altura_max = altura_relativa;
    }

    //DETECCION DE APOGEO

    if (!apogeo_detectado && altura_max > altura_relativa + 5) {
      Serial.println("APOGEO DETECTADO");
      servo.write(10);
      delay(500);
      servo.write(90);
      apogeo_detectado = true;
    }

   //*******   CONVERSION A STRING PARA ENVIARLOS **********

    //str_ang_x = 	
    //str_ang_y = 		
    //str_altura = 
    //str_altura_max = String(altura_max,1);
    //str_apogeo = String(apogeo_detectado);
   // str_mpu_ok = String(MPU_OK);
   // str_bmp_ok = String(BMP_OK);

  //***********   PRINT   ***********

   /*Serial.print("Alt: ");
    Serial.print(altura_relativa);
    //Serial.print(" m  ");
    Serial.print("\tA.máx: ");
    Serial.print(altura_max);
    //Serial.print(" m  ");
    Serial.print("\tAPOGEO: ");
    Serial.print(apogeo_detectado);
    Serial.print("\tRot X:  ");
    Serial.print(ang_x); 
    Serial.print("\tRot en Y: ");
    Serial.print(ang_y);*/

    str_datos = String(ang_roll,1) + "," + String(ang_pitch,1) + "," + String(altura_relativa,1);/* +  "," + str_altura_max + "," + str_apogeo;//+ "," + str_mpu_ok + "," + str_bmp_ok;	// concatena valores separados mediante una coma*/
    
    const char *datos = str_datos.c_str();		
    Serial.print(altura_relativa,1);
    Serial.print(",");
    Serial.print(ang_roll,1);
     Serial.print(",");
    Serial.println(ang_pitch,1);

    if(nrf24.send((uint8_t *)datos, strlen(datos))){	// envia datos
    nrf24.waitPacketSent();		}		// espera hasta realizado el envio
    else {
      Serial.println("Fallo en el envío");
      }
    delay(90);
}}