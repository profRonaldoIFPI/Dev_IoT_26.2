// =============================================================================
// vista_explodida.scad - Vista Explodida 3D Interativa (Peças Bloqueadas)
// Projeto: Maquete Funcional de Catraca Tripé (ESP32 + Solenoide + Encoder)
//
// Como explorar no OpenSCAD:
//   1. Abra este arquivo no OpenSCAD e ative View -> Customizer (Personalizador).
//   2. Ajuste `fator_explosao` (0.0 = montado bloqueado | 1.0 = explodido).
//   3. Troque `foco_camera` entre "completa", "cabecote_e_mecanismo" e
//      "nucleo_bloqueio_coaxial" para inspecionar o bloqueio em close-up.
//   4. Alterne `estilo_cabecote` ("corte_lateral", "translucido", "solido")
//      e ligue/desligue peças individuais para explorar detalhes internos.
// =============================================================================

/* [Modo de Visualizacao] */
// Fator de separacao da vista explodida (0.0 = encaixe montado bloqueado)
fator_explosao = 1.0; // [0.0:0.05:2.0]

// Enquadramento de exploracao 3D
foco_camera = "completa"; // ["completa", "cabecote_e_mecanismo", "nucleo_bloqueio_coaxial"]

// Posicao angular travada do tripe (apenas nas 3 paradas de bloqueio a 120 graus)
posicao_bloqueio_deg = 0; // [0:Parada 1 (0 graus), 120:Parada 2 (120 graus), 240:Parada 3 (240 graus)]

// Mantem o embolo do solenoide estendido na posicao de travamento (19 mm)
travar_embolo_solenoide = true;

/* [Inspecao de Detalhes] */
// Estilo de exibicao do cabecote para inspecao dos berços e mancais
estilo_cabecote = "corte_lateral"; // ["corte_lateral", "translucido", "solido", "oculto"]

// Exibe linhas-guia de alinhamento e travamento (apenas no preview F5)
mostrar_linhas_guia = true;

// Exibe parafusos M3 / M2.5 de referencia nas linhas de montagem
mostrar_parafusos_referencia = true;

/* [Visibilidade das Pecas] */
ver_base            = true;
ver_coluna          = true;
ver_cabecote        = true;
ver_tampa_cabecote  = true;
ver_solenoide       = true;
ver_encoder         = true;
ver_rotor           = true;
ver_eixo            = true;
ver_bucha_e_trava   = true;
ver_cubo_e_tampa    = true;
ver_bracos          = true;

/* [Hidden] */
_INCLUIDO = true;
include <config.scad>
use <componentes_referencia.scad>
use <01_base.scad>
use <02_coluna.scad>
use <03_cabecote.scad>
use <04_tampa_cabecote.scad>
use <05_rotor_interno.scad>
use <06_cubo_tripe.scad>
use <07_eixo_e_travas.scad>
use <08_braco.scad>

// -----------------------------------------------------------------------------
// Utilitários visuais: linhas-guia tracejadas (F5) e parafusos de referência
// -----------------------------------------------------------------------------
module linha_tracejada_3d(p1, p2, d = 0.8, passo = 7.0, cor = [1.0, 0.35, 0.12, 0.70]) {
    if ($preview && mostrar_linhas_guia) {
        dist = norm(p2 - p1);
        if (dist > 0.5) {
            n = max(1, floor(dist / passo));
            color(cor)
            for (i = [0 : 2 : n - 1]) {
                t0 = i / n;
                t1 = min(1.0, (i + 1.0) / n);
                hull() {
                    translate(p1 + (p2 - p1) * t0) sphere(d = d, $fn = 10);
                    translate(p1 + (p2 - p1) * t1) sphere(d = d, $fn = 10);
                }
            }
        }
    }
}

module parafuso_referencia(d_rosca = 3.0, comp = 10.0, d_cab = 5.6, alt_cab = 2.5) {
    color([0.30, 0.32, 0.36]) {
        translate([0, 0, -comp])
            cylinder(d = d_rosca, h = comp, $fn = 24);
        cylinder(d = d_cab, h = alt_cab, $fn = 24);
    }
}

module conjunto_bracos_explodido(desloc_axial_s = 0.0) {
    for (i = [0 : 2]) {
        rotate([0, 0, i * 120])
        translate([0, 0, cubo_w_orig_braco])
        rotate([0, cubo_ang_braco, 0]) {
            if (desloc_axial_s > 0.5) {
                linha_tracejada_3d(
                    [0, 0, cubo_s_inicio_encaixe],
                    [0, 0, cubo_s_inicio_encaixe + desloc_axial_s],
                    d = 0.7, cor = [0.45, 0.75, 0.95, 0.70]
                );
            }
            translate([0, 0, desloc_axial_s])
                color([0.78, 0.80, 0.84])
                    braco_catraca(para_impressao = false);
        }
    }
}

module cabecote_com_estilo(estilo = "corte_lateral") {
    if (estilo == "corte_lateral") {
        color([0.36, 0.39, 0.43])
            cabecote_catraca(para_impressao = false, corte_visualizacao = true);
    } else if (estilo == "translucido") {
        color([0.36, 0.39, 0.43, 0.30])
            cabecote_catraca(para_impressao = false, corte_visualizacao = false);
    } else if (estilo == "solido") {
        color([0.36, 0.39, 0.43])
            cabecote_catraca(para_impressao = false, corte_visualizacao = false);
    }
}

// -----------------------------------------------------------------------------
// Vista principal: Catraca Completa ou Cabeçote + Mecanismo (sem colisões)
// -----------------------------------------------------------------------------
module vista_explodida_completa(
    f = 1.0,
    ang_travado = 0,
    sol_travado = true,
    apenas_cabecote = false
) {
    sol_acionado = !sol_travado;

    // Deslocamentos principais em Z (mm)
    dz_base      = -65.0 * f;
    dz_cabecote  =  55.0 * f;
    dz_nucleo    =  90.0 * f;   // Eleva rotor, solenoide, encoder, bucha e trava acima do topo
    dz_tampa     = 145.0 * f;   // Tampa bem acima da trava_eixo

    // Deslocamentos locais no referencial do mecanismo (u, v, w)
    du_sol       = -26.0 * f;   // Recuo do solenoide ao longo da linha de bloqueio (-u)
    dv_enc       = -32.0 * f;   // Afastamento lateral do encoder (-v -> +Y)
    dw_bucha     = -18.0 * f;   // Afastamento coaxial traseiro da bucha
    dw_trava     = -36.0 * f;   // Afastamento coaxial traseiro do clipe trava U
    dw_eixo      =  52.0 * f;   // Extração frontal do eixo principal (+w)
    dw_cubo      =  92.0 * f;   // Afastamento frontal do cubo tripé (+w)
    dw_tampa_cub = 132.0 * f;   // Afastamento frontal da tampa do cubo (+w)
    ds_bracos    =  38.0 * f;   // Extração axial dos 3 braços a 45°

    // 1. Base e Coluna
    if (!apenas_cabecote) {
        if (ver_base) {
            translate([0, 0, dz_base]) {
                color([0.16, 0.17, 0.19])
                    base_catraca(para_impressao = false);

                // 2x parafusos M3 laterais do colar da base
                if (mostrar_parafusos_referencia) {
                    for (fx = [-14.0, 14.0]) {
                        translate([fx, -(col_larg_y / 2 + 12.0 + 14.0 * f), base_esp + base_colar_alt / 2])
                            rotate([-90, 0, 0])
                                parafuso_referencia(3.0, 10.0, 5.5, 2.2);
                    }
                }
            }
        }

        if (ver_coluna) {
            color([0.24, 0.26, 0.29])
                coluna_catraca(para_impressao = false);
        }

        // Linhas-guia verticais de encaixe da coluna (base <-> coluna <-> cabeçote)
        if (f > 0.02) {
            linha_tracejada_3d([0, 0, dz_base + base_esp], [0, 0, col_z_base],
                               d = 0.9, cor = [0.95, 0.70, 0.20, 0.75]);
            linha_tracejada_3d([0, 0, col_z_topo + col_espiga_sup_alt], [0, 0, cab_z_base + dz_cabecote],
                               d = 0.9, cor = [0.95, 0.70, 0.20, 0.75]);
        }
    }

    // 2. Grupo do Cabeçote, Mecanismo Interno e Conjunto Frontal
    translate([0, 0, dz_cabecote]) {
        if (ver_cabecote && estilo_cabecote != "oculto") {
            cabecote_com_estilo(estilo_cabecote);
        }

        // Tampa superior do cabeçote + 4 parafusos M3
        if (ver_tampa_cabecote) {
            translate([0, 0, dz_tampa])
                color([0.40, 0.43, 0.47])
                    tampa_cabecote(para_impressao = false);

            if (mostrar_parafusos_referencia) {
                dz_par_tampa = dz_tampa + 24.0 * f;
                for (cx = [cab_x_tras + cab_parede + 4.0, cab_x_frente_sup - cab_parede - 4.0],
                     cy = [-(cab_larg_y / 2 - cab_parede - 4.0), (cab_larg_y / 2 - cab_parede - 4.0)]) {
                    translate([cx, cy, cab_z_topo + tampa_alt + dz_par_tampa])
                        parafuso_referencia(3.0, 10.0, 5.6, 2.4);
                    if (f > 0.02) {
                        linha_tracejada_3d([cx, cy, cab_z_topo], [cx, cy, cab_z_topo + tampa_alt + dz_par_tampa],
                                           d = 0.65, cor = [0.65, 0.75, 0.90, 0.65]);
                    }
                }
            }
        }

        // Núcleo interno elevado acima da boca do cabeçote (zero colisão com o casco)
        translate([0, 0, dz_nucleo])
        para_espaco_mecanismo() {
            // Rotor interno travado na parada selecionada
            if (ver_rotor) {
                rotate([0, 0, ang_travado])
                    color([0.18, 0.58, 0.82])
                        rotor_interno(para_impressao = false);
            }

            // Mini Solenoide alinhado exatamente com o disco de travamento (w = -18.0)
            if (ver_solenoide) {
                translate([du_sol, 0, 0])
                    solenoide_no_mecanismo(acionado = sol_acionado);

                // 2x parafusos M3 de fixação do solenoide sob o berço (-w -> +w)
                if (mostrar_parafusos_referencia) {
                    for (fu = [sol_u_frente - 7.5, sol_u_frente - 22.5]) {
                        translate([fu + du_sol, 0, sol_w_centro - sol_corpo_alt / 2 - 8.0 - 12.0 * f])
                            rotate([180, 0, 0])
                                parafuso_referencia(3.0, 8.0, 5.5, 2.2);
                    }
                }

                // Linha de ação do êmbolo travado até o entalhe do rotor (w = rotor_w_trava)
                if (f > 0.02) {
                    u_ponta = sol_u_frente + (sol_travado ? sol_embolo_proj_repouso : (sol_embolo_proj_repouso - sol_curso));
                    linha_tracejada_3d(
                        [u_ponta + du_sol, 0, rotor_w_trava],
                        [-rotor_r_entalhe, 0, rotor_w_trava],
                        d = 0.85, cor = [1.0, 0.25, 0.20, 0.85]
                    );
                }
            }

            // Sensor Encoder Óptico alinhado exatamente com o disco encoder (w = -26.5)
            if (ver_encoder) {
                translate([0, dv_enc, 0])
                    encoder_no_mecanismo();

                // 1x parafuso M2.5 do furo da PCB
                if (mostrar_parafusos_referencia) {
                    u_enc_furo = enc_u_tras_pcb + enc_furo_dist_tras;
                    translate([u_enc_furo, enc_v_pcb_base + dv_enc + 8.0 + 10.0 * f, enc_w_centro])
                        rotate([-90, 0, 0])
                            parafuso_referencia(2.5, 6.0, 4.6, 2.0);
                }

                if (f > 0.02) {
                    linha_tracejada_3d(
                        [0, enc_v_pcb_base + dv_enc, rotor_w_enc],
                        [0, -rotor_r_enc, rotor_w_enc],
                        d = 0.75, cor = [0.25, 0.75, 1.0, 0.75]
                    );
                }
            }

            // Bucha traseira e trava U coaxiais atrás do rotor
            if (ver_bucha_e_trava) {
                translate([0, 0, dw_bucha])
                    rotate([0, 0, ang_travado])
                        color([0.92, 0.65, 0.15])
                            bucha_traseira(para_impressao = false);

                translate([0, 0, dw_trava])
                    color([0.92, 0.45, 0.12])
                        trava_eixo(para_impressao = false);

                if (f > 0.02) {
                    linha_tracejada_3d(
                        [0, 0, -38.15 + dw_trava],
                        [0, 0, -4.5],
                        d = 0.85, cor = [0.95, 0.55, 0.15, 0.75]
                    );
                }
            }
        }

        // Linhas verticais mostrando que o núcleo interno desce para dentro do cabeçote
        if (f > 0.02) {
            para_espaco_mecanismo() {
                linha_tracejada_3d([0, 0, rotor_w_trava], [0, 0, rotor_w_trava], d = 0.5);
            }
            // Guia vertical do centro do rotor montado -> rotor elevado
            p_m_rotor = [
                orig_mecanismo[0] + 0.7071 * rotor_w_trava,
                0,
                orig_mecanismo[2] - 0.7071 * rotor_w_trava
            ];
            linha_tracejada_3d(p_m_rotor, [p_m_rotor[0], 0, p_m_rotor[2] + dz_nucleo],
                               d = 0.7, cor = [0.20, 0.75, 0.95, 0.60]);
        }

        // Conjunto frontal saindo em linha reta pela face 45° do cabeçote (+w)
        para_espaco_mecanismo() {
            if (ver_eixo) {
                translate([0, 0, dw_eixo])
                    rotate([0, 0, ang_travado])
                        color([0.85, 0.25, 0.25])
                            eixo_principal(para_impressao = false);
            }

            if (ver_cubo_e_tampa) {
                translate([0, 0, dw_cubo])
                    rotate([0, 0, ang_travado])
                        color([0.62, 0.65, 0.69])
                            cubo_tripe(para_impressao = false, incluir_tampa = false);

                // Parafuso M3x10 de fixação do cubo na ponta do eixo
                if (mostrar_parafusos_referencia) {
                    translate([0, 0, 21.5 + (dw_cubo + dw_tampa_cub) / 2])
                        rotate([180, 0, 0])
                            parafuso_referencia(3.0, 10.0, 5.6, 2.4);
                }

                translate([0, 0, dw_tampa_cub])
                    rotate([0, 0, ang_travado])
                        color([0.14, 0.15, 0.17])
                            tampa_cubo(para_impressao = false);
            }

            if (ver_bracos) {
                translate([0, 0, dw_cubo])
                    rotate([0, 0, ang_travado])
                        conjunto_bracos_explodido(desloc_axial_s = ds_bracos);
            }

            // Linha axial contínua da face frontal do cabeçote até a tampa do cubo
            if (f > 0.02) {
                linha_tracejada_3d(
                    [0, 0, -35.0],
                    [0, 0, 30.0 + dw_tampa_cub],
                    d = 0.85, cor = [0.90, 0.30, 0.25, 0.75]
                );
            }
        }
    }
}

// -----------------------------------------------------------------------------
// Vista em Close-Up Coaxial: Apenas o Núcleo de Bloqueio (todas as peças
// rotativas e atuadores no mesmo eixo w, centrado na origem [0,0,0])
// -----------------------------------------------------------------------------
module vista_nucleo_bloqueio_coaxial(
    f = 1.0,
    ang_travado = 0,
    sol_travado = true
) {
    sol_acionado = !sol_travado;

    du_sol       = -32.0 * f;
    dv_enc       = -34.0 * f;
    dw_bucha     = -28.0 * f;
    dw_trava     = -52.0 * f;
    dw_eixo      =  40.0 * f;
    dw_cubo      =  82.0 * f;
    dw_tampa_cub = 122.0 * f;
    ds_bracos    =  36.0 * f;

    // Centraliza o plano do disco de travamento próximo da origem e mantém a inclinação real
    translate([0, 0, 15])
    rotate([0, 135, 0])
    rotate([0, 0, 180])
    translate([0, 0, -rotor_w_trava]) {
        if (ver_rotor) {
            rotate([0, 0, ang_travado])
                color([0.18, 0.58, 0.82])
                    rotor_interno(para_impressao = false);
        }

        if (ver_solenoide) {
            translate([du_sol, 0, 0])
                solenoide_no_mecanismo(acionado = sol_acionado);

            if (f > 0.02) {
                u_ponta = sol_u_frente + (sol_travado ? sol_embolo_proj_repouso : (sol_embolo_proj_repouso - sol_curso));
                linha_tracejada_3d(
                    [u_ponta + du_sol, 0, rotor_w_trava],
                    [-rotor_r_entalhe, 0, rotor_w_trava],
                    d = 0.85, cor = [1.0, 0.25, 0.20, 0.85]
                );
            }
        }

        if (ver_encoder) {
            translate([0, dv_enc, 0])
                encoder_no_mecanismo();

            if (f > 0.02) {
                linha_tracejada_3d(
                    [0, enc_v_pcb_base + dv_enc, rotor_w_enc],
                    [0, -rotor_r_enc, rotor_w_enc],
                    d = 0.75, cor = [0.25, 0.75, 1.0, 0.75]
                );
            }
        }

        if (ver_bucha_e_trava) {
            translate([0, 0, dw_bucha])
                rotate([0, 0, ang_travado])
                    color([0.92, 0.65, 0.15])
                        bucha_traseira(para_impressao = false);

            translate([0, 0, dw_trava])
                color([0.92, 0.45, 0.12])
                    trava_eixo(para_impressao = false);
        }

        if (ver_eixo) {
            translate([0, 0, dw_eixo])
                rotate([0, 0, ang_travado])
                    color([0.85, 0.25, 0.25])
                        eixo_principal(para_impressao = false);
        }

        if (ver_cubo_e_tampa) {
            translate([0, 0, dw_cubo])
                rotate([0, 0, ang_travado])
                    color([0.62, 0.65, 0.69])
                        cubo_tripe(para_impressao = false, incluir_tampa = false);

            if (mostrar_parafusos_referencia) {
                translate([0, 0, 21.5 + (dw_cubo + dw_tampa_cub) / 2])
                    rotate([180, 0, 0])
                        parafuso_referencia(3.0, 10.0, 5.6, 2.4);
            }

            translate([0, 0, dw_tampa_cub])
                rotate([0, 0, ang_travado])
                    color([0.14, 0.15, 0.17])
                        tampa_cubo(para_impressao = false);
        }

        if (ver_bracos) {
            translate([0, 0, dw_cubo])
                rotate([0, 0, ang_travado])
                    conjunto_bracos_explodido(desloc_axial_s = ds_bracos);
        }

        if (f > 0.02) {
            linha_tracejada_3d(
                [0, 0, -40.0 + dw_trava],
                [0, 0, 30.0 + dw_tampa_cub],
                d = 0.85, cor = [0.90, 0.30, 0.25, 0.75]
            );
        }
    }
}

// -----------------------------------------------------------------------------
// Execução principal controlada pelo Customizer
// -----------------------------------------------------------------------------
if (foco_camera == "completa") {
    vista_explodida_completa(
        f = fator_explosao,
        ang_travado = posicao_bloqueio_deg,
        sol_travado = travar_embolo_solenoide,
        apenas_cabecote = false
    );
} else if (foco_camera == "cabecote_e_mecanismo") {
    // Centraliza o cabeçote explodido próximo à origem para facilitar orbit/zoom
    translate([-30, 0, -(cab_z_base + 55.0 * fator_explosao + 75.0)])
        vista_explodida_completa(
            f = fator_explosao,
            ang_travado = posicao_bloqueio_deg,
            sol_travado = travar_embolo_solenoide,
            apenas_cabecote = true
        );
} else {
    vista_nucleo_bloqueio_coaxial(
        f = fator_explosao,
        ang_travado = posicao_bloqueio_deg,
        sol_travado = travar_embolo_solenoide
    );
}

