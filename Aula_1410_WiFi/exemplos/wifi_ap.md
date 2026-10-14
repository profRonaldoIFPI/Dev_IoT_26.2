# Prática: SoftAP + Servidor Web com Controle de LED RGB

- **Código-fonte:** [`wifi_ap.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/wifi_ap.ino)
- **Disciplina:** Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
- **Professor:** Prof. Ronaldo Borges

---

## 1. Visão Geral

No **Modo Ponto de Acesso (AP - Access Point ou SoftAP)**, o próprio ESP32 cria uma rede sem fio independente com nome (SSID) e senha definidos no código. Ele atua como mini-roteador, fornecendo endereçamento IP automático via servidor DHCP interno (geralmente atribuindo o endereço `192.168.4.1` a si mesmo e a faixa `192.168.4.2+` aos clientes conectados).

Neste projeto, o ESP32 hospeda adicionalmente um **Servidor Web HTTP** na porta 80. Dispositivos conectados à rede (smartphones, computadores ou tablets) podem acessar a página web diretamente pelo navegador para controlar a cor e o brilho de um **LED RGB** usando sliders (sliders deslizantes) em tempo real, sem necessidade de internet ou aplicativos instalados.

```
+----------------+  Wi-Fi SoftAP (192.168.4.x)  +------------------+
|   Smartphone   | <==========================> |   ESP32 (AP)     |
| (Navegador Web)|   HTTP GET /set?r=..&g=..    | (Web Server: 80) |
+----------------+                              +--------+---------+
                                                         | PWM (0-255)
                                                         v
                                                +------------------+
                                                |     LED RGB      |
                                                | R:19, G:18, B:5  |
                                                +------------------+
```

---

## 2. Diagrama de Hardware e Pinos

| Componente | Terminal do LED | Pino do ESP32 | Descrição |
| :--- | :--- | :--- | :--- |
| **LED RGB (Vermelho)** | Anodo R | **GPIO 19** | Sinal PWM (0 a 255) com resistor de 220 Ω |
| **LED RGB (Verde)** | Anodo G | **GPIO 18** | Sinal PWM (0 a 255) com resistor de 220 Ω |
| **LED RGB (Azul)** | Anodo B | **GPIO 5** | Sinal PWM (0 a 255) com resistor de 220 Ω |
| **Terminal Comum** | Cátodo (-) | **GND** | Referência 0V (se for Cátodo Comum) |

> [!NOTE]
> Se você utilizar um LED RGB de **Ânodo Comum**, o terminal comum deve ser ligado ao **3.3V**, e a lógica PWM no código deve ser invertida: `255 - valor`.

---

## 3. Explicação Detalhada dos Blocos de Código

### 3.1. Inclusão de Bibliotecas

```cpp
#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>
```

- `<WiFi.h>`: Fornece as rotinas de rádio e inicialização do modo SoftAP (`WiFi.softAP()`).
- `<WebServer.h>`: Biblioteca padrão do core do ESP32 para criar servidores HTTP síncronos, registrar rotas (`server.on()`), capturar parâmetros da URL (`server.arg()`) e enviar respostas HTTP (`server.send()`).

---

### 3.2. Configuração do Ponto de Acesso e Pinos do LED

```cpp
const char* ssid_ap     = "ESP32-RGB-Control";
const char* password_ap = "12345678";

const int PIN_LED_R = 19;
const int PIN_LED_G = 18;
const int PIN_LED_B = 5;

WebServer server(80);
```

- `ssid_ap`: Nome da rede Wi-Fi visível na lista de redes disponíveis nos smartphones.
- `password_ap`: Chave de autenticação WPA2-PSK (deve ter no mínimo 8 caracteres).
- `server(80)`: Instancia o objeto do servidor web na porta TCP padrão para conexões HTTP não-criptografadas (porta 80).

---

### 3.3. Função `atualizarLED()`

```cpp
void atualizarLED() {
  analogWrite(PIN_LED_R, cor_r);
  analogWrite(PIN_LED_G, cor_g);
  analogWrite(PIN_LED_B, cor_b);
}
```

- A função `analogWrite()` no ESP32 gera internamente um sinal PWM via periférico LEDC (LED Controller).
- O valor varia de `0` (LED totalmente apagado / ciclo ativo de 0%) a `255` (brilho máximo / ciclo ativo de 100%).

---

### 3.4. Armazenamento da Interface Web em Memória Flash (`PROGMEM`)

```cpp
const char INDEX_HTML[] PROGMEM = R"rawliteral(
...
)rawliteral";
```

- **`PROGMEM`**: Garante que o texto HTML/CSS/JS seja armazenado na memória **Flash** (ROM) do ESP32, liberando preciosos kilobytes de memória RAM (SRAM) para a pilha de rede.
- **`R"rawliteral(...)rawliteral"`**: Recurso do C++11 (Raw String Literal) que permite escrever blocos contínuos de texto com aspas e quebras de linha sem a necessidade de caracteres de escape (`\"` ou `\n`).

#### Principais Elementos da Interface Web:
1. **Meta Viewport:** `<meta name="viewport" content="width=device-width, initial-scale=1.0">` garante renderização proporcional em telas de celulares.
2. **Sliders HTML5:** Três elementos `<input type="range" min="0" max="255">` com cores temáticas.
3. **Comunicação Assíncrona (AJAX / Fetch API):** O evento `oninput="enviarCor()"` dispara uma requisição HTTP assíncrona com `fetch(`/set?r=${r}&g=${g}&b=${b}`)` sem recarregar a página web, mantendo o controle fluido.
4. **Controle de Vazão (`requisicaoPendente`):** Impede o envio de centenas de requisições simultâneas enquanto o usuário desliza o dedo pelo slider, evitando gargalos na pilha de rede do microcontrolador.

---

### 3.5. Rotas do Servidor Web

#### Rota Raiz: `handleRoot()`
```cpp
void handleRoot() {
  server.send(200, "text/html", INDEX_HTML);
}
```
- Responde com código HTTP `200 OK`, define o cabeçalho `Content-Type: text/html` e envia o conteúdo completo da página web.

#### Rota de Comando: `handleSet()`
```cpp
void handleSet() {
  if (server.hasArg("r")) cor_r = server.arg("r").toInt();
  if (server.hasArg("g")) cor_g = server.arg("g").toInt();
  if (server.hasArg("b")) cor_b = server.arg("b").toInt();

  cor_r = constrain(cor_r, 0, 255);
  cor_g = constrain(cor_g, 0, 255);
  cor_b = constrain(cor_b, 0, 255);

  atualizarLED();
  server.send(200, "text/plain", "OK");
}
```
- `server.hasArg("r")`: Verifica se o parâmetro `r` foi passado na Query String (ex.: `/set?r=255&g=128&b=0`).
- `server.arg("r").toInt()`: Converte o valor textual recebido para inteiro.
- `constrain(...)`: Garante limites estritos entre 0 e 255.
- Dispara `atualizarLED()` e devolve um simples `200 OK` para o navegador.

---

### 3.6. Função `setup()`

```cpp
void setup() {
  ...
  WiFi.mode(WIFI_AP);
  WiFi.softAP(ssid_ap, password_ap);
  ...
  server.on("/", HTTP_GET, handleRoot);
  server.on("/set", HTTP_GET, handleSet);
  server.onNotFound(handleNotFound);

  server.begin();
}
```
1. Configura os pinos como saída (`OUTPUT`).
2. Ativa o rádio no modo Ponto de Acesso com `WiFi.mode(WIFI_AP)` e `WiFi.softAP(...)`.
3. Registra os métodos e URIs associados a cada função de tratamento com `server.on()`.
4. Inicia o daemon do servidor web com `server.begin()`.

---

### 3.7. Função `loop()`

```cpp
void loop() {
  server.handleClient();
}
```
- `server.handleClient()`: Processa novas conexões de clientes TCP, lê cabeçalhos HTTP, despacha a rota correta e envia respostas. Deve ser chamada continuamente em loop sem bloqueios longos (`delay` excessivo).

---

## 4. Passo a Passo para Teste com Celular

1. Grave o código no ESP32.
2. Abra as configurações de Wi-Fi do seu celular e procure pela rede **`ESP32-RGB-Control`**.
3. Conecte-se a ela digitando a senha **`12345678`**.
4. Se o celular avisar *"Rede sem acesso à Internet. Manter conexão?"*, escolha **Sim/Manter**.
5. Abra o navegador do celular (Chrome, Safari, Firefox) e digite na barra de endereços:
   ```
   http://192.168.4.1
   ```
6. A página de controle será carregada. Mova os sliders ou toque nos botões de cores predefinidas para observar a mudança de cor do LED RGB.
