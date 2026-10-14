/**
 * @file wifi_ap.ino
 * @brief Prática AP + Web Server - Controle de LED RGB via Sliders no Navegador
 * @discipline Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
 * @author Prof. Ronaldo Borges
 * 
 * Descrição:
 * Este exemplo configura o ESP32 como Ponto de Acesso (Access Point / SoftAP)
 * e hospeda um Web Server HTTP local. Ao se conectar à rede Wi-Fi gerada pelo ESP32
 * pelo smartphone ou computador, o usuário acessa o endereço IP (padrão 192.168.4.1)
 * e controla as cores de um LED RGB em tempo real por meio de sliders (sliders/controles deslizantes).
 * 
 * Hardware:
 * - LED RGB Cátodo Comum (ou Anodo Comum ajustando a lógica de PWM)
 *   - R: GPIO 19
 *   - G: GPIO 18
 *   - B: GPIO 5
 *   - GND: GND do ESP32 (para cátodo comum com resistores limitadores de 220R/330R)
 */

#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>

// ==========================================
// CONFIGURAÇÕES DO PONTO DE ACESSO (AP)
// ==========================================
const char* ssid_ap     = "ESP32-RGB-Control"; // Nome da rede Wi-Fi criada pelo ESP32
const char* password_ap = "12345678";          // Senha (mínimo de 8 caracteres)

// ==========================================
// DEFINIÇÃO DOS PINOS DO LED RGB (PWM)
// ==========================================
const int PIN_LED_R = 19; // Vermelho
const int PIN_LED_G = 18; // Verde
const int PIN_LED_B = 5;  // Azul

// Servidor Web na porta padrão HTTP (80)
WebServer server(80);

// Variáveis de estado das cores (0 a 255)
int cor_r = 0;
int cor_g = 0;
int cor_b = 0;

// Atualiza a saída PWM nos pinos do LED
void atualizarLED() {
  analogWrite(PIN_LED_R, cor_r);
  analogWrite(PIN_LED_G, cor_g);
  analogWrite(PIN_LED_B, cor_b);
}

// ==========================================
// PÁGINA WEB HTML / CSS / JAVASCRIPT
// ==========================================
const char INDEX_HTML[] PROGMEM = R"rawliteral(
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ESP32 - Controle LED RGB</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
    body {
      background: linear-gradient(135deg, #1e1e2f 0%, #111119 100%);
      color: #ffffff;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 20px;
    }
    .card {
      background: rgba(255, 255, 255, 0.05);
      backdrop-filter: blur(10px);
      border: 1px solid rgba(255, 255, 255, 0.1);
      border-radius: 16px;
      padding: 24px;
      max-width: 420px;
      width: 100%;
      box-shadow: 0 10px 30px rgba(0,0,0,0.5);
      margin-top: 20px;
    }
    h1 {
      font-size: 1.4rem;
      text-align: center;
      margin-bottom: 6px;
      color: #f1f1f1;
    }
    p.sub {
      text-align: center;
      font-size: 0.85rem;
      color: #9aa0a6;
      margin-bottom: 20px;
    }
    .preview-box {
      width: 100%;
      height: 90px;
      border-radius: 12px;
      background-color: rgb(0, 0, 0);
      border: 2px solid rgba(255, 255, 255, 0.2);
      margin-bottom: 24px;
      transition: background-color 0.15s ease, box-shadow 0.2s ease;
      display: flex;
      align-items: center;
      justify-content: center;
      font-weight: bold;
      text-shadow: 0 1px 4px rgba(0,0,0,0.8);
      font-size: 0.95rem;
    }
    .slider-group {
      margin-bottom: 18px;
    }
    .slider-label {
      display: flex;
      justify-content: space-between;
      font-size: 0.9rem;
      margin-bottom: 6px;
      font-weight: 600;
    }
    .label-r { color: #ff5252; }
    .label-g { color: #69f0ae; }
    .label-b { color: #448aff; }
    input[type=range] {
      -webkit-appearance: none;
      width: 100%;
      height: 10px;
      border-radius: 5px;
      background: #2a2b3d;
      outline: none;
      transition: background 0.2s;
    }
    input[type=range]::-webkit-slider-thumb {
      -webkit-appearance: none;
      appearance: none;
      width: 24px;
      height: 24px;
      border-radius: 50%;
      cursor: pointer;
      box-shadow: 0 2px 6px rgba(0,0,0,0.4);
    }
    #slider-r::-webkit-slider-thumb { background: #ff5252; }
    #slider-g::-webkit-slider-thumb { background: #69f0ae; }
    #slider-b::-webkit-slider-thumb { background: #448aff; }
    .btn-grid {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 10px;
      margin-top: 15px;
    }
    button {
      padding: 10px;
      border: none;
      border-radius: 8px;
      background: #2d3047;
      color: #fff;
      font-weight: 600;
      cursor: pointer;
      transition: 0.2s;
      font-size: 0.8rem;
    }
    button:hover { background: #3d4160; }
    .btn-off { grid-column: span 3; background: #c62828; }
    .btn-off:hover { background: #d32f2f; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Controle do LED RGB</h1>
    <p class="sub">IFPI - Dev IoT | ESP32 SoftAP Web Server</p>

    <div class="preview-box" id="preview">rgb(0, 0, 0)</div>

    <div class="slider-group">
      <div class="slider-label label-r">
        <span>Vermelho (R)</span>
        <span id="val-r">0</span>
      </div>
      <input type="range" id="slider-r" min="0" max="255" value="0" oninput="enviarCor()">
    </div>

    <div class="slider-group">
      <div class="slider-label label-g">
        <span>Verde (G)</span>
        <span id="val-g">0</span>
      </div>
      <input type="range" id="slider-g" min="0" max="255" value="0" oninput="enviarCor()">
    </div>

    <div class="slider-group">
      <div class="slider-label label-b">
        <span>Azul (B)</span>
        <span id="val-b">0</span>
      </div>
      <input type="range" id="slider-b" min="0" max="255" value="0" oninput="enviarCor()">
    </div>

    <div class="btn-grid">
      <button onclick="definirCores(255, 0, 0)" style="border-left: 4px solid #ff5252;">Vermelho</button>
      <button onclick="definirCores(0, 255, 0)" style="border-left: 4px solid #69f0ae;">Verde</button>
      <button onclick="definirCores(0, 0, 255)" style="border-left: 4px solid #448aff;">Azul</button>
      <button onclick="definirCores(255, 255, 0)" style="border-left: 4px solid #ffd700;">Amarelo</button>
      <button onclick="definirCores(0, 255, 255)" style="border-left: 4px solid #00ffff;">Ciano</button>
      <button onclick="definirCores(255, 0, 255)" style="border-left: 4px solid #ff00ff;">Magenta</button>
      <button onclick="definirCores(255, 255, 255)" style="border-left: 4px solid #ffffff;">Branco</button>
      <button onclick="definirCores(0, 0, 0)" class="btn-off">Desligar LED</button>
    </div>
  </div>

  <script>
    let requisicaoPendente = false;

    function enviarCor() {
      const r = document.getElementById('slider-r').value;
      const g = document.getElementById('slider-g').value;
      const b = document.getElementById('slider-b').value;

      document.getElementById('val-r').innerText = r;
      document.getElementById('val-g').innerText = g;
      document.getElementById('val-b').innerText = b;

      const preview = document.getElementById('preview');
      preview.style.backgroundColor = `rgb(${r}, ${g}, ${b})`;
      preview.style.boxShadow = `0 0 20px rgba(${r}, ${g}, ${b}, 0.6)`;
      preview.innerText = `rgb(${r}, ${g}, ${b})`;

      // Evita sobrecarregar o ESP32 se muitas requisições estiverem em trânsito
      if (!requisicaoPendente) {
        requisicaoPendente = true;
        fetch(`/set?r=${r}&g=${g}&b=${b}`)
          .then(() => { requisicaoPendente = false; })
          .catch(() => { requisicaoPendente = false; });
      }
    }

    function definirCores(r, g, b) {
      document.getElementById('slider-r').value = r;
      document.getElementById('slider-g').value = g;
      document.getElementById('slider-b').value = b;
      enviarCor();
    }
  </script>
</body>
</html>
)rawliteral";

// ==========================================
// ROTAS HTTP DO SERVIDOR WEB
// ==========================================

// Rota raiz ("/"): Envia a página web para o navegador
void handleRoot() {
  server.send(200, "text/html", INDEX_HTML);
}

// Rota de alteração de cor ("/set?r=...&g=...&b=..."): Processa os valores dos sliders
void handleSet() {
  if (server.hasArg("r")) cor_r = server.arg("r").toInt();
  if (server.hasArg("g")) cor_g = server.arg("g").toInt();
  if (server.hasArg("b")) cor_b = server.arg("b").toInt();

  // Limita valores entre 0 e 255 por segurança
  cor_r = constrain(cor_r, 0, 255);
  cor_g = constrain(cor_g, 0, 255);
  cor_b = constrain(cor_b, 0, 255);

  atualizarLED();

  Serial.printf("[Web Server] Nova cor recebida -> R: %d | G: %d | B: %d\n", cor_r, cor_g, cor_b);
  server.send(200, "text/plain", "OK");
}

// Rota 404: Caso acesse uma URL desconhecida
void handleNotFound() {
  server.send(404, "text/plain", "404: Pagina nao encontrada");
}

// ==========================================
// SETUP & LOOP
// ==========================================
void setup() {
  Serial.begin(115200);
  delay(1000);

  Serial.println("\n==============================================");
  Serial.println("  ESP32 - Prática AP + Web Server (LED RGB)   ");
  Serial.println("==============================================");

  // Configuração dos pinos do LED RGB como saída
  pinMode(PIN_LED_R, OUTPUT);
  pinMode(PIN_LED_G, OUTPUT);
  pinMode(PIN_LED_B, OUTPUT);
  atualizarLED(); // Inicia com o LED apagado

  // Configuração do ESP32 como Ponto de Acesso (SoftAP)
  WiFi.mode(WIFI_AP);
  bool apCriado = WiFi.softAP(ssid_ap, password_ap);

  if (apCriado) {
    Serial.println(">>> Ponto de Acesso (SoftAP) criado com sucesso! <<<");
    Serial.printf("SSID gerado      : %s\n", ssid_ap);
    Serial.printf("Senha da rede    : %s\n", password_ap);
    Serial.print("Endereço IP (AP) : ");
    Serial.println(WiFi.softAPIP());
    Serial.println("\nInstruções:");
    Serial.println("1. No celular ou PC, conecte-se à rede Wi-Fi acima.");
    Serial.printf("2. Abra o navegador e acesse: http://%s\n", WiFi.softAPIP().toString().c_str());
    Serial.println("----------------------------------------------\n");
  } else {
    Serial.println("[ERRO] Falha ao iniciar o Ponto de Acesso!");
  }

  // Definição das rotas do servidor web
  server.on("/", HTTP_GET, handleRoot);
  server.on("/set", HTTP_GET, handleSet);
  server.onNotFound(handleNotFound);

  // Inicializa o servidor web
  server.begin();
  Serial.println("[Web Server] Servidor HTTP iniciado na porta 80.");
}

void loop() {
  // Mantém o servidor escutando as requisições dos clientes web
  server.handleClient();
}
