
#include <Wire.h>
#include <WiFi.h>
#include <HTTPClient.h>
#include <math.h>

#include "MAX30105.h"
#include "spo2_algorithm.h"

#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>

// ==========================================
// CONFIGURATION
// ==========================================

#define SDA_PIN 21

#define SCL_PIN 22

#define TEMP_ADDRESS 0x48

// Match the algorithm's buffer size
#define SAMPLE_COUNT BUFFER_SIZE

#define FINGER_THRESHOLD 50000

// Wi-Fi credentials
const char* ssid = "*******";
const char* password = "************************";

// PHP endpoint
const char* serverURL =
  "http://***.**.***.***/prueba/recibirmediciones.php";

// ESP32 MAC address
const char* macAddress = "**:**:**:**:**:**";

const unsigned long SEND_INTERVAL = 5000;

// ==========================================
// SENSOR OBJECTS
// ==========================================

MAX30105 max30102;
Adafruit_MPU6050 mpu;

bool max30102Found = false;
bool mpuFound = false;
bool tempFound = false;

// ==========================================
// MAX30102 VARIABLES
// ==========================================

uint32_t irBuffer[SAMPLE_COUNT];
uint32_t redBuffer[SAMPLE_COUNT];

int32_t heartRate = 0;
int32_t spo2 = 0;

int8_t validHeartRate = 0;
int8_t validSpO2 = 0;

// ==========================================
// MEASUREMENT VARIABLES
// ==========================================

float temperature = 0.0;

float accelerationX = 0.0;
float accelerationY = 0.0;
float accelerationZ = 0.0;

float accelerationMagnitude = 0.0;
float gyroscopeMagnitude = 0.0;

int movement = 0;

unsigned long lastSend = 0;

// ==========================================
// WIFI CONNECTION
// ==========================================

void connectWiFi() {

  Serial.println("\nConnecting to Wi-Fi...");

  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  unsigned long startAttempt = millis();

  while (
    WiFi.status() != WL_CONNECTED &&
    millis() - startAttempt < 20000
  ) {

    delay(500);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {

    Serial.println("\nWi-Fi connected!");

    Serial.print("ESP32 IP: ");
    Serial.println(WiFi.localIP());

  } else {

    Serial.println("\nWi-Fi connection failed.");
  }
}

// ==========================================
// MAX30102 INITIALIZATION
// ==========================================

void initializeMAX30102() {

  Serial.println("\nInitializing MAX30102...");

  if (!max30102.begin(Wire, I2C_SPEED_STANDARD)) {

    Serial.println("MAX30102 not detected!");

    max30102Found = false;
    return;
  }

  max30102.setup(
    60,
    4,
    2,
    FreqS,
    411,
    4096
  );

  max30102.setPulseAmplitudeRed(0x1F);
  max30102.setPulseAmplitudeIR(0x1F);
  max30102.setPulseAmplitudeGreen(0);

  max30102Found = true;

  Serial.println("MAX30102 initialized!");
}

// ==========================================
// MPU6050 INITIALIZATION
// ==========================================

void initializeMPU6050() {

  Serial.println("\nInitializing MPU6050...");

  if (!mpu.begin(0x68)) {

    Serial.println("MPU6050 not detected!");

    mpuFound = false;
    return;
  }

  mpu.setAccelerometerRange(MPU6050_RANGE_8_G);
  mpu.setGyroRange(MPU6050_RANGE_500_DEG);
  mpu.setFilterBandwidth(MPU6050_BAND_21_HZ);

  mpuFound = true;

  Serial.println("MPU6050 initialized!");
}

// ==========================================
// TEMPERATURE SENSOR INITIALIZATION
// ==========================================

void initializeTemperatureSensor() {

  Serial.println("\nChecking temperature sensor...");

  Wire.beginTransmission(TEMP_ADDRESS);

  if (Wire.endTransmission() == 0) {

    tempFound = true;

    Serial.println("Temperature sensor detected!");

  } else {

    tempFound = false;

    Serial.println("Temperature sensor not detected!");
  }
}

// ==========================================
// TEMPERATURE READING
// TMP102-COMPATIBLE FORMAT
// ==========================================

bool readTemperature(float &result) {

  if (!tempFound) {
    return false;
  }

  Wire.beginTransmission(TEMP_ADDRESS);
  Wire.write(0x00);

  if (Wire.endTransmission(false) != 0) {
    return false;
  }

  if (Wire.requestFrom(TEMP_ADDRESS, 2) != 2) {
    return false;
  }

  uint16_t raw =
    ((uint16_t)Wire.read() << 8) |
    Wire.read();

  raw >>= 4;

  int16_t signedRaw = raw;

  if (raw & 0x0800) {
    signedRaw |= 0xF000;
  }

  result = signedRaw * 0.0625;

  return true;
}

// ==========================================
// MAX30102 SAMPLE COLLECTION
// ==========================================

bool collectMAXSamples() {

  if (!max30102Found) {
    return false;
  }

  Serial.println("\nCollecting MAX30102 samples...");

  for (int i = 0; i < SAMPLE_COUNT; i++) {

    unsigned long startWait = millis();

    while (!max30102.available()) {

      max30102.check();

      if (millis() - startWait > 3000) {

        Serial.println("MAX30102 sample timeout!");

        return false;
      }

      delay(1);
    }

    redBuffer[i] = max30102.getRed();
    irBuffer[i] = max30102.getIR();

    max30102.nextSample();
  }

  Serial.println("All MAX30102 samples collected!");

  uint64_t irTotal = 0;

  for (int i = 0; i < SAMPLE_COUNT; i++) {
    irTotal += irBuffer[i];
  }

  uint32_t averageIR = irTotal / SAMPLE_COUNT;

  Serial.print("Average IR: ");
  Serial.println(averageIR);

  if (averageIR < FINGER_THRESHOLD) {

    Serial.println("No finger detected or signal too weak.");

    validHeartRate = 0;
    validSpO2 = 0;

    return false;
  }

  return true;
}

// ==========================================
// HEART RATE AND SPO2 CALCULATION
// ==========================================

bool calculateMAXMeasurements() {

  Serial.println("\nRunning SpO2 algorithm...");

  heartRate = 0;
  spo2 = 0;

  validHeartRate = 0;
  validSpO2 = 0;

  maxim_heart_rate_and_oxygen_saturation(
    irBuffer,
    SAMPLE_COUNT,
    redBuffer,
    &spo2,
    &validSpO2,
    &heartRate,
    &validHeartRate
  );

  Serial.println("\n========== MAX30102 RESULTS ==========");

  Serial.print("Heart Rate: ");
  Serial.println(heartRate);

  Serial.print("Valid Heart Rate: ");
  Serial.println(validHeartRate);

  Serial.print("SpO2: ");
  Serial.println(spo2);

  Serial.print("Valid SpO2: ");
  Serial.println(validSpO2);

  Serial.println("======================================");

  return (
    validHeartRate == 1 &&
    validSpO2 == 1 &&
    heartRate >= 30 &&
    heartRate <= 220 &&
    spo2 >= 1 &&
    spo2 <= 100
  );
}

// ==========================================
// MPU6050 READING
// ==========================================

bool readMovement() {

  if (!mpuFound) {
    return false;
  }

  sensors_event_t acceleration;
  sensors_event_t gyroscope;
  sensors_event_t temperatureEvent;

  mpu.getEvent(
    &acceleration,
    &gyroscope,
    &temperatureEvent
  );

  accelerationX = acceleration.acceleration.x;
  accelerationY = acceleration.acceleration.y;
  accelerationZ = acceleration.acceleration.z;

  accelerationMagnitude = sqrt(
    accelerationX * accelerationX +
    accelerationY * accelerationY +
    accelerationZ * accelerationZ
  );

  gyroscopeMagnitude = sqrt(
    gyroscope.gyro.x * gyroscope.gyro.x +
    gyroscope.gyro.y * gyroscope.gyro.y +
    gyroscope.gyro.z * gyroscope.gyro.z
  );

  if (
    fabs(accelerationMagnitude - 9.81) > 1.5 ||
    gyroscopeMagnitude > 1.0
  ) {

    movement = 1;

  } else {

    movement = 0;
  }

  Serial.println("\n========== MPU6050 ==========");

  Serial.print("Acceleration X: ");
  Serial.println(accelerationX);

  Serial.print("Acceleration Y: ");
  Serial.println(accelerationY);

  Serial.print("Acceleration Z: ");
  Serial.println(accelerationZ);

  Serial.print("Acceleration magnitude: ");
  Serial.println(accelerationMagnitude);

  Serial.print("Gyroscope magnitude: ");
  Serial.println(gyroscopeMagnitude);

  Serial.print("Movement: ");
  Serial.println(movement);

  return true;
}

// ==========================================
// TEMPERATURE UPDATE
// ==========================================

bool updateTemperature() {

  if (readTemperature(temperature)) {

    Serial.print("\nTemperature: ");
    Serial.print(temperature);
    Serial.println(" C");

    return true;
  }

  Serial.println("\nTemperature reading failed.");

  return false;
}

// ==========================================
// DATABASE UPLOAD
// ==========================================

void enviarMediciones() {

  if (WiFi.status() != WL_CONNECTED) {

    Serial.println("Wi-Fi disconnected. Upload skipped.");

    return;
  }

  HTTPClient http;

  http.begin(serverURL);

  http.addHeader(
    "Content-Type",
    "application/x-www-form-urlencoded"
  );

  String postData = "";

  postData += "mac=";
  postData += macAddress;

  postData += "&bpm=";
  postData += String(heartRate);

  postData += "&spo2=";
  postData += String(spo2);

  postData += "&temperatura=";
  postData += String(temperature, 1);

  postData += "&movimiento=";
  postData += String(movement);

  Serial.println("\nSending measurements to server...");

  int httpResponseCode = http.POST(postData);

  Serial.print("HTTP response code: ");
  Serial.println(httpResponseCode);

  if (httpResponseCode > 0) {

    String response = http.getString();

    Serial.println("Server response:");
    Serial.println(response);

  } else {

    Serial.print("HTTP error: ");
    Serial.println(http.errorToString(httpResponseCode));
  }

  http.end();
}

// ==========================================
// SETUP
// ==========================================

void setup() {

  Serial.begin(115200);

  delay(1000);

  Serial.println("\n================================");
  Serial.println("       SOMNUS ESP32 SYSTEM");
  Serial.println("================================");

  Wire.begin(SDA_PIN, SCL_PIN);

  Serial.println("I2C initialized.");

  initializeMAX30102();
  initializeMPU6050();
  initializeTemperatureSensor();

  connectWiFi();

  Serial.println("\nSYSTEM INITIALIZATION COMPLETE");
}

// ==========================================
// MAIN LOOP
// ==========================================

void loop() {

  Serial.println("\n\nStarting measurement cycle...");

  bool maxDataValid = false;
  bool temperatureValid = false;
  bool movementValid = false;

  // MAX30102
  Serial.println("\n[DEBUG] Checking MAX30102...");

  if (collectMAXSamples()) {

    Serial.println("[DEBUG] Samples collected successfully.");

    maxDataValid = calculateMAXMeasurements();

    Serial.print("[DEBUG] MAX30102 valid: ");
    Serial.println(maxDataValid);

  } else {

    Serial.println("[DEBUG] MAX30102 collection failed.");
  }

  // Temperature
  temperatureValid = updateTemperature();

  // MPU6050
  movementValid = readMovement();

  // Diagnostic status
  Serial.println("\n========== SENSOR STATUS ==========");

  Serial.print("MAX30102: ");
  Serial.println(maxDataValid);

  Serial.print("Temperature: ");
  Serial.println(temperatureValid);

  Serial.print("MPU6050: ");
  Serial.println(movementValid);

  Serial.println("===================================");

  // Upload condition
  if (
    maxDataValid &&
    temperatureValid &&
    movementValid
  ) {

    if (millis() - lastSend >= SEND_INTERVAL) {

      enviarMediciones();

      lastSend = millis();
    }

  } else {

    Serial.println("\nUpload skipped: incomplete or invalid sensor data.");
  }

  Serial.println("\nMeasurement cycle completed.");

  delay(1000);
}
