// =============================================================================
// 04_tampa_cabecote.scad - Tampa superior chanfrada removível do cabeçote
// Impressão 3D: invertida (face superior plana na mesa, zero suportes)
// =============================================================================

_INCLUIDO = true;
include <config.scad>

module tampa_cabecote(para_impressao = false) {
    z_base = cab_z_topo;                // 285.0
    z_topo = cab_z_topo + tampa_alt;    // 298.0
    y_int  = cab_larg_y / 2 - cab_parede; // 34.4
    esp_teto = 4.0;

    // Margem da aba de alinhamento interna
    x_in_min = cab_x_tras + cab_parede + folga_encaixe;       // -26.15
    x_in_max = cab_x_frente_sup - cab_parede - folga_encaixe; // 86.15
    y_in_max = y_int - folga_encaixe;                         // 34.15
    aba_esp  = 2.6;
    aba_alt  = 4.5;

    // Posicionamento para impressão (invertida sobre o teto plano)
    translate([0, 0, para_impressao ? z_topo : 0])
    rotate([para_impressao ? 180 : 0, 0, 0])
    difference() {
        union() {
            // 1. Casco superior da tampa com chanfro frontal de 45° (catraca.jpg)
            translate([0, cab_larg_y / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = cab_larg_y)
                        polygon([
                            [cab_x_tras, z_base],
                            [cab_x_frente_sup, z_base],
                            [cab_x_frente_sup, z_base + 3.0],
                            [cab_x_frente_sup - 10.0, z_topo],
                            [cab_x_tras, z_topo]
                        ]);

            // 2. Abas de alinhamento internas (4 segmentos ao longo das paredes, livres dos cantos)
            // Lateral esquerda e direita (Y = ±(y_in_max - aba_esp))
            for (sy = [-1, 1]) {
                y_pos = sy > 0 ? (y_in_max - aba_esp) : -y_in_max;
                translate([x_in_min + 10.0, y_pos, z_base - aba_alt])
                    cube([(x_in_max - x_in_min) - 20.0, aba_esp, aba_alt + 0.5]);
            }
            // Traseira e frontal
            translate([x_in_min, -(y_in_max - 10.0), z_base - aba_alt])
                cube([aba_esp, 2 * (y_in_max - 10.0), aba_alt + 0.5]);
            translate([x_in_max - aba_esp, -(y_in_max - 10.0), z_base - aba_alt])
                cube([aba_esp, 2 * (y_in_max - 10.0), aba_alt + 0.5]);
        }

        // Cavidade interna sob o teto da tampa (folga extra sobre o disco encoder)
        translate([0, y_in_max - 3.0, 0])
            rotate([90, 0, 0])
                linear_extrude(height = 2 * (y_in_max - 3.0))
                    polygon([
                        [x_in_min + 3.0, z_base - 1.0],
                        [x_in_max - 3.0, z_base - 1.0],
                        [x_in_max - 3.0, z_base + 3.0],
                        [x_in_max - 10.0, z_topo - esp_teto],
                        [x_in_min + 3.0, z_topo - esp_teto]
                    ]);

        // 4 furos de fixação M3 (Ø3.4 passante + rebaixo Ø6.4 para cabeça)
        for (cx = [cab_x_tras + cab_parede + 4.0, cab_x_frente_sup - cab_parede - 4.0],
             cy = [-(y_int - 4.0), (y_int - 4.0)]) {
            translate([cx, cy, z_base - 1.0])
                cylinder(d = 3.4, h = tampa_alt + 2.0);
            translate([cx, cy, z_topo - 2.6])
                cylinder(d = 6.4, h = 3.0);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
tampa_cabecote(para_impressao = true);
