#include <SPI.h>
#include <SD.h>
#include <math.h>

File f;
String linea = "";
unsigned long lastWrite = 0;  
const unsigned long interval = 500; 
float tiempo = 0.0;  
float alturaMax = -10000; // inicial muy bajo

void setup() {
  Serial.begin(9600);
  if (!SD.begin(8)) { 
    Serial.println("No Se Reconoce SD");
    while (1); 
  }
  Serial.println("SD Funciona Correctamente");

  SD.remove("vuelo.csv"); // Limpia archivo
  f = SD.open("vuelo.csv", FILE_WRITE);
  if (f) { 
    f.println("Tiempo(s),Altura(m),Ang X(roll),Ang Y(pitch),Alt Max(m)"); 
    f.close(); 
  }
}

void loop() {
  unsigned long now = millis();

  while (Serial.available()) {
    char c = Serial.read();
    if (c == '\n') {
      linea.trim();
      if (linea.length() > 0) {

        int primerComa = linea.indexOf(',');
        int segundaComa = linea.indexOf(',', primerComa + 1);

        if (primerComa != -1 && segundaComa != -1) {
          float alt  = linea.substring(0, primerComa).toFloat();
          float angX = linea.substring(primerComa + 1, segundaComa).toFloat();
          float angY = linea.substring(segundaComa + 1).toFloat();

          if (alt > alturaMax) alturaMax = alt;

          if (now - lastWrite >= interval) {
            lastWrite = now;    // actualizamos última escritura
            tiempo += 0.5;      // sumamos 0.5 s 

            f = SD.open("vuelo.csv", FILE_WRITE);
            if (f) {
              f.print(tiempo, 1); f.print(",");
              f.print(alt, 2);   f.print(",");
              f.print(angX, 2);  f.print(",");
              f.print(angY, 2);  f.print(",");
              f.println(alturaMax, 2);
              f.close();
            }
            Serial.println("Guardado en SD");
          }
        }
      }
      linea = ""; // reinicia acumulador
    } else {
      linea += c;
    }
  }
}
