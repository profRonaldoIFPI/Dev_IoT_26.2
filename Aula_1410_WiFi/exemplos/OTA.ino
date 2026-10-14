/**
 * @file OTA.ino
 * @brief Prática Atualização Over-The-Air (OTA) no ESP32 via Wi-Fi
 * @discipline Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
 * @author Prof. Ronaldo Borges
 * 
 * Descrição:
 * Este exemplo demonstra como atualizar o firmware do ESP32 remotamente através da rede Wi-Fi,
 * dispensando a conexão física por cabo USB (ideal para nós sensores instalados em locais de difícil acesso).
 * Utiliza a biblioteca padrão ArduinoOTA integrada ao ESP32.
 */

#include <Arduino.h>
#include <WiFi.h>
#include <ESPmDNS.h>
#include <WiFiUdp.h>
#include <ArduinoOTA.h>

// ==========================================
// CONFIGURAÇÕES DA REDE WI-FI
// ==========================================
const char* ssid     = "SEU_SSID_AQUI";
const char* password = "SUA_SENHA_AQUI";

// LED integrado para indicar operação normal
const int PIN_LED = 2;

void setup() {
  Serial.begin(115200);
  pinMode(PIN_LED, OUTPUT);
  delay(1000);

  Serial.println("\n==============================================");
  Serial.println("  ESP32 - Prática Atualização Over-The-Air (OTA) ");
  Serial.println("==============================================");

  // Conexão Wi-Fi no modo Estação (STA)
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  Serial.print("Conectando ao Wi-Fi");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\n>>> Wi-Fi conectado! <<<");
  Serial.print("IP para OTA: ");
  Serial.println(WiFi.localIP());

  // Configuração do serviço ArduinoOTA
  ArduinoOTA.setHostname("ESP32-DevIoT-OTA"); // Nome de rede mDNS (ESP32-DevIoT-OTA.local)
  // ArduinoOTA.setPassword("admin123");       // Senha opcional para proteger o upload OTA

  ArduinoOTA
    .onStart([]() {
      String type = (ArduinoOTA.getCommand() == U_FLASH) ? "firmware (Sketch)" : "sistema de arquivos (SPIFFS/LittleFS)";
      Serial.println("\n[OTA] Início da atualização: " + type);
    })
    .onEnd([]() {
      Serial.println("\n[OTA] Atualização concluída com sucesso! Reiniciando...");
    })
    .onProgress([](unsigned int progress, unsigned int total) {
      Serial.printf("[OTA] Progresso: %u%%\r", (progress / (total / 100)));
    })
    .onError([](ota_error_t error) {
      Serial.printf("[OTA] Erro [%u]: ", error);
      if (error == OTA_AUTH_ERROR) Serial.println("Falha de Autenticação");
      else if (error == OTA_BEGIN_ERROR) Serial.println("Falha ao Iniciar");
      else if (error == OTA_CONNECT_ERROR) Serial.println("Falha de Conexão");
      else if (error == OTA_RECEIVE_ERROR) Serial.println("Falha de Recepção");
      else if (error == OTA_END_ERROR) Serial.println("Falha ao Finalizar");
    });

  ArduinoOTA.begin();
  Serial.println("[OTA] Serviço pronto. No PlatformIO ou Arduino IDE, a porta de rede estará disponível.");
  Serial.println("----------------------------------------------\n");
}

void loop() {
  // Trata requisições de atualização OTA continuamente
  ArduinoOTA.handle();

  // Tarefa de segundo plano não-bloqueante: pisca o LED indicador
  static unsigned long ultimoTempo = 0;
  if (millis() - ultimoTempo >= 1000) {
    ultimoTempo = millis();
    digitalWrite(PIN_LED, !digitalRead(PIN_LED));
  }
}
