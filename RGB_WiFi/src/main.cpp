#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h> //sevidor http
WebServer servidor(80); // porta 80

const int led_R = 5; //d5
const int led_G = 18; //d18
const int led_B = 19; //d19

const char* PAGINA_WEB = R"rawliteral(<!DOCTYPE html>
<html lang="pt_br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>RGB_WiFi</title>
    <style>
        form {
            display: flex;
            flex-direction: column;
            gap: 2rem;
            align-items: center;
        }
    </style>
</head>
<body>
    <form action="/leds" method="GET">
        <label for="red">R</label>
        <input type="range" id="red" name="R" min="0" max="255" value="0">
        <label for="green">G</label>
        <input type="range" id="green" name="G" min="0" max="255" value="0">
        <label for="blue">B</label>
        <input type="range" id="blue" name="B" min="0" max="255" value="0">
    </form>
    <script>
        const form = document.querySelector("form");
        form.addEventListener("input",(event)=>{
            if(event.target.matches("input")){
                form.requestSubmit();
            }
        });
    </script>
</body>
</html>)rawliteral";

void rotaRaiz() {
  servidor.send(200, "text/html", PAGINA_WEB);
}
int v_R, v_G, v_B; //0 a 255
void rotaLeds() {
  if(servidor.hasArg("R")) { //CHEGOU ALGUM DADO COM O NOME R?
    v_R = servidor.arg("R").toInt(); //CONVERTE O VALOR DE "R" PARA INTEIRO
    analogWrite(led_R, v_R); //GRAVA O VALOR RECEBIDO NO PINO DO LED VERMELHO
  }
  if(servidor.hasArg("G")) {
    v_G = servidor.arg("G").toInt();
    analogWrite(led_G, v_G);
  }
  if(servidor.hasArg("B")) {
    v_B = servidor.arg("B").toInt();
    analogWrite(led_B, v_B);
  }
}


void setup() {
  pinMode(led_R, OUTPUT);
  pinMode(led_G, OUTPUT);
  pinMode(led_B, OUTPUT);
  digitalWrite(led_R, LOW);
  digitalWrite(led_G, LOW);
  digitalWrite(led_B, LOW);

  Serial.begin(115200);
  WiFi.mode(WIFI_AP); // define o modo de operação como ponto de acesso
  bool deuCertoCriarOWiFi = WiFi.softAP("ESP32_Professor", "12345678"); // substitua com o nome e senha da sua rede Wi-Fi
  if(deuCertoCriarOWiFi) {
      Serial.print("IP do servidor: ");
      Serial.println(WiFi.softAPIP());
  } else {
      ESP.restart(); // reinicia o ESP32.
  }
  // aqui iremos configurar as rotas do servidor http
  servidor.on("/", rotaRaiz); // quando o cliente acessar a raiz do servidor, chama a função rotaRaiz
  servidor.on("/leds", rotaLeds); // quando o cliente acessar a rota /
  servidor.begin(); // inicia o servidor http
}
void loop() {
  servidor.handleClient(); // como um listem (fica escutando requisições http);
}

