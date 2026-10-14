#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h> //sevidor http
WebServer servidor(80); // porta 80

const int led_R = 5; //d5
const int led_G = 18; //d18
const int led_B = 19; //d19

const char* PAGINA_WEB = "<!DOCTYPE html>..."; //TODO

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
  bool deuCertoCriarOWiFi = WiFi.softAP("SSID", "SENHA"); // substitua com o nome e senha da sua rede Wi-Fi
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

