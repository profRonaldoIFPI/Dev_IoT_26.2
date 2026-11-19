// =============================================================================
// componentes_referencia.scad - Modelos 3D 1:1 dos componentes eletrônicos reais
// Baseado estritamente em:
//   - encoder_desenho_tecnico.svg & encoder.webp (MH-Sensor-Series LM393)
//   - Mini Solenoide_medidas.png & Mini Solenoide.jpg (JF-0530B 12VDC 10mm)
// =============================================================================

_INCLUIDO = true;
include <config.scad>

// -----------------------------------------------------------------------------
// Sensor Encoder Óptico de Fenda (MH-Sensor-Series)
// Sistema local do módulo:
//   X: comprimento da PCB (-28.4 traseira .. +2.8 frente; torres centradas em X=0)
//   Y: largura da PCB (-7.05 .. +7.05; fenda centrada em Y=0)
//   Z: altura sobre a base inferior da PCB (0 .. 1.5 PCB; 1.5 .. 13.0 torres)
// -----------------------------------------------------------------------------
module modelo_encoder_optico() {
    u_frente = enc_sensor_comp / 2 + enc_sensor_recuo_front; // +2.8
    u_tras   = u_frente - enc_pcb_comp;                      // -28.4
    furo_x   = u_tras + enc_furo_dist_tras;                  // -21.6

    // Placa PCB FR-4 (azul) com furo de fixação Ø2.6
    color([0.08, 0.35, 0.68])
    difference() {
        translate([u_tras, -enc_pcb_larg / 2, 0])
            cube([enc_pcb_comp, enc_pcb_larg, enc_pcb_esp]);
        translate([furo_x, 0, -0.5])
            cylinder(d = enc_furo_diam, h = enc_pcb_esp + 1.0);
    }

    // Sensor óptico em U (torres pretas)
    torre_larg = (enc_sensor_larg - enc_fenda_larg) / 2; // 4.6 mm
    fundo_fenda_z = enc_pcb_esp + (enc_sensor_alt - enc_fenda_prof); // 5.5 mm
    color([0.12, 0.12, 0.14]) {
        // Base do sensor entre as torres
        translate([-enc_sensor_comp / 2, -enc_sensor_larg / 2, enc_pcb_esp])
            cube([enc_sensor_comp, enc_sensor_larg, enc_sensor_alt - enc_fenda_prof]);
        // Torre lado -Y
        translate([-enc_sensor_comp / 2, -enc_sensor_larg / 2, fundo_fenda_z])
            cube([enc_sensor_comp, torre_larg, enc_fenda_prof]);
        // Torre lado +Y
        translate([-enc_sensor_comp / 2, enc_fenda_larg / 2, fundo_fenda_z])
            cube([enc_sensor_comp, torre_larg, enc_fenda_prof]);
    }

    // CI comparador LM393 + trimpot/componentes SMD (referência visual)
    color([0.15, 0.15, 0.16]) {
        translate([u_tras + 10.5, -2.5, enc_pcb_esp])
            cube([5.0, 5.0, 1.6]); // LM393
        // Bloco plástico do conector 4 pinos
        translate([u_tras, -5.08, enc_pcb_esp])
            cube([2.5, 10.16, 4.4]);
    }

    // 4 pinos metálicos (VCC, GND, D0, A0) - passo 2.54 mm
    color([0.82, 0.82, 0.85])
    for (i = [0 : 3]) {
        py = -1.5 * enc_pinos_passo + i * enc_pinos_passo;
        translate([u_tras - enc_pinos_comp, py - 0.32, enc_pcb_esp + enc_pinos_alt_pcb - 0.32])
            cube([enc_pinos_comp, 0.64, 0.64]);
    }
}

// Posiciona o encoder óptico no referencial local (u, v, w) do mecanismo
module encoder_no_mecanismo() {
    translate([enc_u_centro_sensor, enc_v_pcb_base, enc_w_centro])
        rotate([-90, 0, 0])
            modelo_encoder_optico();
}

// -----------------------------------------------------------------------------
// Mini Solenoide JF-0530B (12VDC 1A 5N curso 10mm)
// Sistema local do módulo:
//   X: eixo do êmbolo (corpo: -30 .. 0; êmbolo sai para +X; porca para -X)
//   Y: largura 13.0 mm (-6.5 .. +6.5) - face dos 2 furos M3
//   Z: altura 15.5 mm (-7.75 .. +7.75) - eixo dos 2 furos M3
// -----------------------------------------------------------------------------
module modelo_mini_solenoide(acionado = false) {
    recuo = acionado ? sol_curso : 0.0;
    ponta_x = sol_embolo_proj_repouso - recuo; // 19.0 mm (repouso) / 9.0 mm (acionado)

    // Armação metálica em U (13 x 15.5 x 30 mm) com 2 furos Ø3.0 espaçados de 15 mm
    color([0.76, 0.78, 0.82])
    difference() {
        union() {
            // Braço inferior (-Z)
            translate([-sol_corpo_comp, -sol_corpo_larg / 2, -sol_corpo_alt / 2])
                cube([sol_corpo_comp, sol_corpo_larg, 1.5]);
            // Braço superior (+Z)
            translate([-sol_corpo_comp, -sol_corpo_larg / 2, sol_corpo_alt / 2 - 1.5])
                cube([sol_corpo_comp, sol_corpo_larg, 1.5]);
            // Parede traseira (-X)
            translate([-sol_corpo_comp, -sol_corpo_larg / 2, -sol_corpo_alt / 2])
                cube([1.8, sol_corpo_larg, sol_corpo_alt]);
        }
        // Furos M3 (espaçados 15 mm, centrados no corpo de 30 mm -> -7.5 e -22.5)
        for (fx = [-7.5, -22.5]) {
            translate([fx, 0, -sol_corpo_alt / 2 - 1])
                cylinder(d = sol_furos_diam, h = sol_corpo_alt + 2);
        }
    }

    // Bobina azul interna
    color([0.10, 0.30, 0.75])
    translate([-sol_corpo_comp + 2.0, 0, 0])
        rotate([0, 90, 0])
            cylinder(d = 12.2, h = sol_corpo_comp - 2.5);

    // Êmbolo frontal (mola + ponta Ø6.0 com fenda 1.6 e furo Ø2.0)
    color([0.85, 0.85, 0.88]) {
        // Haste principal
        translate([0, 0, 0])
            rotate([0, 90, 0])
                cylinder(d = sol_embolo_diam, h = max(1.0, ponta_x - sol_embolo_ponta_comp));
        // Anel/arruela retentora da mola
        translate([max(0.5, ponta_x - sol_embolo_ponta_comp - 1.2), 0, 0])
            rotate([0, 90, 0])
                cylinder(d = 11.2, h = 1.4);
        // Ponta com fenda (1.6 mm) e furo transversal (Ø2.0 mm)
        translate([ponta_x - sol_embolo_ponta_comp, 0, 0])
            difference() {
                rotate([0, 90, 0])
                    cylinder(d = sol_embolo_diam, h = sol_embolo_ponta_comp);
                translate([0, -sol_embolo_diam, -sol_embolo_fenda / 2])
                    cube([sol_embolo_ponta_comp + 1, 2 * sol_embolo_diam, sol_embolo_fenda]);
                translate([sol_embolo_ponta_comp - 3.0, 0, -sol_embolo_diam])
                    cylinder(d = sol_embolo_furo, h = 2 * sol_embolo_diam);
            }
    }

    // Mola helicoidal simplificada (envelope visual Ø11 mm)
    color([0.65, 0.65, 0.68])
    for (i = [0 : 4]) {
        sx = (i + 0.5) * (max(2.0, ponta_x - sol_embolo_ponta_comp - 1.5) / 5);
        translate([sx, 0, 0])
            rotate([0, 90, 0])
                difference() {
                    cylinder(d = 10.6, h = 0.8);
                    translate([0, 0, -0.5]) cylinder(d = 8.6, h = 1.8);
                }
    }

    // Porca traseira / batente cego (recua até +10 mm atrás quando acionado)
    color([0.78, 0.78, 0.82]) {
        translate([-sol_corpo_comp - recuo - 4.5, 0, 0])
            rotate([0, 90, 0])
                cylinder(d = 8.5, h = 4.5 + recuo, $fn = 6);
        translate([-sol_corpo_comp - recuo - 4.5, 0, 0])
            sphere(d = 7.0);
    }
}

// Posiciona o mini solenoide no referencial local (u, v, w) do mecanismo
module solenoide_no_mecanismo(acionado = false) {
    translate([sol_u_frente, 0, sol_w_centro])
        modelo_mini_solenoide(acionado = acionado);
}

// -----------------------------------------------------------------------------
// Preview standalone (exibe os componentes 1:1 ao abrir este arquivo diretamente)
// -----------------------------------------------------------------------------
module preview_componentes_referencia() {
    translate([-15, 22, 0])
        modelo_encoder_optico();
    translate([5, -5, sol_corpo_alt / 2])
        modelo_mini_solenoide(acionado = false); // Estado travado (repouso)
    translate([5, -30, sol_corpo_alt / 2])
        modelo_mini_solenoide(acionado = true);  // Estado liberado (acionado)
}

preview_componentes_referencia();
