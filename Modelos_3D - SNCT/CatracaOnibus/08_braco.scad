// =============================================================================
// 08_braco.scad - Braço tubular da catraca (imprimir 3 unidades)
// Impressão 3D: vertical apoiado na espiga plana (zero suportes)
// =============================================================================

_INCLUIDO = true;
include <config.scad>

module braco_catraca(para_impressao = false) {
    // Quando montado no cubo, o início da espiga fica em s = cubo_s_inicio_encaixe (17.0 mm)
    s_off = para_impressao ? 0.0 : cubo_s_inicio_encaixe;
    comp_haste = braco_comp_total - braco_espiga_comp; // 104.5 mm

    translate([0, 0, s_off])
    union() {
        // Espiga de encaixe (Ø13.5 x 15.5 mm) com pequeno chanfro na ponta
        cylinder(d1 = braco_espiga_diam - 0.6, d2 = braco_espiga_diam, h = 0.8);
        translate([0, 0, 0.75])
            cylinder(d = braco_espiga_diam, h = braco_espiga_comp - 0.75);

        // Transição cônica a 45° para o diâmetro externo do braço (Ø14.0)
        translate([0, 0, braco_espiga_comp - 0.05])
            cylinder(d1 = braco_espiga_diam, d2 = braco_diam, h = 0.5);

        // Haste principal (Ø14.0 mm)
        translate([0, 0, braco_espiga_comp + 0.4])
            cylinder(d = braco_diam, h = comp_haste - 4.4);

        // Ponta arredondada/abaulada estilo catraca.jpg
        translate([0, 0, braco_comp_total - 4.0])
            scale([1, 1, 4.0 / (braco_diam / 2)])
                intersection() {
                    sphere(d = braco_diam);
                    translate([-braco_diam, -braco_diam, 0])
                        cube([2 * braco_diam, 2 * braco_diam, braco_diam]);
                }
    }
}

// Renderização standalone (1 unidade pronta para exportação STL; imprimir 3x)
braco_catraca(para_impressao = true);

