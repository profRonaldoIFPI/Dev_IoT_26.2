// =============================================================================
// 01_base.scad - Base de fixação com colar para coluna, nervuras e saída de cabos
// =============================================================================

_INCLUIDO = true;
include <config.scad>

module base_catraca(para_impressao = false) {
    colar_ext_x = col_larg_x + 8.0; // 52.0 mm
    colar_ext_y = col_larg_y + 8.0; // 44.0 mm
    cav_x       = col_larg_x + 2 * folga_encaixe; // 44.5 mm
    cav_y       = col_larg_y + 2 * folga_encaixe; // 36.5 mm
    duto_x      = col_larg_x - 10.0; // 34.0 mm
    duto_y      = col_larg_y - 10.0; // 26.0 mm

    difference() {
        union() {
            // Placa base principal (130 x 110 x 6 mm) com cantos arredondados
            linear_extrude(height = base_esp)
                offset(r = 4.0)
                    offset(delta = -4.0)
                        translate([base_x_min, -base_larg / 2])
                            square([base_comp, base_larg]);

            // Colar central de encaixe da coluna (Z = 6 .. 26 mm)
            translate([-colar_ext_x / 2, -colar_ext_y / 2, base_esp - 0.1])
                cube([colar_ext_x, colar_ext_y, base_colar_alt + 0.1]);

            // Nervuras triangulares laterais (estilo catraca.jpg)
            for (sy = [-1, 1]) {
                translate([0, sy * (colar_ext_y / 2 - 0.5), base_esp - 0.1])
                rotate([90, 0, sy > 0 ? -90 : 90])
                translate([0, 0, -2.5])
                linear_extrude(height = 5.0)
                    polygon([
                        [0, 0],
                        [18.0, 0],
                        [0, 32.0]
                    ]);
            }

            // Nervura frontal discreta de reforço
            translate([-2.5, 0, base_esp - 0.1])
            rotate([90, 0, 0])
            translate([0, 0, -2.5])
            linear_extrude(height = 5.0)
                polygon([
                    [colar_ext_x / 2 - 0.5, 0],
                    [colar_ext_x / 2 + 12.0, 0],
                    [colar_ext_x / 2 - 0.5, 16.0]
                ]);

            // Duto traseiro elevado para passagem livre dos cabos até o ESP32
            translate([base_x_min, -12.0, base_esp - 0.1])
                cube([abs(base_x_min) - colar_ext_x / 2 + 2.0, 24.0, 5.5]);
        }

        // Cavidade de encaixe da coluna (Z = 6 .. 27 mm)
        translate([-cav_x / 2, -cav_y / 2, base_esp])
            cube([cav_x, cav_y, base_colar_alt + 2.0]);

        // Abertura inferior sob a coluna para entrada dos fios no túnel traseiro
        translate([-duto_x / 2, -duto_y / 2, 1.8])
            cube([duto_x, duto_y, base_esp + 1.0]);

        // Túnel traseiro para saída dos cabos (18 x 7.0 mm, sai em X = -45)
        translate([base_x_min - 1.0, -9.0, 1.8])
            cube([abs(base_x_min) + 5.0, 18.0, 7.0]);

        // 4 furos de fixação nos cantos (com escareado cônico superior)
        for (fx = [base_x_min + 12.0, base_x_max - 12.0],
             fy = [-base_larg / 2 + 12.0, base_larg / 2 - 12.0]) {
            translate([fx, fy, -0.5])
                cylinder(d = base_furo_diam, h = base_esp + 1.5);
            translate([fx, fy, base_esp - 2.0])
                cylinder(d1 = base_furo_diam, d2 = base_furo_diam + 4.0, h = 2.2);
        }

        // 2 furos M3 transversais no colar para travar a coluna (em X = ±14, Z = 16)
        for (fx = [-14.0, 14.0]) {
            translate([fx, 0, base_esp + base_colar_alt / 2])
                rotate([90, 0, 0])
                    cylinder(d = 3.2, h = colar_ext_y + 2.0, center = true);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
base_catraca(para_impressao = true);
