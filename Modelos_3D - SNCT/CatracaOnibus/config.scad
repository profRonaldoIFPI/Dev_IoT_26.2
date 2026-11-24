// =============================================================================
// config.scad - Parâmetros globais, dimensões dos componentes e tolerâncias
// Projeto: Maquete Funcional de Catraca Tripé (ESP32 + Solenoide + Encoder)
// Unidades: milímetros (mm)
// =============================================================================

use <catraca_completa.scad>

// Resolução de curvas para exportação STL limpa
$fn = 64;

// -----------------------------------------------------------------------------
// Tolerâncias de impressão 3D (FDM padrão - bico 0.4 mm)
// -----------------------------------------------------------------------------
folga_encaixe = 0.25;   // Encaixes estruturais (coluna, tampa, cubo, berços)
folga_eixo    = 0.30;   // Folga de rotação nos mancais (eixo Ø10 -> furo Ø10.6? Ajustado p/ Ø10.4)
folga_mancal  = 0.20;   // Raio extra para furo do mancal (Ø10.0 -> Ø10.4)
folga_chaveta = 0.30;   // Folga do quadrado chaveado (eixo 7.2 -> furo 7.5)

// -----------------------------------------------------------------------------
// Dimensões exatas: Sensor Encoder Óptico de Fenda (encoder_desenho_tecnico.svg)
// -----------------------------------------------------------------------------
enc_pcb_comp            = 31.2;
enc_pcb_larg            = 14.1;
enc_pcb_esp             = 1.5;
enc_sensor_larg         = 14.0;
enc_sensor_comp         = 5.0;
enc_sensor_alt          = 11.5;   // Altura das torres sobre a PCB (13.0 total)
enc_sensor_recuo_front  = 0.3;    // Distância da borda frontal da PCB ao sensor
enc_fenda_larg          = 4.8;
enc_fenda_prof          = 7.5;    // Fundo da fenda fica a 4.0 mm da face superior da PCB
enc_furo_diam           = 2.6;
enc_furo_dist_tras      = 6.8;    // 5.5 mm borda-a-borda + 1.3 mm raio
enc_pinos_comp          = 5.6;
enc_pinos_alt_pcb       = 3.2;
enc_pinos_passo         = 2.54;

// -----------------------------------------------------------------------------
// Dimensões exatas: Mini Solenoide JF-0530B (Mini Solenoide_medidas.png)
// -----------------------------------------------------------------------------
sol_corpo_comp          = 30.0;
sol_corpo_larg          = 13.0;   // Face onde ficam os 2 furos M3
sol_corpo_alt           = 15.5;
sol_furos_dist          = 15.0;   // Centros a ±7.5 mm do centro do corpo
sol_furos_diam          = 3.0;
sol_porca_comp          = 8.0;    // Projeção traseira em repouso
sol_curso               = 10.0;   // Curso de retração
sol_embolo_mola_comp    = 11.0;
sol_embolo_ponta_comp   = 8.0;
sol_embolo_proj_repouso = sol_embolo_mola_comp + sol_embolo_ponta_comp; // 19.0 mm
sol_embolo_diam         = 6.0;
sol_embolo_fenda        = 1.6;
sol_embolo_furo         = 2.0;

// -----------------------------------------------------------------------------
// Parâmetros estruturais da maquete (inspirada em catraca.jpg)
// -----------------------------------------------------------------------------
parede_esp              = 3.2;

// 01_base
base_comp               = 130.0;  // Eixo X: -45 a +85 (mais comprida à frente p/ estabilidade)
base_x_min              = -45.0;
base_x_max              = 85.0;
base_larg               = 110.0;  // Eixo Y: -55 a +55
base_esp                = 6.0;
base_colar_alt          = 20.0;   // Z = 6 a 26
base_furo_diam          = 5.5;    // 4 furos de fixação nos cantos

// 02_coluna
col_larg_x              = 44.0;   // X: -22 a +22
col_larg_y              = 36.0;   // Y: -18 a +18
col_alt_util            = 180.0;  // Corpo principal de Z = 6 a Z = 186
col_z_base              = base_esp; // 6.0
col_z_topo              = col_z_base + col_alt_util; // 186.0
col_espiga_sup_alt      = 10.0;   // Encaixe na base do cabeçote (Z = 186 a 196)
col_espiga_x            = 37.2;   // Parede da espiga 3.0 mm
col_espiga_y            = 29.2;

// 03_cabecote e 04_tampa_cabecote
cab_x_tras              = -30.0;
cab_x_frente_inf        = 22.0;   // Alinhado com face frontal da coluna
cab_x_frente_sup        = 90.0;
cab_larg_y              = 76.0;   // Y: -38 a +38 (interno Y: -34.4 a +34.4)
cab_parede              = 3.6;
cab_z_base              = col_z_topo; // 186.0
cab_z_topo              = 291.0;  // Borda superior do corpo do cabeçote (tampa vai de 291 a 304)
tampa_alt               = 13.0;   // Z = 291 a 304
tampa_chanfro           = 12.0;   // Chanfro frontal superior característico

// Origem do referencial local do mecanismo (u, v, w) na face frontal inclinada a 45°
// Face externa de 45° satisfaz: X - Z = orig_x - orig_z = -190
orig_mecanismo          = [64.0, 0.0, 254.0];

// -----------------------------------------------------------------------------
// Parâmetros cinemáticos do rotor, trava e encoder (referencial local u, v, w)
// -----------------------------------------------------------------------------
// Discos do rotor (05_rotor_interno)
rotor_w_trava           = -18.0;  // Centro do disco de travamento (w in [-22.5, -13.5])
rotor_esp_trava         = 9.0;
rotor_r_trava           = 16.0;   // Ø32 mm
rotor_r_entalhe         = 11.0;   // Profundidade do entalhe = 5.0 mm
rotor_entalhe_larg      = 6.8;    // Folga para êmbolo Ø6.0 mm

rotor_w_enc             = -26.5;  // Centro do disco do encoder (w in [-27.5, -25.5])
rotor_esp_enc           = 2.0;
rotor_r_enc             = 22.0;   // Ø44 mm
rotor_r_fenda_enc_in    = 16.0;   // Raio interno das fendas ópticas
num_fendas_encoder      = 3;      // 3 fendas a 120° (pode mudar para 6 ou 12)
larg_fenda_encoder_deg  = 16.0;   // Abertura angular da fenda óptica (graus)

// Eixo e mancais (07_eixo_e_travas)
eixo_diam_mancal        = 10.0;
mancal_diam_furo        = eixo_diam_mancal + 2 * folga_mancal; // 10.4 mm
eixo_quad_lado          = 7.2;
rotor_furo_quad         = eixo_quad_lado + folga_chaveta;      // 7.5 mm
eixo_chanfro_quad       = 0.7;    // Chanfro nas arestas do quadrado p/ passar livre no mancal Ø10.4
eixo_cauda_diam         = 7.0;    // Cauda traseira cilíndrica (passa livre pelo rotor 7.5x7.5 mm)
bucha_furo_diam         = eixo_cauda_diam + folga_eixo;        // 7.3 mm (parede uniforme 1.35 mm p/ bico 0.4 mm)
eixo_plano_impressao    = -3.20;  // Base plana contínua (2.84 mm de apoio na cauda Ø7.0 e 7.2 mm no quadrado)

mancal_tras_w_inicio    = -35.0;
mancal_tras_w_fim       = -29.0;
eixo_w_tras             = -40.5;
eixo_w_frente           = 21.0;

// Posicionamento do Mini Solenoide no cabeçote (ao longo de -u, v = 0, w = -18.0)
sol_u_frente            = -30.5;  // Corpo em u in [-60.5, -30.5]
sol_u_tras              = sol_u_frente - sol_corpo_comp; // -60.5
sol_w_centro            = rotor_w_trava;                 // -18.0

// Posicionamento do Encoder Óptico no cabeçote (parede v < 0 -> lado +Y)
enc_v_pcb_base          = -29.5;  // Face inferior da PCB (-29.5); face superior (-28.0)
enc_u_centro_sensor     = 0.0;    // Torres de 5.0 mm centradas em u = 0 (u in [-2.5, +2.5])
enc_u_frente_pcb        = enc_u_centro_sensor + enc_sensor_comp / 2 + enc_sensor_recuo_front; // +2.8
enc_u_tras_pcb          = enc_u_frente_pcb - enc_pcb_comp; // -28.4
enc_w_centro            = rotor_w_enc; // -26.5

// Cubo do tripé e braços (06_cubo_tripe e 08_braco)
cubo_w_base             = 1.0;
cubo_alt                = 28.0;   // w in [1.0, 29.0]
cubo_r_base             = 30.0;   // Ø60 mm na base
cubo_r_topo             = 20.0;   // Ø40 mm na frente
cubo_ang_braco          = 45.0;   // Inclinação dos braços em relação ao eixo w
cubo_w_orig_braco       = 2.0;    // Ponto de interseção dos eixos dos braços sobre w
cubo_s_inicio_encaixe   = 17.0;   // Início do furo do braço ao longo do eixo do braço
cubo_prof_encaixe       = 16.0;   // Profundidade útil do encaixe

braco_diam              = 14.0;
braco_comp_total        = 120.0;
braco_espiga_comp       = 15.5;
braco_espiga_diam       = braco_diam - 0.5; // 13.5 mm (encaixe firme no furo Ø13.85..14.0)

// -----------------------------------------------------------------------------
// Transformação entre coordenadas globais (X,Y,Z) e locais do mecanismo (u,v,w)
// +u: paralelo à face 45°, para cima e frente  (+(X+Z)/sqrt(2))
// +v: lateral horizontal                      (-Y)
// +w: perpendicular à face 45°, para fora     (+(X-Z)/sqrt(2))
// -----------------------------------------------------------------------------
module para_espaco_mecanismo() {
    translate(orig_mecanismo)
        rotate([0, 135, 0])
            rotate([0, 0, 180])
                children();
}

// -----------------------------------------------------------------------------
// Preview de calibração quando config.scad é aberto diretamente no OpenSCAD
// (ignorado automaticamente quando incluído via include <config.scad>)
// -----------------------------------------------------------------------------
if (is_undef(_INCLUIDO)) {
    catraca_completa(modo = "corte_mecanismo", solenoide_acionado = false, angulo_rotor = 0.0);
}
