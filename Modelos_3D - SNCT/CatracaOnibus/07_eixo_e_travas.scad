// =============================================================================
// 07_eixo_e_travas.scad - Eixo principal chaveado, bucha traseira, trava U e pinos
// Impressão 3D: eixo deitado sobre face plana contínua (zero suportes, máxima resistência)
// =============================================================================

_INCLUIDO = true;
include <config.scad>
use <05_rotor_interno.scad>

// Eixo principal escalonado e chaveado no referencial (u, v, w)
module eixo_principal(para_impressao = false) {
    // Quando para_impressao=true, gira +90° em X e desloca para apoiar v = eixo_plano_impressao (-3.20) em Z = 0
    translate([0, 0, para_impressao ? -eixo_plano_impressao : 0])
    rotate([para_impressao ? 90 : 0, 0, 0])
    difference() {
        intersection() {
            union() {
                // 1a. Cauda traseira cilíndrica (Ø7.0, w = -40.5 .. -28.6) - atravessa o rotor 7.5x7.5 mm
                translate([0, 0, eixo_w_tras])
                    cylinder(d = eixo_cauda_diam, h = -28.6 - eixo_w_tras);

                // 1b. Transição suave (w = -28.6 .. -28.2) no vão entre o mancal traseiro e o rotor
                hull() {
                    translate([0, 0, -28.6])
                        cylinder(d = eixo_cauda_diam, h = 0.05);
                    translate([0, 0, -28.25])
                        linear_extrude(height = 0.05)
                            furo_quadrado_poligono(eixo_quad_lado, eixo_chanfro_quad);
                }

                // 1c. Corpo central quadrado chaveado para o rotor (w = -28.2 .. -4.5)
                translate([0, 0, -28.2])
                    linear_extrude(height = -4.5 - (-28.2) + 0.1)
                        furo_quadrado_poligono(eixo_quad_lado, eixo_chanfro_quad);

                // 2. Munhão cilíndrico do mancal frontal (Ø10.0, w = -4.5 .. +0.85)
                translate([0, 0, -4.5])
                    cylinder(d = eixo_diam_mancal, h = 5.35);

                // 3. Flange frontal de encosto axial (Ø14.0, w = +0.85 .. +2.35)
                translate([0, 0, 0.85])
                    cylinder(d = 14.0, h = 1.5);

                // 4. Ponta dianteira quadrada chaveada para o cubo (w = +2.35 .. +21.0)
                translate([0, 0, 2.35])
                    linear_extrude(height = eixo_w_frente - 2.35)
                        furo_quadrado_poligono(eixo_quad_lado, eixo_chanfro_quad);
            }

            // Plano contínuo de apoio para impressão horizontal (v >= -3.20 mm)
            translate([-20.0, eixo_plano_impressao, eixo_w_tras - 1.0])
                cube([40.0, 30.0, (eixo_w_frente - eixo_w_tras) + 2.0]);
        }

        // Canaleta traseira para o clipe trava_eixo (w in [-38.3, -35.3])
        // Mantém a base plana v = -3.20 intacta; estreita em u para ±2.5 mm e topo v <= +2.5 mm
        difference() {
            translate([-6.0, -6.0, -38.3])
                cube([12.0, 12.0, 3.0]);
            translate([-2.5, eixo_plano_impressao - 0.1, -38.4])
                cube([5.0, 2.5 - eixo_plano_impressao + 0.1, 3.2]);
        }

        // Furo piloto axial frontal (Ø2.6 x 12 mm) para parafuso M3 de fixação do cubo
        translate([0, 0, eixo_w_frente - 12.0])
            cylinder(d = 2.6, h = 13.0);
    }
}

// Bucha cilíndrica traseira (Ø10.0 ext / furo redondo Ø7.3 mm -> parede uniforme 1.35 mm p/ bico 0.4 mm)
module bucha_traseira(para_impressao = false) {
    comp = 5.8;
    w_inicio = -35.0;

    translate([0, 0, para_impressao ? 0 : w_inicio])
    difference() {
        cylinder(d = eixo_diam_mancal, h = comp);
        translate([0, 0, -0.5])
            cylinder(d = bucha_furo_diam, h = comp + 1.0);
    }
}

// Clipe U de retenção traseiro (trava_eixo) que encaixa na canaleta do eixo
module trava_eixo(para_impressao = false) {
    esp = 2.7;
    w_inicio = -38.15;

    translate([0, 0, para_impressao ? 0 : w_inicio])
    linear_extrude(height = esp)
    difference() {
        // Corpo arredondado externo
        hull() {
            translate([0, 2.5]) circle(r = 7.5);
            translate([-6.5, -5.5]) square([13.0, 2.0]);
        }
        // Rasgo em U com pequeno ressalto de pressão (4.85 mm na entrada -> 5.15 mm no assento)
        polygon([
            [-2.55,  2.65],
            [ 2.55,  2.65],
            [ 2.55, -0.50],
            [ 2.40, -1.50],
            [ 2.65, -3.50],
            [ 2.85, -6.50],
            [-2.85, -6.50],
            [-2.65, -3.50],
            [-2.40, -1.50],
            [-2.55, -0.50]
        ]);
    }
}

// Pinos opcionais de alinhamento/travamento estrutural (Ø2.9 x 14 mm com face plana)
module pinos_fixacao(para_impressao = true) {
    for (i = [0, 1]) {
        translate([0, i * 8.0, para_impressao ? 1.25 : 0])
        rotate([0, -90, 0])
        intersection() {
            cylinder(d = 2.9, h = 14.0, center = true);
            translate([-1.25, -2.0, -8.0]) cube([3.0, 4.0, 16.0]);
        }
    }
}

// Conjunto completo posicionado para exportação STL na mesa de impressão
module conjunto_eixo_e_travas(para_impressao = true) {
    if (para_impressao) {
        translate([0, 0, 0])        eixo_principal(para_impressao = true);
        translate([22.0, -10.0, 0]) bucha_traseira(para_impressao = true);
        translate([22.0,  10.0, 0]) trava_eixo(para_impressao = true);
        translate([-24.0, -6.0, 0]) pinos_fixacao(para_impressao = true);
    } else {
        eixo_principal(para_impressao = false);
        bucha_traseira(para_impressao = false);
        trava_eixo(para_impressao = false);
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
conjunto_eixo_e_travas(para_impressao = true);

