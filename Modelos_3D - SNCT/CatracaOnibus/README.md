# Maquete Funcional de Catraca Tripé em OpenSCAD (ESP32 + Solenoide + Encoder Óptico)

Conjunto paramétrico de modelos 3D em **OpenSCAD** para impressão em peças separadas de uma maquete funcional em escala da catraca tripé (`catraca.jpg`), projetada com encaixes exatos para os dois atuadores/sensores fornecidos:

1. **Mini Solenoide JF-0530B (12 VDC, 1 A, 5 N, curso 10 mm)** — travamento e liberação do rotor (`Mini Solenoide.jpg` / `Mini Solenoide_medidas.png`).
2. **Módulo Sensor Encoder Óptico de Fenda MH-Sensor-Series (LM393)** — detecção de início e conclusão de giro de 120° (`encoder.webp` / `encoder_desenho_tecnico.svg`).

---

## Estrutura de Arquivos

| Arquivo | Função | Observação de Uso / Impressão |
| :--- | :--- | :--- |
| [config.scad](file:config.scad) | Parâmetros globais, tolerâncias FDM e dimensões exatas dos componentes | Abrir diretamente exibe o *preview* em corte do mecanismo |
| [componentes_referencia.scad](file:componentes_referencia.scad) | Modelos 1:1 do encoder óptico e do mini solenoide (travado/liberado) | Apenas referência visual (não imprimir) |
| [01_base.scad](file:01_base.scad) | Base `130 × 110 × 6 mm`, colar, nervuras laterais e túnel traseiro de cabos | Exportar `stl/01_base.stl` (1x) |
| [02_coluna.scad](file:02_coluna.scad) | Coluna vertical oca `44 × 36 × 180 mm` com duto interno e espiga superior | Exportar `stl/02_coluna.stl` (1x) |
| [03_cabecote.scad](file:03_cabecote.scad) | Cabeçote facetado com mancais frontal/traseiro, berço do solenoide e trilho do encoder | Exportar `stl/03_cabecote.stl` (1x) |
| [04_tampa_cabecote.scad](file:04_tampa_cabecote.scad) | Tampa superior removível chanfrada com abas de alinhamento | Exportar `stl/04_tampa_cabecote.stl` (1x) |
| [05_rotor_interno.scad](file:05_rotor_interno.scad) | Peça única: disco de travamento (`Ø32 mm`, 3 entalhes a 120°) + disco encoder (`Ø44 mm`, 3 fendas) | Exportar `stl/05_rotor_interno.stl` (1x) |
| [06_cubo_tripe.scad](file:06_cubo_tripe.scad) | Cubo cônico com 3 alojamentos a 45° (120° entre si) + tampa frontal decorativa | Exportar `stl/06_cubo_tripe.stl` (1x) |
| [07_eixo_e_travas.scad](file:07_eixo_e_travas.scad) | Eixo principal chaveado (`7,2 × 7,2 mm` / cauda `Ø7,0 mm`), `bucha_traseira` (`Ø10,0 / Ø7,3 mm`, parede `1,35 mm`), clipe `trava_eixo` e 2 pinos | Exportar `stl/07_eixo_e_travas.stl` (1x) |
| [08_braco.scad](file:08_braco.scad) | Braço tubular `Ø14 × 120 mm` com espiga de encaixe `Ø13,5 × 15,5 mm` | Exportar `stl/08_braco.stl` (**imprimir 3x**) |
| [catraca_completa.scad](file:catraca_completa.scad) | Montagem mestre com modos `montado`, `corte_mecanismo`, `explodido` e `mesa_impressao` | Visualização e conferência geral |
| [vista_explodida.scad](file:vista_explodida.scad) | Vista explodida interativa em 3D com peças travadas, linhas-guia, corte e Customizer | Inspeção de detalhes internos e encaixes |

Os arquivos `.stl` pré-compilados encontram-se na pasta `stl/` e as imagens de validação na pasta `renders/`.

---

## Parâmetros Recomendados de Impressão 3D (FDM)

Todas as peças já são exportadas nos arquivos `.stl` na orientação plana ideal (`Z = 0`) para impressão **sem necessidade de suportes**:

- **Material:** PLA+ ou PETG (PETG recomendado para o `05_rotor_interno`, `07_eixo_e_travas` e `03_cabecote` por maior resistência ao impacto da mola/êmbolo).
- **Altura de camada:** `0,20 mm` (`0,16 mm` opcional para `05_rotor_interno` e `07_eixo_e_travas`).
- **Perímetros (paredes):** `4` paredes para peças estruturais (`05_rotor_interno`, `06_cubo_tripe`, `07_eixo_e_travas`, `08_braco`) e `3` paredes para `01_base`, `02_coluna`, `03_cabecote` e `04_tampa_cabecote`.
- **Preenchimento (Infill):** `25%–30%` (Gyroid ou Grade) no corpo; `60%–100%` no `07_eixo_e_travas` e `05_rotor_interno`.
- **Adesão na mesa:** *Brim* opcional de `4–5 mm` recomendado apenas para `02_coluna` e `08_braco` devido à altura vertical.

---

## Lista de Fixadores e Eletrônica

- `2×` Parafuso **M3 × 8 mm** (fixação do Mini Solenoide JF-0530B no berço interno).
- `1×` Parafuso **M2,5 × 6 mm** (fixação da placa do Encoder Óptico no trilho lateral).
- `1×` Parafuso **M3 × 10 mm** + arruela (fixação frontal do `06_cubo_tripe` na ponta do eixo antes de encaixar a `tampa_cubo`).
- `4×` Parafusos **M3 × 10 mm** (fechamento da `04_tampa_cabecote`).
- `2×` Parafusos **M3 × 10 mm** (travamento opcional da coluna no colar da base).
- **Eletrônica de controle:** ESP32 + módulo MOSFET canal N (ex.: IRLZ44N / módulo HW-532) + diodo flyback (ex.: 1N4007 / 1N5819) em paralelo com a bobina do solenoide 12 VDC + fonte 12 V (≥ 2 A) com regulador *step-down* 5 V/3,3 V para o ESP32.

---

## Ordem Recomendada de Montagem Mecânica

1. **Preparar os cabos:** Conecte os 4 fios DuPont no encoder (`VCC`, `GND`, `D0`, `A0`) e passe tanto o chicote do encoder quanto os fios do solenoide pelo duto da coluna (`02_coluna`) saindo pelo túnel traseiro da base (`01_base`).
2. **Instalar o Encoder Óptico (`03_cabecote`):** Com o cabeçote aberto pelo topo, deslize a PCB do encoder de trás para frente (`+u`) nos trilhos da parede lateral esquerda até encostar no batente frontal e prenda com o parafuso **M2,5 × 6 mm**.
3. **Instalar o Mini Solenoide (`03_cabecote`):** Posicione o JF-0530B sob a placa do berço inclinado (entre as guias laterais) e aperte os **2× parafusos M3 × 8 mm** de cima para baixo nos furos roscados da armação metálica.
4. **Montar Rotor, Eixo e Travas:**
   - Posicione `05_rotor_interno` dentro do cabeçote alinhando a borda do disco encoder (`Ø44 mm`) no centro da fenda de `4,8 mm` do sensor óptico.
   - Insira o eixo principal (`07_eixo_e_travas`) pela face frontal (45°), atravessando o mancal frontal e o furo quadrado do rotor até sair pelo mancal traseiro.
   - Deslize a `bucha_traseira` sobre a cauda quadrada do eixo dentro do mancal traseiro e encaixe o clipe em U `trava_eixo` na canaleta traseira do eixo.
5. **Montar Cubo Tripé e Braços:**
   - Encaixe os 3 braços (`08_braco`) nos alojamentos a 45° do `06_cubo_tripe` (pode usar uma gota de cola cianoacrilato ou prensa firme).
   - Encaixe o `06_cubo_tripe` na ponta quadrada frontal do eixo, fixe com o parafuso **M3 × 10 mm** central e pressione a tampa frontal decorativa (`tampa_cubo`).
6. **Acoplar Coluna, Base e Tampa:** Encaixe o cabeçote sobre a espiga da coluna (`02_coluna`), fixe a coluna no colar da base (`01_base`) com os fios saindo pelo túnel traseiro e feche `04_tampa_cabecote` com os 4 parafusos M3.

---

## Lógica de Operação (ESP32 + App Android)

1. **Estado Repouso / Travado:** Solenoide desenergizado (`GPIO = LOW`); a mola empurra o êmbolo `Ø6 mm` para dentro de um dos entalhes do disco de travamento. A fenda óptica de `270°` está alinhada com o sensor (`D0 = LOW`, feixe livre).
2. **Liberação pelo App Android:** O app envia comando via Wi-Fi/BLE ao ESP32, que energiza o solenoide (`GPIO = HIGH`), recuando o êmbolo em `10 mm` para fora do disco (`Ø32 mm`).
3. **Detecção de Giro:**
   - Ao empurrar o braço, o disco encoder interrompe o feixe infravermelho (`D0: LOW -> HIGH`). Assim que o giro iniciar, o ESP32 já pode desligar o solenoide (economizando corrente e evitando aquecimento): a ponta do êmbolo deslizará suavemente pela borda circular até travar automaticamente no próximo entalhe de 120°.
   - Ao completar os 120°, a próxima fenda óptica alinha-se ao sensor (`D0: HIGH -> LOW`), confirmando a passagem do usuário para o app Android e incrementando o contador de giros.
4. **Timeout de Segurança:** Se o usuário não girar a catraca em ~5 s após a liberação, o ESP32 desenergiza o solenoide e cancela a liberação.
