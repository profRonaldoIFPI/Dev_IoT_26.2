# Prática: Bluetooth Classic (SPP) com ESP32 e Smartphone

- **Código-fonte:** [`bt.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/bt.ino)
- **Disciplina:** Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
- **Professor:** Prof. Ronaldo Borges

---

## 1. Visão Geral

O microcontrolador ESP32 original possui suporte de hardware a **Bluetooth duplo**:
1. **Bluetooth Classic (BR/EDR - Basic Rate/Enhanced Data Rate):** Indicado para streaming contínuo de dados e substituição direta de cabos seriais.
2. **Bluetooth Low Energy (BLE 4.2):** Focado em baixíssimo consumo para periféricos IoT operados a bateria (sensores, wearables) utilizando arquitetura GATT (Serviços e Características).

Neste exemplo prático, utilizamos o **Bluetooth Classic** com o perfil **SPP (Serial Port Profile)**. Esse perfil cria um canal de comunicação de fluxo de bytes (stream) idêntico a uma conexão serial cabeada (`UART`), dispensando módulos externos como o antigo HC-05.

```
+--------------------+        Rádio Bluetooth (SPP)         +--------------------+
|  Smartphone (App)  | <==================================> |       ESP32        |
| Bluetooth Terminal |                                      |  BluetoothSerial   |
+--------------------+                                      +---------+----------+
                                                                      | UART (USB)
                                                                      v
                                                            +--------------------+
                                                            |  PC (Serial Mon)   |
                                                            |    115200 baud     |
                                                            +--------------------+
```

---

## 2. Explicação Detalhada dos Blocos de Código

### 2.1. Inclusão da Biblioteca e Guardas de Compilação

```cpp
#include <Arduino.h>
#include "BluetoothSerial.h"

#if !defined(CONFIG_BT_ENABLED) || !defined(CONFIG_BLUEDROID_ENABLED)
#error "O Bluetooth não está habilitado no SDK! Verifique as configurações do ESP32."
#endif
```

- `"BluetoothSerial.h"`: Biblioteca inclusa no core oficial da Espressif que implementa a pilha Bluedroid SPP.
- `#if !defined(...)`: Diretivas de pré-processador que verificam se os módulos de Bluetooth do FreeRTOS/ESP-IDF estão ativos no ambiente de compilação.

---

### 2.2. Criação do Objeto e Variáveis Globais

```cpp
BluetoothSerial SerialBT;
const char* device_name = "ESP32_BT_IFPI";
const int PIN_LED_BUILDIN = 2;
String bufferBluetooth = "";
```

- `SerialBT`: Objeto que herda da classe `Stream` do Arduino (possuindo métodos como `begin()`, `available()`, `read()`, `write()`, `print()` e `println()`).
- `device_name`: O nome pelo qual o ESP32 será descoberto na busca por dispositivos Bluetooth no celular.
- `PIN_LED_BUILDIN`: O GPIO 2 é o pino comumente conectado ao LED azul onboard nas placas ESP32 DevKit V1.
- `bufferBluetooth`: Variável `String` para acumular caracteres recebidos via rádio até que uma quebra de linha (`\n`) seja identificada.

---

### 2.3. Callback de Eventos de Conexão (`callbackBT`)

```cpp
void callbackBT(esp_spp_cb_event_t event, esp_spp_cb_param_t *param) {
  if (event == ESP_SPP_SRV_OPEN_EVT) {
    Serial.println("\n[Bluetooth] >>> Cliente CONECTADO com sucesso! <<<");
    SerialBT.println("\n--- Bem-vindo ao ESP32 (Dev_IoT IFPI) ---");
    SerialBT.println("Digite mensagens de texto ou comandos ('LED ON', 'LED OFF', 'PING'):");
  } else if (event == ESP_SPP_CLOSE_EVT) {
    Serial.println("\n[Bluetooth] >>> Cliente DESCONECTADO! <<<");
  }
}
```

- Registrado via `SerialBT.register_callback(callbackBT)`.
- `ESP_SPP_SRV_OPEN_EVT`: Disparado no instante em que o aplicativo do celular estabelece o canal de comunicação RFCOMM.
- `ESP_SPP_CLOSE_EVT`: Disparado no momento da perda ou encerramento da conexão pelo celular.
- Esse mecanismo é assíncrono e notifica imediatamente o usuário no Monitor Serial sobre o status da sessão.

---

### 2.4. Interpretador de Comandos (`processarComando`)

```cpp
void processarComando(String cmd) {
  cmd.trim();
  cmd.toUpperCase();

  if (cmd == "LED ON" || cmd == "LIGAR") {
    digitalWrite(PIN_LED_BUILDIN, HIGH);
    SerialBT.println("ESP32: LED Integrado LIGADO [OK]");
  } else if (cmd == "LED OFF" || cmd == "DESLIGAR") {
    digitalWrite(PIN_LED_BUILDIN, LOW);
    SerialBT.println("ESP32: LED Integrado DESLIGADO [OK]");
  } else if (cmd == "PING") {
    SerialBT.println("ESP32: PONG! (Conexão ativa)");
  } else if (cmd.length() > 0) {
    SerialBT.printf("ESP32 Eco: \"%s\"\n", cmd.c_str());
  }
}
```

- `cmd.trim()`: Remove espaços em branco, quebras de linha (`\r`, `\n`) do início e fim.
- `cmd.toUpperCase()`: Torna a interpretação *case-insensitive* (não diferencia maiúsculas de minúsculas).
- Demonstra como realizar controle remoto de atuadores por mensagens simples de texto, além de ecoar mensagens genéricas.

---

### 2.5. Função `setup()`

```cpp
void setup() {
  Serial.begin(115200);
  pinMode(PIN_LED_BUILDIN, OUTPUT);
  digitalWrite(PIN_LED_BUILDIN, LOW);

  SerialBT.register_callback(callbackBT);
  SerialBT.begin(device_name);
}
```

- Configura a porta serial física do PC em 115200 bps.
- Define o pino do LED como saída.
- Associa o callback de eventos.
- Executa `SerialBT.begin(device_name)`, tornando o ESP32 visível (*discoverable*) para pareamento nas proximidades.

---

### 2.6. Função `loop()`: Ponte Serial Bidirecional

```cpp
void loop() {
  // 1. Monitor Serial do PC -> Celular
  if (Serial.available()) {
    String msgPC = Serial.readStringUntil('\n');
    msgPC.trim();
    if (msgPC.length() > 0) {
      SerialBT.printf("PC: %s\n", msgPC.c_str());
    }
  }

  // 2. Celular -> Monitor Serial do PC e Processamento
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
```

- Cria uma ponte transparente:
  - O que é digitado no teclado do PC é transmitido para a tela do smartphone.
  - O que é digitado no smartphone é recebido caractere por caractere, montado no buffer e despachado para a função de comando ao detectar o final de linha.

---

## 3. Roteiro Prático de Uso com Smartphone

1. Grave o código no ESP32 e deixe o Monitor Serial aberto no PC (115200 baud).
2. No seu smartphone Android, instale o aplicativo **Serial Bluetooth Terminal** (desenvolvido por Kai Morich, disponível na Google Play Store).
3. Ative o Bluetooth do celular, abra a lista de dispositivos disponíveis e pareie com **`ESP32_BT_IFPI`**.
4. Abra o aplicativo **Serial Bluetooth Terminal**:
   - Toque no menu lateral (três barras) -> **Devices** -> aba **Bluetooth Classic**.
   - Selecione **ESP32_BT_IFPI**.
   - Toque no ícone de conexão (elo de corrente no canto superior direito).
5. Você verá a mensagem de boas-vindas no aplicativo e a mensagem de conexão no Monitor Serial do PC.
6. Teste os comandos:
   - Digite `LED ON` e envie: o LED azul do ESP32 acenderá e o app receberá a confirmação.
   - Digite `LED OFF` e envie: o LED apagará.
   - Digite `PING` e receba `PONG!`.
   - Digite qualquer frase no PC e veja-a chegar no celular, e vice-versa.
