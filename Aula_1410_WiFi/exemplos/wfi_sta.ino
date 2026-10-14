/**
 * @file wfi_sta.ino
 * @brief Prática STA (Station Mode) - Conexão do ESP32 a uma Rede Wi-Fi Local
 * @discipline Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
 * @author Prof. Ronaldo Borges
 * 
 * Descrição:
 * Este exemplo demonstra como configurar o ESP32 no modo Estação (STA).
 * O ESP32 conecta-se a um Ponto de Acesso existente (como o roteador Wi-Fi da sua casa ou do IFPI),
 * requisita um endereço IP via DHCP e exibe as informações de rede no Monitor Serial.
 */

#include <Arduino.h>
#include <WiFi.h>

// ==========================================
// CONFIGURAÇÕES DA REDE WI-FI
// ==========================================
const char* ssid     = "SEU_SSID_AQUI";      // Nome da sua rede Wi-Fi
const char* password = "SUA_SENHA_AQUI";     // Senha da sua rede Wi-Fi

void setup() {
  // Inicialização da comunicação serial
  Serial.begin(115200);
  delay(1000);

  Serial.println("\n==============================================");
  Serial.println("  ESP32 - Prática Wi-Fi: Modo Estação (STA)   ");
  Serial.println("==============================================");

  // Define explicitamente o modo de operação como Estação
  WiFi.mode(WIFI_STA);

  // Inicia a tentativa de conexão com as credenciais fornecidas
  Serial.printf("Tentando conectar a rede: %s\n", ssid);
  WiFi.begin(ssid, password);

  // Aguarda a conexão ser estabelecida
  int tentativas = 0;
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
    tentativas++;

    // Feedback visual a cada 20 tentativas (10 segundos)
    if (tentativas % 20 == 0) {
      Serial.printf("\n[Status: %d] Ainda aguardando conexao...\n", WiFi.status());
    }
  }

  // Conexão estabelecida com sucesso!
  Serial.println("\n\n>>> Wi-Fi Conectado com Sucesso! <<<");
  Serial.println("----------------------------------------------");
  Serial.print("Endereço IP Local : ");
  Serial.println(WiFi.localIP());
  Serial.print("Endereço MAC      : ");
  Serial.println(WiFi.macAddress());
  Serial.print("Máscara de Sub-rede: ");
  Serial.println(WiFi.subnetMask());
  Serial.print("Gateway Padrão    : ");
  Serial.println(WiFi.gatewayIP());
  Serial.print("DNS Primário      : ");
  Serial.println(WiFi.dnsIP());
  Serial.print("Força do Sinal    : ");
  Serial.print(WiFi.RSSI());
  Serial.println(" dBm");
  Serial.println("----------------------------------------------\n");
}

void loop() {
  // Verifica se o ESP32 ainda está conectado à rede
  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("[Heartbeat] Conectado a '%s' | IP: %s | Sinal: %d dBm\n",
                  ssid,
                  WiFi.localIP().toString().c_str(),
                  WiFi.RSSI());
  } else {
    Serial.println("[AVISO] Conexão Wi-Fi perdida! Tentando reconectar...");
    WiFi.reconnect();
  }

  // Intervalo de verificação no loop
  delay(5000);
}
