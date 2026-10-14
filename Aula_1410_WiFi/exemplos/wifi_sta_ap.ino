/**
 * @file wifi_sta_ap.ino
 * @brief Prática Modo Misto (AP + STA) - Conexão Simultânea do ESP32 como Cliente e Ponto de Acesso
 * @discipline Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
 * @author Prof. Ronaldo Borges
 * 
 * Descrição:
 * Este exemplo demonstra como configurar o ESP32 no modo de operação duplo (WIFI_AP_STA).
 * O ESP32 conecta-se a uma rede Wi-Fi existente (Modo Estação) obtendo acesso à internet ou rede local,
 * e simultaneamente cria sua própria rede Wi-Fi (Modo Ponto de Acesso), permitindo conexão direta
 * de dispositivos (como smartphones ou notebooks).
 */

#include <Arduino.h>
#include <WiFi.h>

// ==========================================
// CONFIGURAÇÕES DO MODO ESTAÇÃO (STA)
// ==========================================
const char* sta_ssid     = "SEU_SSID_AQUI";      // Nome do roteador Wi-Fi existente
const char* sta_password = "SUA_SENHA_AQUI";     // Senha do roteador Wi-Fi

// ==========================================
// CONFIGURAÇÕES DO PONTO DE ACESSO (AP)
// ==========================================
const char* ap_ssid     = "ESP32-Rede-Local";    // SSID da rede gerada pelo ESP32
const char* ap_password = "senha-segura-123";    // Senha do AP (mínimo 8 caracteres)

void setup() {
  Serial.begin(115200);
  delay(1000);

  Serial.println("\n==============================================");
  Serial.println("  ESP32 - Prática Modo Misto (WIFI_AP_STA)    ");
  Serial.println("==============================================");

  // Define o modo de operação misto (AP + STA)
  WiFi.mode(WIFI_AP_STA);

  // 1. Inicializa o Ponto de Acesso (AP)
  Serial.println("\n[1/2] Iniciando Ponto de Acesso (SoftAP)...");
  bool apStatus = WiFi.softAP(ap_ssid, ap_password);
  if (apStatus) {
    Serial.printf("  > AP Ativo: '%s'\n", ap_ssid);
    Serial.print("  > IP do AP: ");
    Serial.println(WiFi.softAPIP());
  } else {
    Serial.println("  > [ERRO] Falha ao criar SoftAP.");
  }

  // 2. Conecta à rede Wi-Fi externa (STA)
  Serial.println("\n[2/2] Conectando ao Wi-Fi existente (Modo Estação)...");
  Serial.printf("  > Conectando a: '%s'\n", sta_ssid);
  WiFi.begin(sta_ssid, sta_password);

  int timeout = 0;
  while (WiFi.status() != WL_CONNECTED && timeout < 25) {
    delay(500);
    Serial.print(".");
    timeout++;
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n  > STA Conectado com sucesso!");
    Serial.print("  > IP Local (STA): ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n  > [AVISO] Tempo limite de conexão STA atingido. O AP continua funcionando normalmente.");
  }

  Serial.println("\n----------------------------------------------");
  Serial.println("Resumo de Conectividade Simultânea:");
  Serial.printf(" - IP no modo AP  (rede própria): %s\n", WiFi.softAPIP().toString().c_str());
  Serial.printf(" - IP no modo STA (rede externa): %s\n", 
                (WiFi.status() == WL_CONNECTED) ? WiFi.localIP().toString().c_str() : "Nao conectado");
  Serial.println("----------------------------------------------\n");
}

void loop() {
  // Monitoramento de dispositivos conectados ao AP
  static int clientesAnteriores = -1;
  int clientesConectados = WiFi.softAPgetStationNum();

  if (clientesConectados != clientesAnteriores) {
    clientesAnteriores = clientesConectados;
    Serial.printf("[Status AP] Dispositivos conectados a rede '%s': %d\n", ap_ssid, clientesConectados);
  }

  delay(3000);
}
