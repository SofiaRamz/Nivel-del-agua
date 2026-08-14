#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include <Preferences.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// =============================================================
// CONFIG
// =============================================================

const char* DEVICE_NAME = "ESP32-NivelAgua";
const char* MDNS_NAME   = "nivelagua";

#define SERVICE_UUID   "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHAR_SSID_UUID "beb5483e-36e1-4688-b7f5-ea07361b26a8"
#define CHAR_PASS_UUID "beb5483e-36e1-4688-b7f5-ea07361b26a9"
#define CHAR_STATUS    "beb5483e-36e1-4688-b7f5-ea07361b26aa"

// =============================================================
// HARDWARE
// =============================================================

const int PINES[8] = {0, 1, 3, 4, 5, 6, 7, 20};
const int NUM_PINES = 8;

// =============================================================
// GLOBALS
// =============================================================

WebServer server(80);
Preferences prefs;

String ssidGuardado = "";
String passGuardada = "";

bool bleActivo = false;
bool bleConectado = false;
bool credencialesListas = false;

String bleSSID = "";
String blePASS = "";

// BLE
BLEServer* pServer = nullptr;
BLECharacteristic* pCharSSID = nullptr;
BLECharacteristic* pCharPASS = nullptr;
BLECharacteristic* pCharStatus = nullptr;

// =============================================================
// CREDENCIALES
// =============================================================

void cargarCredenciales() {
  prefs.begin("wifi", true);
  ssidGuardado = prefs.getString("ssid", "");
  passGuardada = prefs.getString("pass", "");
  prefs.end();

  Serial.println("SSID guardado: " + ssidGuardado);
}

void guardarCredenciales() {
  prefs.begin("wifi", false);
  prefs.putString("ssid", bleSSID);
  prefs.putString("pass", blePASS);
  prefs.end();

  Serial.println("Credenciales guardadas");
}

// =============================================================
// BLE CALLBACKS
// =============================================================

class ServerCB : public BLEServerCallbacks {
  void onConnect(BLEServer* pServer) override {
    bleConectado = true;
    Serial.println("BLE conectado");
  }

  void onDisconnect(BLEServer* pServer) override {
    bleConectado = false;
    Serial.println("BLE desconectado");
    BLEDevice::startAdvertising();
  }
};

class SSIDCB : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {

    String val = String(pChar->getValue().c_str());
    val.trim();

    bleSSID = val;

    Serial.println("SSID recibido: [" + bleSSID + "]");

    pCharStatus->setValue("SSID_OK");
    pCharStatus->notify();
  }
};

class PASSCB : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {

    String val = String(pChar->getValue().c_str());
    val.trim();

    blePASS = val;

    Serial.println("PASS recibido: [" + blePASS + "]");

    if (bleSSID.length() == 0) {
      Serial.println("ERROR: SSID vacío");
      return;
    }

    credencialesListas = true;

    pCharStatus->setValue("OK");
    pCharStatus->notify();
  }
};

// =============================================================
// BLE INIT
// =============================================================

void iniciarBLE() {
  bleActivo = true;

  BLEDevice::init(DEVICE_NAME);
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new ServerCB());

  BLEService* service = pServer->createService(SERVICE_UUID);

  pCharSSID = service->createCharacteristic(
    CHAR_SSID_UUID,
    BLECharacteristic::PROPERTY_WRITE
  );
  pCharSSID->setCallbacks(new SSIDCB());

  pCharPASS = service->createCharacteristic(
    CHAR_PASS_UUID,
    BLECharacteristic::PROPERTY_WRITE
  );
  pCharPASS->setCallbacks(new PASSCB());

  pCharStatus = service->createCharacteristic(
    CHAR_STATUS,
    BLECharacteristic::PROPERTY_NOTIFY
  );
  pCharStatus->addDescriptor(new BLE2902());
  pCharStatus->setValue("WAIT");

  service->start();
  BLEDevice::startAdvertising();

  Serial.println("BLE listo");
}

// =============================================================
// WIFI CONNECT FIXED
// =============================================================

bool conectarWiFi() {

  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  WiFi.disconnect(true);
  delay(1000);

  Serial.println("Conectando a WiFi...");
  Serial.println(ssidGuardado);

  WiFi.begin(ssidGuardado.c_str(), passGuardada.c_str());

  unsigned long start = millis();
  wl_status_t lastStatus = WL_IDLE_STATUS;

  while (millis() - start < 30000) {

    wl_status_t status = WiFi.status();

    if (status != lastStatus) {
      Serial.print("Estado WiFi: ");
      Serial.println(status);
      lastStatus = status;
    }

    if (status == WL_CONNECTED) {
      Serial.println("\nWiFi conectado!");
      Serial.print("IP: ");
      Serial.println(WiFi.localIP());
      return true;
    }

    delay(300);
  }

  Serial.println("\nFallo WiFi final");
  Serial.print("Estado final: ");
  Serial.println(WiFi.status());

  return false;
}

// =============================================================
// SETUP
// =============================================================

void setup() {
  Serial.begin(115200);
  delay(2000);

  cargarCredenciales();

  if (ssidGuardado == "") {
    iniciarBLE();
    return;
  }

  if (!conectarWiFi()) {
    iniciarBLE();
    return;
  }

  if (MDNS.begin(MDNS_NAME)) {
    Serial.println("mDNS listo");
  }

  server.on("/data", HTTP_GET, []() {
    server.send(200, "application/json", "{\"status\":\"FUNCIONA\"}");
  });

  server.begin();
}

// =============================================================
// LOOP
// =============================================================

void loop() {

  if (bleActivo) {

    if (credencialesListas) {

      Serial.println("Guardando credenciales...");

      guardarCredenciales();

      delay(500);
      ESP.restart();
    }

    return;
  }

  server.handleClient();
}