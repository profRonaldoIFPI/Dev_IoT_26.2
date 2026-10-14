# Prática: Atualização de Firmware Over-The-Air (OTA) no ESP32

- **Código-fonte:** [`OTA.ino`](file:///home/rpb/IFPI_26.2/Desenvolvimento%20para%20Internet%20das%20Coisas/Dev_IoT_26.2/Aula_1410_WiFi/exemplos/OTA.ino)
- **Disciplina:** Desenvolvimento para Internet das Coisas (Dev_IoT) - IFPI
- **Professor:** Prof. Ronaldo Borges

---

## 1. Visão Geral

A tecnologia **OTA (Over-The-Air)** permite atualizar o código (firmware) gravado na memória Flash do ESP32 remotamente através da conexão Wi-Fi, dispensando a necessidade de conectar a placa à porta USB do computador.

### Por que o OTA é fundamental em IoT?
- **Dispositivos em Locais Inacessíveis:** Sensores instalados em postes, telhados, dutos industriais ou caixas estanques não precisam ser desmontados para receber correções de bugs ou novas funcionalidades.
- **Ciclo de Atualização Contínua:** Permite manter frotas inteiras de dispositivos atualizados em campo de forma centralizada e automatizada.
- **Arquitetura de Partição Dupla (A/B Partitioning):** O ESP32 grava a nova versão em uma partição secundária (`ota_1`). Apenas se a gravação e a validação do checksum ocorrerem sem falhas, o ponteiro de inicialização (*bootloader*) é chaveado para a nova partição. Se a energia cair no meio do upload, o dispositivo não fica "bricado", reiniciando com segurança na versão anterior (`ota_0`).

```
+--------------------------------------------------------------+
|                    Memória Flash do ESP32                    |
+--------------+--------------+-----------------+--------------+
|  Bootloader  | Partição NVS | Partição OTA_0  | Partição OTA_1
|  & Tabela    | (Configs)    | (Versão Atual)  | (Novo Upload)|
+--------------+--------------+-----------------+--------------+
```

---

## 2. Explicação Detalhada dos Blocos de Código

### 2.1. Inclusão de Bibliotecas

```cpp
#include <Arduino.h>
#include <WiFi.h>
#include <ESPmDNS.h>
#include <WiFiUdp.h>
#include <ArduinoOTA.h>
```

- `<WiFi.h>`: Conexão à rede local para tráfego TCP/IP.
- `<ESPmDNS.h>`: Protocolo Multicast DNS (ex.: `ESP32-DevIoT-OTA.local`), permitindo que a IDE descubra o microcontrolador na rede local pelo nome sem saber previamente o IP.
- `<WiFiUdp.h>`: Suporte a pacotes UDP utilizados no handshake e descoberta de rede do OTA.
- `<ArduinoOTA.h>`: Biblioteca de gerenciamento de transferências de firmware via protocolo OTA da Espressif.

---

### 2.2. Configuração de Hostname e Callbacks de Eventos

Na função `setup()`:

```cpp
ArduinoOTA.setHostname("ESP32-DevIoT-OTA");
// ArduinoOTA.setPassword("admin123");
```
- `setHostname`: Define o nome de rede do dispositivo que aparecerá na lista de portas de rede da IDE.
- `setPassword`: (Opcional) Adiciona uma camada de autenticação para que apenas usuários autorizados consigam fazer o upload de novo firmware.

```cpp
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
    ...
  });
```

- **`onStart`:** Disparado logo após a negociação inicial com o computador de upload. Pode ser usado para desativar periféricos críticos, parar motores ou salvar estados na EEPROM/NVS antes de iniciar a gravação.
- **`onEnd`:** Disparado quando o último pacote de firmware foi gravado e verificado com sucesso, imediatamente antes do reinício do chip.
- **`onProgress`:** Callback chamado repetidamente conforme novos blocos de código chegam, permitindo calcular a porcentagem concluída e exibir o progresso em tempo real.
- **`onError`:** Identifica falhas específicas (autenticação inválida, porta fechada, perda de pacotes, erro de checksum).

```cpp
ArduinoOTA.begin();
```
- Inicia o daemon escutando na porta UDP/TCP padrão (`3232`).

---

### 2.3. Função `loop()`: Manutenção do Serviço e Tarefas Não-Bloqueantes

```cpp
void loop() {
  ArduinoOTA.handle();

  static unsigned long ultimoTempo = 0;
  if (millis() - ultimoTempo >= 1000) {
    ultimoTempo = millis();
    digitalWrite(PIN_LED, !digitalRead(PIN_LED));
  }
}
```

- **`ArduinoOTA.handle()`:** Deve ser chamado em toda iteração do `loop()`. É ele quem atende às requisições do computador para iniciar a transferência de firmware.
- **Atenção Crítica:** Evite o uso de `delay()` longos no `loop()`. Se o processador ficar preso dentro de uma rotina bloqueante, o handshake do OTA expira por timeout. Use a técnica com `millis()` mostrada no exemplo do LED para tarefas temporizadas.

---

## 3. Como Fazer o Upload do Firmware sem Fio

### Método 1: Pelo PlatformIO

No arquivo `platformio.ini` do seu projeto, basta adicionar as seguintes diretivas apontando para o IP exibido pelo ESP32 no primeiro boot:

```ini
[env:esp32doit-devkit-v1]
platform = espressif32
board = esp32doit-devkit-v1
framework = arduino
upload_protocol = espota
upload_port = 192.168.1.105 ; Substitua pelo IP local real do seu ESP32
; upload_flags = --auth=admin123 ; Se você definiu senha
```

Em seguida, basta clicar em **Upload** no PlatformIO: a compilação será feita no PC e o binário será enviado pela rede Wi-Fi via socket TCP!

### Método 2: Pela Arduino IDE

1. O primeiro upload **obrigatoriamente** deve ser feito via cabo USB para gravar o código base com o OTA ativado.
2. Com o ESP32 e o computador conectados à mesma rede Wi-Fi, abra o menu **Ferramentas -> Porta**.
3. Uma seção chamada **Portas de Rede** listará: `ESP32-DevIoT-OTA at 192.168.x.x`.
4. Selecione essa porta de rede e clique no botão **Carregar**. O upload ocorrerá sem fio.
