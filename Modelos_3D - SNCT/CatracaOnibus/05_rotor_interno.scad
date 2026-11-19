// =============================================================================
// 05_rotor_interno.scad - Rotor interno (Disco de Travamento + Disco Encoder)
// Impressão 3D: face do disco encoder plana na mesa (zero suportes)
// =============================================================================

_INCLUIDO = true;
include <config.scad>

// Perfil 2D do furo quadrado chaveado com chanfros nos cantos
module furo_quadrado_chaveado(lado, chanfro) {
    offset(delta = -chanfro, chamfer = true)
        offset(delta = chanfro)
            square([lado, lado], center = true);
}

// Alternativa explícita por polígono para chanfro exato nos 4 cantos do quadrado
module furo_quadrado_poligono(lado, chanfro) {
    h = lado / 2;
    c = chanfro;
    polygon([
        [-h + c, -h], [ h - c, -h],
        [ h, -h + c], [ h,  h - c],
        [ h - c,  h], [-h + c,  h],
        [-h,  h - c], [-h, -h + c]
    ]);
}

module rotor_interno(para_impressao = false) {
    w_enc_base  = rotor_w_enc - rotor_esp_enc / 2;     // -27.5
    w_enc_topo  = rotor_w_enc + rotor_esp_enc / 2;     // -25.5
    w_trava_base = rotor_w_trava - rotor_esp_trava / 2; // -22.5
    w_trava_topo = rotor_w_trava + rotor_esp_trava / 2; // -13.5
    w_colar_topo = -4.5; // 0.5 mm antes da parede interna frontal (w = -4.0)

    z_off = para_impressao ? -w_enc_base : 0.0;

    translate([0, 0, z_off])
    difference() {
        union() {
            // 1. Disco do Encoder Óptico (Ø44 mm, espessura 2.0 mm, w in [-27.5, -25.5])
            translate([0, 0, w_enc_base])
                cylinder(r = rotor_r_enc, h = rotor_esp_enc);

            // 2. Cubo espaçador cônico a 45° (w in [-25.5, -22.5], r = 12.5 -> 15.5)
            // Imprime sem suportes e mantém 1.5 mm de folga da torre interna do encoder (r = 16.5)
            translate([0, 0, w_enc_topo - 0.05])
                cylinder(r1 = 12.5, r2 = 15.5, h = (w_trava_base - w_enc_topo) + 0.1);

            // 3. Disco de Travamento (Ø32 mm, espessura 9.0 mm, w in [-22.5, -13.5])
            translate([0, 0, w_trava_base])
                cylinder(r = rotor_r_trava, h = rotor_esp_trava);

            // 4. Colar espaçador frontal até o mancal frontal (Ø14 mm, w in [-13.5, -4.5])
            translate([0, 0, w_trava_topo - 0.05])
                cylinder(d = 14.0, h = (w_colar_topo - w_trava_topo) + 0.05);
        }

        // Furo central quadrado chaveado passante (7.5 x 7.5 mm com chanfros nos cantos)
        translate([0, 0, w_enc_base - 1.0])
            linear_extrude(height = (w_colar_topo - w_enc_base) + 2.0)
                furo_quadrado_poligono(rotor_furo_quad, eixo_chanfro_quad);

        // 3 entalhes de trava a cada 120° (60°, 180°, 300°) no disco de travamento
        // Em posição de repouso (0°, 120°, 240°), o entalhe de 180° alinha com o solenoide (-u)
        for (i = [0 : 2]) {
            ang = 180 + i * 120;
            rotate([0, 0, ang])
            translate([0, 0, w_trava_base - 0.1]) {
                // Rasgo retangular com fundo semicircular de raio rotor_entalhe_larg/2
                hull() {
                    translate([rotor_r_entalhe + rotor_entalhe_larg / 2, 0, 0])
                        cylinder(d = rotor_entalhe_larg, h = rotor_esp_trava + 0.2);
                    translate([rotor_r_trava + 2.0, -rotor_entalhe_larg / 2, 0])
                        cube([1.0, rotor_entalhe_larg, rotor_esp_trava + 0.2]);
                }
                // Chanfro de entrada na borda externa para guiamento suave do êmbolo
                hull() {
                    translate([rotor_r_trava - 1.2, -rotor_entalhe_larg / 2, 0])
                        cube([0.1, rotor_entalhe_larg, rotor_esp_trava + 0.2]);
                    translate([rotor_r_trava + 0.5, -(rotor_entalhe_larg / 2 + 1.4), 0])
                        cube([0.1, rotor_entalhe_larg + 2.8, rotor_esp_trava + 0.2]);
                }
            }
        }

        // Fendas ópticas radiais no disco do encoder
        // Alinhadas em 270° (-v, posição do sensor) para cada parada de 120°
        passo_ang = 360 / num_fendas_encoder;
        meio_ang  = larg_fenda_encoder_deg / 2;
        for (i = [0 : num_fendas_encoder - 1]) {
            ang = 270 + i * passo_ang;
            rotate([0, 0, ang])
            translate([0, 0, w_enc_base - 0.5])
                linear_extrude(height = rotor_esp_enc + 1.0)
                    polygon([
                        [rotor_r_fenda_enc_in * cos(-meio_ang), rotor_r_fenda_enc_in * sin(-meio_ang)],
                        [(rotor_r_enc + 2.0) * cos(-meio_ang), (rotor_r_enc + 2.0) * sin(-meio_ang)],
                        [(rotor_r_enc + 2.0) * cos( meio_ang), (rotor_r_enc + 2.0) * sin( meio_ang)],
                        [rotor_r_fenda_enc_in * cos( meio_ang), rotor_r_fenda_enc_in * sin( meio_ang)]
                    ]);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
rotor_interno(para_impressao = true);
