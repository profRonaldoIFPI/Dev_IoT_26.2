// =============================================================================
// 02_coluna.scad - Coluna vertical oca com duto interno de fiação e espiga
// =============================================================================

_INCLUIDO = true;
include <config.scad>

module coluna_catraca(para_impressao = false) {
    duto_x = col_larg_x - 2 * parede_esp;         // 37.6 mm
    duto_y = col_larg_y - 2 * parede_esp;         // 29.6 mm
    espiga_duto_x = col_espiga_x - 6.0;           // 31.2 mm
    espiga_duto_y = col_espiga_y - 6.0;           // 23.2 mm
    z_off = para_impressao ? -col_z_base : 0.0;

    translate([0, 0, z_off])
    difference() {
        union() {
            // Corpo principal da coluna (44 x 36 x 180 mm)
            translate([-col_larg_x / 2, -col_larg_y / 2, col_z_base])
                cube([col_larg_x, col_larg_y, col_alt_util]);

            // Espiga superior de encaixe no cabeçote (Z = 186 .. 196)
            translate([-col_espiga_x / 2, -col_espiga_y / 2, col_z_topo - 0.1])
                cube([col_espiga_x, col_espiga_y, col_espiga_sup_alt + 0.1]);
        }

        // Duto interno principal (até Z = 182)
        translate([-duto_x / 2, -duto_y / 2, col_z_base - 0.5])
            cube([duto_x, duto_y, col_alt_util - 3.5]);

        // Transição cônica a 45° interna (Z = 182 .. 186) para imprimir sem suportes
        translate([0, 0, col_z_topo - 4.01])
            hull() {
                translate([-duto_x / 2, -duto_y / 2, 0])
                    cube([duto_x, duto_y, 0.02]);
                translate([-espiga_duto_x / 2, -espiga_duto_y / 2, 4.02])
                    cube([espiga_duto_x, espiga_duto_y, 0.02]);
            }

        // Duto contínuo através da espiga superior (Z = 186 .. 197)
        translate([-espiga_duto_x / 2, -espiga_duto_y / 2, col_z_topo - 0.1])
            cube([espiga_duto_x, espiga_duto_y, col_espiga_sup_alt + 1.5]);

        // Recorte traseiro na base da coluna para passagem dos cabos ao túnel da base
        translate([-col_larg_x / 2 - 0.5, -9.0, col_z_base - 0.5])
            cube([parede_esp + 1.5, 18.0, 4.0]);
        // Arco 45° no topo do recorte traseiro para impressão limpa
        translate([-col_larg_x / 2 - 0.5, 0, col_z_base + 3.45])
            rotate([0, 90, 0])
                cylinder(r = 9.0, h = parede_esp + 1.5, $fn = 4);

        // Furos piloto Ø2.8 alinhados ao colar da base (M3 auto-atarraxante)
        for (fx = [-14.0, 14.0]) {
            translate([fx, 0, col_z_base + base_colar_alt / 2])
                rotate([90, 0, 0])
                    cylinder(d = 2.8, h = col_larg_y + 2.0, center = true);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
coluna_catraca(para_impressao = true);
