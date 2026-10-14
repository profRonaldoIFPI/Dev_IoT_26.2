/**
 * @file bt.ino
 * @brief Prática Bluetooth Classic (SPP) - Comunicação Serial Bidirecional ESP32 <-> Smartphone
 * @discipline Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
 * @author Prof. Ronaldo Borges
 * 
 * Descrição:
 * Este exemplo estabelece uma ponte serial transparente via Bluetooth Classic (SPP - Serial Port Profile)
 * entre o ESP32 e um smartphone.
 * 
 * Aplicativos recomendados para o Smartphone (Android):
 * - "Serial Bluetooth Terminal" (por Kai Morich - Google Play Store)
 * - "Bluetooth Terminal"
 * 
 * Como testar:
 * 1. Abra o Bluetooth do celular e faça o pareamento com o dispositivo "ESP32_BT_IFPI" (PIN padrão geralmente não é exigido ou é 1234/0000).
 * 2. Abra o app de Terminal Bluetooth, selecione "Devices" -> "ESP32_BT_IFPI" e conecte.
 * 3. Qualquer texto digitado no Monitor Serial do PC será enviado para o celular.
 * 4. Qualquer texto digitado no aplicativo do celular será exibido no Monitor Serial do PC.
 * 5. Comandos especiais reconhecidos pelo ESP32:
 *    - "LED ON"  -> Liga o LED integrado (GPIO 2)
 *    - "LED OFF" -> Desliga o LED integrado (GPIO 2)
 *    - "PING"    -> O ESP32 responde "PONG!"
 */

#include <Arduino.h>
#include "BluetoothSerial.h"

// Verificação de suporte ao Bluetooth no ESP32
#if !defined(CONFIG_BT_ENABLED) || !defined(CONFIG_BLUEDROID_ENABLED)
#error "O Bluetooth não está habilitado no SDK! Verifique as configurações do ESP32."
#endif

// Instância do objeto Bluetooth Serial
BluetoothSerial SerialBT;

// Nome do dispositivo Bluetooth visível para pareamento
const char* device_name = "ESP32_BT_IFPI";

// Pino do LED integrado (na maioria das placas DevKit é o GPIO 2)
const int PIN_LED_BUILDIN = 2;

// Buffer para montagem de linha de comando recebida via Bluetooth
String bufferBluetooth = "";

// Função de callback para monitorar eventos de conexão/desconexão
void callbackBT(esp_spp_cb_event_t event, esp_spp_cb_param_t *param) {
  if (event == ESP_SPP_SRV_OPEN_EVT) {
    Serial.println("\n[Bluetooth] >>> Cliente CONECTADO com sucesso! <<<");
    SerialBT.println("\n--- Bem-vindo ao ESP32 (Dev_IoT IFPI) ---");
    SerialBT.println("Digite mensagens de texto ou comandos ('LED ON', 'LED OFF', 'PING'):");
  } else if (event == ESP_SPP_CLOSE_EVT) {
    Serial.println("\n[Bluetooth] >>> Cliente DESCONECTADO! <<<");
  }
}

void processarComando(String cmd) {
  cmd.trim();
  cmd.toUpperCase();

  Serial.printf("[Smartphone -> ESP32]: %s\n", cmd.c_str());

  if (cmd == "LED ON" || cmd == "LIGAR") {
    digitalWrite(PIN_LED_BUILDIN, HIGH);
    SerialBT.println("ESP32: LED Integrado LIGADO [OK]");
    Serial.println("[Ação]: LED ligado.");
  } else if (cmd == "LED OFF" || cmd == "DESLIGAR") {
    digitalWrite(PIN_LED_BUILDIN, LOW);
    SerialBT.println("ESP32: LED Integrado DESLIGADO [OK]");
    Serial.println("[Ação]: LED desligado.");
  } else if (cmd == "PING") {
    SerialBT.println("ESP32: PONG! (Conexão ativa)");
  } else if (cmd.length() > 0) {
    // Confirmação de recebimento da mensagem de texto geral
    SerialBT.printf("ESP32 Eco: \"%s\"\n", cmd.c_str());
  }
}

void setup() {
  // Inicialização do Monitor Serial (USB)
  Serial.begin(115200);
  delay(1000);

  // Configuração do LED onboard
  pinMode(PIN_LED_BUILDIN, OUTPUT);
  digitalWrite(PIN_LED_BUILDIN, LOW);

  Serial.println("\n==============================================");
  Serial.println("  ESP32 - Prática Bluetooth Classic (SPP)     ");
  Serial.println("==============================================");

  // Registra callback de eventos de conexão
  SerialBT.register_callback(callbackBT);

  // Inicializa o serviço Bluetooth Classic com o nome configurado
  if (SerialBT.begin(device_name)) {
    Serial.printf("Bluetooth iniciado com sucesso!\n");
    Serial.printf("Nome para pareamento: %s\n", device_name);
    Serial.println("Aguardando conexao do smartphone...");
    Serial.println("----------------------------------------------");
    Serial.println("Dica: Você pode digitar mensagens aqui no Monitor Serial");
    Serial.println("e elas serão transmitidas para o app do smartphone.");
    Serial.println("----------------------------------------------\n");
  } else {
    Serial.println("[ERRO] Falha ao inicializar o Bluetooth Serial!");
  }
}

void loop() {
  // 1. Mensagens digitadas no MONITOR SERIAL (PC) -> enviadas para o SMARTPHONE via BT
  if (Serial.available()) {
    String msgPC = Serial.readStringUntil('\n');
    msgPC.trim();
    if (msgPC.length() > 0) {
      Serial.printf("[PC -> Smartphone]: %s\n", msgPC.c_str());
      SerialBT.printf("PC: %s\n", msgPC.c_str());
    }
  }

  // 2. Mensagens recebidas do SMARTPHONE via BT -> exibidas no MONITOR SERIAL (PC)
  while (SerialBT.available()) {
    char c = (char)SerialBT.read();
    if (c == '\n' || c == '\r') {
      if (bufferBluetooth.length() > 0) {
        processarComando(bufferBluetooth);
        bufferBluetooth = "";
      }
    } else {
      bufferBluetooth += c;
    }
  }
}
