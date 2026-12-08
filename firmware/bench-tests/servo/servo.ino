#include <Wire.h>
#include <MPU6050.h>
#include <Servo.h>

#define SERVO_PIN 9
#define BUZZER_PIN 5

MPU6050 mpu;
Servo servo;

bool apogeeDetected = false;
bool servoActivated = false;
unsigned long apogeeTime = 0;

void systemActivatedBeep() {
  tone(BUZZER_PIN, 2000); // Pitido de activación
  delay(150);
  noTone(BUZZER_PIN);
}

void errorBeepLoop() {
  while (!mpu.testConnection()) {
    tone(BUZZER_PIN, 1000); // Pitido de error
    delay(200);
    noTone(BUZZER_PIN);
    delay(100);
    tone(BUZZER_PIN, 1050); // Pitido de error
    delay(200);
    noTone(BUZZER_PIN);
    delay(4000);
    Serial.println("ERROR: MPU6050 no detectado");
  }
  // Cuando se conecte correctamente:
  Serial.println("MPU6050 conectado correctamente");
  systemActivatedBeep();
}

void setup() {
  Wire.begin();
  Serial.begin(9600);

  pinMode(BUZZER_PIN, OUTPUT);
  servo.attach(SERVO_PIN);
  servo.write(0); // Posición inicial del servo

  mpu.initialize();

  // Verifica conexión en bucle hasta éxito
  errorBeepLoop();
}

void loop() {
  int16_t ax, ay, az;
  mpu.getAcceleration(&ax, &ay, &az);

  Serial.print("ay = ");
  Serial.println(ay);

  if (!apogeeDetected && abs(ay) < 300) { // Ajustar si necesario
    apogeeDetected = true;
    apogeeTime = millis();
    Serial.println("Apogeo detectado");
  }

  if (apogeeDetected && !servoActivated && millis() - apogeeTime > 1000) {
    servo.write(90); // Activar mecanismo
    servoActivated = true;
    Serial.println("Servo activado");
  }
}
