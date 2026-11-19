// =============================================================================
// 03_cabecote.scad - Cabeçote principal com mancais, berço do solenoide e trilho do encoder
// Impressão 3D: apoiado na base plana Z=cab_z_base (sem necessidade de suportes)
// =============================================================================

_INCLUIDO = true;
include <config.scad>

// Perfil externo 2D no plano XZ do cabeçote (paramétrico pela posição do mecanismo)
function perfil_cabecote_ext() =
    let(diff_zx = orig_mecanismo[2] - orig_mecanismo[0])
    [
        [cab_x_tras, cab_z_base],
        [cab_x_frente_inf, cab_z_base],
        [cab_x_frente_inf, cab_x_frente_inf + diff_zx],
        [cab_x_frente_sup, cab_x_frente_sup + diff_zx],
        [cab_x_frente_sup, cab_z_topo],
        [cab_x_tras, cab_z_topo]
    ];

// Perfil interno 2D (cavidade aberta no topo Z = cab_z_topo)
function perfil_cabecote_int() =
    let(p = cab_parede,
        // Face frontal a 45° com 4.0 mm de espessura perpendicular (offset XZ = 4.0 * sqrt(2) = 5.657)
        off45 = 4.0 * sqrt(2),
        x_tras = cab_x_tras + p,
        z_base = cab_z_base + p,
        x_f_inf = cab_x_frente_inf - p,
        x_f_sup = cab_x_frente_sup - p,
        z_45_inf = x_f_inf + (orig_mecanismo[2] - orig_mecanismo[0] + off45),
        z_45_sup = x_f_sup + (orig_mecanismo[2] - orig_mecanismo[0] + off45)
    ) [
        [x_tras, z_base],
        [x_f_inf, z_base],
        [x_f_inf, z_45_inf],
        [x_f_sup, z_45_sup],
        [x_f_sup, cab_z_topo + 2.0],
        [x_tras, cab_z_topo + 2.0]
    ];

module cabecote_catraca(para_impressao = false, corte_visualizacao = false) {
    z_off = para_impressao ? -cab_z_base : 0.0;
    y_int = cab_larg_y / 2 - cab_parede; // 34.4 mm

    cav_col_x = col_espiga_x + 2 * folga_encaixe; // 37.7 mm
    cav_col_y = col_espiga_y + 2 * folga_encaixe; // 29.7 mm

    // Coordenadas locais do berço e encoder
    u_enc_frente = enc_u_frente_pcb; // +2.8
    u_enc_tras   = enc_u_tras_pcb;   // -28.4
    u_enc_furo   = u_enc_tras + enc_furo_dist_tras; // -21.6

    berco_u_min  = sol_u_tras - 1.0;   // -61.5
    berco_u_max  = sol_u_frente + 1.0; // -29.5
    berco_comp   = berco_u_max - berco_u_min; // 32.0
    berco_v_ext  = sol_corpo_larg / 2 + 3.2;  // 9.7 (v in [-9.7, +9.7])

    translate([0, 0, z_off])
    difference() {
        union() {
            // 1. Casco externo OCO (subtrai cavidade interna antes de somar estruturas internas)
            difference() {
                translate([0, cab_larg_y / 2, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = cab_larg_y)
                            polygon(perfil_cabecote_ext());

                translate([0, y_int, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 2 * y_int)
                            polygon(perfil_cabecote_int());
            }

            // 2. Colar interno do encaixe da coluna (Z = 186 .. 196)
            translate([-(cav_col_x / 2 + 3.0), -(cav_col_y / 2 + 3.0), cab_z_base])
                cube([cav_col_x + 6.0, cav_col_y + 6.0, col_espiga_sup_alt]);

            // 3. Ressalto frontal do mancal (w = 0 .. +0.8, anel de apoio Ø16)
            para_espaco_mecanismo()
                cylinder(d = 16.0, h = 0.8);

            // 4. Estruturas internas no referencial (u, v, w)
            para_espaco_mecanismo() {
                // --- A) Mancal traseiro (w in [-35.0, -29.0]) + anel espaçador até w = -27.8 ---
                translate([0, 0, mancal_tras_w_inicio])
                    cylinder(d = 20.0, h = mancal_tras_w_fim - mancal_tras_w_inicio);
                translate([0, 0, mancal_tras_w_fim - 0.1])
                    cylinder(d = 14.0, h = 1.3); // Encosto do disco encoder (w = -27.8)

                // Braço lateral do mancal traseiro conectado à parede direita (+v -> Y = -34.4)
                hull() {
                    translate([0, 0, mancal_tras_w_inicio])
                        cylinder(d = 18.0, h = 6.0);
                    translate([-9.0, y_int - 0.5, mancal_tras_w_inicio])
                        cube([18.0, 1.5, 6.0]);
                }

                // --- B) Berço do Mini Solenoide JF-0530B ---
                // Placa base do berço do lado -w (w in [-30.25, -25.75]), u in [-61.5, -29.5]
                translate([berco_u_min, -berco_v_ext, -30.25])
                    cube([berco_comp, 2 * berco_v_ext, 4.5]);

                // Guias laterais do solenoide (w in [-25.75, -15.5], folga lateral 0.25 mm)
                for (sv = [-1, 1]) {
                    v_guia = sv > 0 ? (sol_corpo_larg / 2 + folga_encaixe) : -(sol_corpo_larg / 2 + folga_encaixe + 2.95);
                    translate([berco_u_min, v_guia, -25.85])
                        cube([berco_comp, 2.95, 10.35]);
                }

                // Nervura estrutural única no lado +v (Y < -9.5) ligando berço, mancal traseiro e parede lateral
                // Mantém w <= -28.5 (folga atrás do disco encoder) e v >= +9.5 (folga do solenoide)
                hull() {
                    translate([berco_u_min, 9.5, -30.25])
                        cube([berco_comp, y_int - 9.0, 4.5]);
                    translate([-9.0, 9.5, mancal_tras_w_inicio])
                        cube([18.0, y_int - 9.0, 6.0]);
                }

                // Chanfro a 45° de apoio sob a ponte entre Y=-18 e Y=-9.5 (evita balanço na impressão)
                hull() {
                    translate([berco_u_min, 18.0, -39.0])
                        cube([berco_comp, y_int - 17.5, 4.0]);
                    translate([berco_u_min, 9.5, -30.25])
                        cube([berco_comp, y_int - 9.0, 4.5]);
                }

                // --- C) Suporte e trilho do Encoder Óptico na parede esquerda (-v -> Y = +34.4) ---
                // Bloco base recuado para folga das soldas (v in [-34.8, -31.5])
                translate([u_enc_tras - 0.5, -y_int - 0.5, enc_w_centro - enc_pcb_larg / 2 - 2.0])
                    cube([enc_pcb_comp + 3.5, y_int + 0.5 + enc_v_pcb_base - 1.8, enc_pcb_larg + 4.0]);

                // Trilhos de apoio da PCB (bordas inferior e superior em w, centro livre p/ soldas)
                for (sw = [-1, 1]) {
                    w_trilho = enc_w_centro + sw * (enc_pcb_larg / 2 - 0.8);
                    translate([u_enc_tras - 0.5, enc_v_pcb_base - 2.2, w_trilho - 0.9])
                        cube([enc_pcb_comp + 3.0, 2.2, 1.8]);
                }

                // Lábios de retenção nas bordas w da PCB + batente frontal em +u
                // Borda -w (w <= -33.8)
                translate([u_enc_tras - 0.5, enc_v_pcb_base - 1.5, enc_w_centro - enc_pcb_larg / 2 - 2.0])
                    cube([enc_pcb_comp + 3.5, 3.6, 1.75]);
                // Borda +w (w >= -19.2)
                translate([u_enc_tras - 0.5, enc_v_pcb_base - 1.5, enc_w_centro + enc_pcb_larg / 2 + 0.25])
                    cube([enc_pcb_comp + 3.5, 3.6, 1.75]);
                // Batente frontal em u = +3.05
                translate([u_enc_frente + 0.25, enc_v_pcb_base - 1.5, enc_w_centro - enc_pcb_larg / 2 - 2.0])
                    cube([2.75, 3.6, enc_pcb_larg + 4.0]);

                // Calço cilíndrico de fixação M2.5 no furo da PCB
                translate([u_enc_furo, -y_int - 0.5, enc_w_centro])
                    rotate([-90, 0, 0])
                        cylinder(d = 6.2, h = y_int + 0.5 + enc_v_pcb_base);
            }

            // 5. Pilares de apoio para impressão sem suportes (fora da área da coluna)
            // Pilar sob a nervura direita (Y = -34.6 .. -18.2, Z = 189.4 até o berço)
            hull() {
                translate([cab_x_tras + cab_parede - 0.2, -y_int - 0.2, cab_z_base + cab_parede - 0.5])
                    cube([30.0, y_int - 18.0, 1.0]);
                para_espaco_mecanismo()
                    translate([berco_u_min, 18.2, -39.0])
                        cube([berco_comp, y_int - 18.0, 1.0]);
            }
            // Fina nervura inclinada a 45° no lado esquerdo do berço (Y = +7.2..+9.7, atrás do colar da coluna)
            hull() {
                translate([cab_x_tras + cab_parede - 0.2, 7.2, cab_z_base + cab_parede - 0.5])
                    cube([7.5, 2.5, 1.0]);
                para_espaco_mecanismo()
                    translate([berco_u_min, -9.7, -30.25])
                        cube([16.0, 2.5, 1.0]);
            }

            // 6. Torres de canto internas para parafusos M3 da tampa (chanfradas a 45° sem atravessar a face 45°)
            for (cx = [cab_x_tras + cab_parede + 4.0, cab_x_frente_sup - cab_parede - 4.0],
                 cy = [-(y_int - 4.0), (y_int - 4.0)]) {
                hull() {
                    translate([cx, cy, cab_z_topo - 8.0])
                        cylinder(d = 9.0, h = 8.0);
                    translate([cx + (cx < 0 ? -3.0 : 3.0), cy + (cy < 0 ? -3.0 : 3.0), cab_z_topo - 13.5])
                        cylinder(d = 2.0, h = 1.0);
                }
            }
        }

        // ---------------------------------------------------------------------
        // SUBTRAÇÕES FINAIS (Encaixe da coluna, furos dos mancais, parafusos)
        // ---------------------------------------------------------------------

        // Encaixe inferior para a espiga da coluna (Z = 185.5 .. 197.0)
        translate([-cav_col_x / 2, -cav_col_y / 2, cab_z_base - 0.5])
            cube([cav_col_x, cav_col_y, col_espiga_sup_alt + 1.5]);

        // Mancal frontal + mancal traseiro + furos de montagem do solenoide e encoder
        para_espaco_mecanismo() {
            // Furo do mancal frontal (parede 45°, Ø10.4)
            translate([0, 0, -6.5])
                cylinder(d = mancal_diam_furo, h = 8.5);

            // Furo do mancal traseiro (Ø10.4)
            translate([0, 0, mancal_tras_w_inicio - 1.0])
                cylinder(d = mancal_diam_furo, h = 9.0);

            // 2 furos de passagem M3 (Ø3.3) no berço do solenoide + rebaixo p/ cabeça
            for (fu = [sol_u_frente - 7.5, sol_u_frente - 22.5]) {
                translate([fu, 0, -32.0])
                    cylinder(d = 3.3, h = 8.0);
                translate([fu, 0, -31.5])
                    cylinder(d = 6.2, h = 2.5);
            }

            // Furo piloto M2.5 (Ø2.2) no suporte do encoder óptico
            translate([u_enc_furo, -y_int - 1.0, enc_w_centro])
                rotate([-90, 0, 0])
                    cylinder(d = 2.2, h = 10.0);
        }

        // Furos piloto M3 (Ø2.6) nas 4 torres da tampa
        for (cx = [cab_x_tras + cab_parede + 4.0, cab_x_frente_sup - cab_parede - 4.0],
             cy = [-(y_int - 4.0), (y_int - 4.0)]) {
            translate([cx, cy, cab_z_topo - 10.0])
                cylinder(d = 2.6, h = 11.0);
        }

        // Furos M3 transversais no colar interno da coluna (acessíveis por dentro, Z = 191)
        for (sy = [-1, 1]) {
            translate([0, sy * (cav_col_y / 2 + 1.5), cab_z_base + 5.0])
                rotate([90, 0, 0])
                    cylinder(d = 3.2, h = 6.0, center = true);
        }

        // Corte lateral opcional apenas para renderização de visualização do mecanismo
        if (corte_visualizacao) {
            translate([cab_x_tras - 5, -cab_larg_y, cab_z_base - 5])
                cube([cab_x_frente_sup - cab_x_tras + 15, cab_larg_y + 1.0, cab_z_topo - cab_z_base + 20]);
        }
    }
}

// Renderização standalone (pronta para exportação STL na posição de impressão)
cabecote_catraca(para_impressao = true, corte_visualizacao = false);
