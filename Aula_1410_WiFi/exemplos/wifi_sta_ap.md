# Prática: Modo Misto (AP + STA) no ESP32

- **Código-fonte:** [`wifi_sta_ap.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/wifi_sta_ap.ino)
- **Disciplina:** Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
- **Professor:** Prof. Ronaldo Borges

---

## 1. Visão Geral

O ESP32 é capaz de operar simultaneamente como **Cliente (STA)** e como **Ponto de Acesso (AP)** através do modo misto `WIFI_AP_STA`.

Nesse modo de operação:
1. **Interface STA:** Conecta-se ao roteador principal, obtendo acesso à internet, serviços em nuvem ou à rede corporativa/acadêmica.
2. **Interface SoftAP:** Cria uma rede Wi-Fi própria, permitindo que operadores de campo ou usuários conectem seus smartphones para configuração direta ou monitoramento local.

```
       +-----------------------+
       | Roteador Wi-Fi (IFPI) |
       |     192.168.1.1       |
       +-----------+-----------+
                   |
                   | Modo STA (ex.: 192.168.1.45)
                   v
       +-----------+-----------+
       |   ESP32 (WIFI_AP_STA) |
       +-----------+-----------+
                   ^
                   | Modo AP (ex.: 192.168.4.1)
                   |
       +-----------+-----------+
       | Smartphone do Usuário |
       +-----------------------+
```

### Casos de Uso Reais em IoT
- **Wi-Fi Manager / Portal Captivo:** Se a rede Wi-Fi local mudar de nome ou senha, o dispositivo abre um SoftAP de resgate para que o usuário reconfigure as credenciais pelo navegador sem precisar plugar o cabo USB para reprogramação.
- **Roteamento e Gateway IoT:** Recepção de dados de sensores locais via SoftAP e envio agregado para a nuvem via interface STA.
- **Manutenção e Diagnóstico Local:** Inspeção de logs de telemetria diretamente no ponto de instalação física.

---

## 2. Explicação Detalhada dos Blocos de Código

### 2.1. Inclusão de Biblioteca e Credenciais Duplas

```cpp
#include <Arduino.h>
#include <WiFi.h>

// Credenciais da rede externa (onde o ESP32 é cliente)
const char* sta_ssid     = "SEU_SSID_AQUI";
const char* sta_password = "SUA_SENHA_AQUI";

// Credenciais da rede gerada pelo próprio ESP32
const char* ap_ssid      = "ESP32-Rede-Local";
const char* ap_password  = "senha-segura-123";
```

- São declarados dois pares independentes de credenciais: um para a conexão de saída (STA) e outro para a rede local gerada (AP).

---

### 2.2. Função `setup()`: Inicialização Paralela das Interfaces

```cpp
void setup() {
  Serial.begin(115200);
  delay(1000);

  WiFi.mode(WIFI_AP_STA);
```
- `WiFi.mode(WIFI_AP_STA)`: Habilita os dois contextos de hardware de rádio virtual no stack TCP/IP do ESP32.

```cpp
  // 1. Inicialização do SoftAP
  bool apStatus = WiFi.softAP(ap_ssid, ap_password);
  if (apStatus) {
    Serial.println(WiFi.softAPIP());
  }
```
- O SoftAP é inicializado imediatamente. Isso garante que a rede local já esteja acessível mesmo que o roteador externo esteja desligado ou demore a responder.

```cpp
  // 2. Inicialização do Modo Estação com Timeout
  WiFi.begin(sta_ssid, sta_password);

  int timeout = 0;
  while (WiFi.status() != WL_CONNECTED && timeout < 25) {
    delay(500);
    Serial.print(".");
    timeout++;
  }
```
- A tentativa de conexão STA é realizada com um contador de tempo limite (`timeout < 25`, aprox. 12,5 segundos).
- Caso o roteador externo não esteja disponível, o microcontrolador não entra em loop infinito travando a execução; o código continua e o Ponto de Acesso permanece plenamente ativo.

```cpp
  Serial.println(WiFi.softAPIP());
  Serial.println(WiFi.localIP());
```
- O ESP32 possui agora **dois endereços IP distintos**:
  - `WiFi.softAPIP()`: Acessível pelos dispositivos conectados à sua rede Wi-Fi própria (ex.: `192.168.4.1`).
  - `WiFi.localIP()`: Acessível por qualquer dispositivo conectado à rede Wi-Fi do roteador principal (ex.: `192.168.1.55`).

---

### 2.3. Função `loop()`: Monitoramento de Estações Conectadas

```cpp
void loop() {
  static int clientesAnteriores = -1;
  int clientesConectados = WiFi.softAPgetStationNum();

  if (clientesConectados != clientesAnteriores) {
    clientesAnteriores = clientesConectados;
    Serial.printf("[Status AP] Dispositivos conectados a rede '%s': %d\n", ap_ssid, clientesConectados);
  }

  delay(3000);
}
```

- `WiFi.softAPgetStationNum()`: Função que consulta o driver Wi-Fi para saber quantos clientes (smartphones, PCs) estão conectados ao SoftAP do ESP32 naquele momento.
- O código imprime uma notificação apenas quando o número de clientes varia, evitando poluição no log serial.

---

## 3. Roteiro de Testes

1. Configure as variáveis `sta_ssid` e `sta_password` com a sua rede Wi-Fi e grave no ESP32.
2. Abra o Monitor Serial (115200 baud).
3. Verifique que a saída serial exibirá dois IPs diferentes:
   - Um IP para o SoftAP (`192.168.4.1`).
   - Um IP atribuído pelo seu roteador (ex.: `192.168.0.x` ou `10.0.0.x`).
4. Conecte o seu smartphone à rede `ESP32-Rede-Local`.
5. Observe no Monitor Serial a mensagem indicando `Dispositivos conectados: 1`.
