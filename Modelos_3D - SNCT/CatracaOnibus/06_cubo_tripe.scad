// =============================================================================
// 06_cubo_tripe.scad - Cubo externo cônico do tripé + tampa frontal decorativa
// Impressão 3D: cubo apoiado na base traseira plana (zero suportes)
// =============================================================================

_INCLUIDO = true;
include <config.scad>
use <05_rotor_interno.scad>

module cubo_tripe(para_impressao = false, incluir_tampa = true) {
    w_base = cubo_w_base;               // 1.0
    w_topo = cubo_w_base + cubo_alt;    // 29.0
    furo_braco_d = braco_espiga_diam + 2 * folga_encaixe; // 14.0 mm
    s_colar_fim  = cubo_s_inicio_encaixe + braco_espiga_comp; // 32.5 mm

    z_off = para_impressao ? -w_base : 0.0;

    translate([0, 0, z_off])
    difference() {
        union() {
            // 1. Corpo cônico principal do cubo (estilo catraca.jpg)
            translate([0, 0, w_base])
                cylinder(r1 = cubo_r_base, r2 = cubo_r_topo, h = cubo_alt - 2.0);
            // Chanfro superior suave
            translate([0, 0, w_topo - 2.0])
                cylinder(r1 = cubo_r_topo, r2 = cubo_r_topo - 2.0, h = 2.0);

            // 2. Ressaltos cilíndricos de assentamento para os 3 braços a 120° e 45°
            for (i = [0 : 2]) {
                rotate([0, 0, i * 120])
                translate([0, 0, cubo_w_orig_braco])
                rotate([0, cubo_ang_braco, 0])
                    translate([0, 0, 20.0])
                        cylinder(d = braco_diam + 5.5, h = s_colar_fim - 20.0);
            }
        }

        // Rebaixo traseiro para acomodar o flange frontal do eixo (w = 1.0 .. 2.5)
        translate([0, 0, w_base - 0.5])
            cylinder(d = 15.6, h = 2.0);

        // Furo central quadrado chaveado (7.5 x 7.5 mm com chanfros) até w = 21.5
        translate([0, 0, w_base + 1.0])
            linear_extrude(height = 20.6)
                furo_quadrado_poligono(rotor_furo_quad, eixo_chanfro_quad);

        // Recesso frontal para cabeça do parafuso M3 de fixação e encaixe da tampa (w = 21.5 .. 29.5)
        translate([0, 0, 21.5])
            cylinder(d = 22.0, h = w_topo - 21.0);

        // Alojamentos tubulares dos 3 braços (profundidade 15.5 mm exata)
        for (i = [0 : 2]) {
            rotate([0, 0, i * 120])
            translate([0, 0, cubo_w_orig_braco])
            rotate([0, cubo_ang_braco, 0])
                translate([0, 0, cubo_s_inicio_encaixe])
                    cylinder(d = furo_braco_d, h = braco_espiga_comp + 1.0);
        }
    }

    // Tampa frontal decorativa (posicionada no cubo se montado, ou ao lado se para_impressao)
    if (incluir_tampa) {
        if (para_impressao) {
            translate([cubo_r_base + 18.0, 0, 0])
                tampa_cubo(para_impressao = true);
        } else {
            tampa_cubo(para_impressao = false);
        }
    }
}

module tampa_cubo(para_impressao = false) {
    w_topo = cubo_w_base + cubo_alt; // 29.0
    d_plug = 22.0 - 2 * folga_encaixe; // 21.5 mm

    if (para_impressao) {
        // Face externa plana na mesa (Z = 0)
        union() {
            cylinder(d = 25.0, h = 2.2);
            translate([0, 0, 2.2])
                cylinder(d = d_plug, h = 3.5);
            translate([0, 0, 5.7])
                cylinder(d1 = d_plug, d2 = d_plug - 1.2, h = 1.0);
        }
    } else {
        translate([0, 0, w_topo + 1.8])
        rotate([180, 0, 0]) {
            cylinder(d = 25.0, h = 2.2);
            translate([0, 0, 2.2])
                cylinder(d = d_plug, h = 3.5);
            translate([0, 0, 5.7])
                cylinder(d1 = d_plug, d2 = d_plug - 1.2, h = 1.0);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
cubo_tripe(para_impressao = true, incluir_tampa = true);
