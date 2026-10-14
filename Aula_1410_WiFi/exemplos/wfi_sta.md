# Prática: Conexão Wi-Fi no Modo Estação (STA) no ESP32

- **Código-fonte:** [`wfi_sta.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/wfi_sta.ino)
- **Disciplina:** Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
- **Professor:** Prof. Ronaldo Borges

---

## 1. Visão Geral

No **Modo Estação (STA - Station)**, o microcontrolador ESP32 comporta-se como um cliente de rede convencional (semelhante ao modo como um smartphone ou notebook se conecta ao roteador). Ele associa-se a um Ponto de Acesso (AP) Wi-Fi existente, autentica-se e obtém parâmetros de rede via protocolo DHCP (Dynamic Host Configuration Protocol), tais como:
- Endereço IP local
- Máscara de sub-rede
- Gateway padrão
- Servidores DNS

Essa configuração é a base para a esmagadora maioria das aplicações IoT conectadas à nuvem, permitindo que o ESP32 publique dados em corretores MQTT, consulte APIs REST via HTTP/HTTPS e sincronize relógio via NTP.

---

## 2. Explicação Detalhada dos Blocos de Código

### 2.1. Inclusão de Bibliotecas

```cpp
#include <Arduino.h>
#include <WiFi.h>
```

- `<Arduino.h>`: Fornece os tipos, macros e funções fundamentais do ecossistema Arduino (ex.: `Serial`, `pinMode`, `delay`, `millis`).
- `<WiFi.h>`: Biblioteca nativa do ESP32 para controle da camada de rádio Wi-Fi. Ela encapsula a pilha de protocolos TCP/IP (LwIP) e os drivers de hardware da Espressif, expondo a classe `WiFi`.

---

### 2.2. Definição das Credenciais de Rede

```cpp
const char* ssid     = "SEU_SSID_AQUI";      // Nome da sua rede Wi-Fi
const char* password = "SUA_SENHA_AQUI";     // Senha da sua rede Wi-Fi
```

- `ssid`: Representa o identificador do conjunto de serviços (Service Set Identifier), ou seja, o nome visível da rede Wi-Fi.
- `password`: A chave de segurança (WPA/WPA2/WPA3).
- **Importante:** O ESP32 clássico opera na faixa de frequência de **2.4 GHz** (padrões 802.11 b/g/n). Certifique-se de que o roteador não esteja configurado exclusivamente em 5 GHz.

---

### 2.3. Função `setup()`: Inicialização e Conexão

```cpp
void setup() {
  Serial.begin(115200);
  delay(1000);
```
- `Serial.begin(115200)`: Inicia a interface UART serial com velocidade de 115200 bps para depuração.
- `delay(1000)`: Dá tempo para a UART estabilizar e para o monitor serial se conectar após o reset.

```cpp
  WiFi.mode(WIFI_STA);
```
- `WiFi.mode(WIFI_STA)`: Configura expressamente o ESP32 como estação. Por padrão de fábrica, o ESP32 pode inicializar em modo misto (`WIFI_AP_STA`). Definir `WIFI_STA` desliga a transmissão do SoftAP, economizando memória e energia de rádio.

```cpp
  WiFi.begin(ssid, password);
```
- Inicia o processo de associação e autenticação WPA2 com o roteador em segundo plano.

```cpp
  int tentativas = 0;
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
    tentativas++;

    if (tentativas % 20 == 0) {
      Serial.printf("\n[Status: %d] Ainda aguardando conexao...\n", WiFi.status());
    }
  }
```
- `WiFi.status()`: Retorna o estado atual da máquina de estados do Wi-Fi. Enquanto o valor for diferente de `WL_CONNECTED` (código `3`), o código permanece no loop `while`.
- Códigos comuns de `WiFi.status()`:
  - `0`: `WL_IDLE_STATUS` (em repouso)
  - `1`: `WL_NO_SSID_AVAIL` (rede não encontrada)
  - `3`: `WL_CONNECTED` (conectado com sucesso)
  - `4`: `WL_CONNECT_FAILED` (falha na autenticação/senha errada)
  - `6`: `WL_DISCONNECTED` (desconectado)

```cpp
  Serial.println(WiFi.localIP());
  Serial.println(WiFi.macAddress());
  Serial.println(WiFi.subnetMask());
  Serial.println(WiFi.gatewayIP());
  Serial.println(WiFi.dnsIP());
  Serial.print(WiFi.RSSI());
```
- `WiFi.localIP()`: Retorna o IP atribuído pelo servidor DHCP do roteador (ex.: `192.168.1.105`).
- `WiFi.macAddress()`: Retorna o endereço físico da placa de rede Wi-Fi do chip.
- `WiFi.RSSI()`: Retorna o indicador de intensidade de sinal recebido (Received Signal Strength Indicator) em dBm (ex.: `-55 dBm` indica excelente sinal, enquanto `-85 dBm` indica sinal fraco).

---

### 2.4. Função `loop()`: Monitoramento e Reconexão Automática

```cpp
void loop() {
  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("[Heartbeat] Conectado a '%s' | IP: %s | Sinal: %d dBm\n",
                  ssid,
                  WiFi.localIP().toString().c_str(),
                  WiFi.RSSI());
  } else {
    Serial.println("[AVISO] Conexão Wi-Fi perdida! Tentando reconectar...");
    WiFi.reconnect();
  }

  delay(5000);
}
```

- Realiza um *heartbeat* (batimento de vida) a cada 5 segundos.
- Caso o sinal caia ou o roteador reinicie, `WiFi.status()` deixa de ser `WL_CONNECTED`, disparando `WiFi.reconnect()` para reestabelecer o enlace de forma resiliente.

---

## 3. Roteiro de Testes

1. Abra o arquivo [`wfi_sta.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/wfi_sta.ino).
2. Substitua `"SEU_SSID_AQUI"` e `"SUA_SENHA_AQUI"` pelas credenciais da sua rede Wi-Fi (roteador ou ponto de acesso compartilhado do celular).
3. Conecte o ESP32 ao computador via USB.
4. Compile e envie o código usando o PlatformIO ou a Arduino IDE.
5. Abra o Monitor Serial configurado para **115200 baud**.
6. Observe os pontos de progresso e a exibição do endereço IP local concedido à placa.
