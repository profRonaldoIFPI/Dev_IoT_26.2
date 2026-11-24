// =============================================================================
// catraca_completa.scad - Montagem mestre da Maquete Funcional de Catraca Tripé
// Modos disponíveis:
//   "montado"         - Catraca completa montada (com eletrônica interna)
//   "corte_mecanismo" - Cabeçote seccionado exibindo solenoide, rotor e encoder
//   "explodido"       - Vista explodida na ordem real de montagem
//   "mesa_impressao"  - Todas as peças orientadas na mesa (Z=0) sem suportes
// =============================================================================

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

// Seletor principal de visualização
modo               = "montado"; // "montado" | "corte_mecanismo" | "explodido" | "mesa_impressao"
solenoide_acionado = false;     // false = travado | true = liberado (êmbolo recuado)
angulo_rotor       = 0.0;       // 0°, 120°, 240° (posições de parada) ou ângulo intermediário

module conjunto_bracos_montado() {
    for (i = [0 : 2]) {
        rotate([0, 0, i * 120])
        translate([0, 0, cubo_w_orig_braco])
        rotate([0, cubo_ang_braco, 0])
            color([0.78, 0.80, 0.84])
                braco_catraca(para_impressao = false);
    }
}

module catraca_completa(
    modo = "montado",
    solenoide_acionado = false,
    angulo_rotor = 0.0
) {
    if (modo == "montado" || modo == "corte_mecanismo") {
        corte = (modo == "corte_mecanismo");

        // 1. Base e Coluna
        color([0.16, 0.17, 0.19]) base_catraca(para_impressao = false);
        color([0.24, 0.26, 0.29]) coluna_catraca(para_impressao = false);

        // 2. Cabeçote (e tampa se não estiver em corte)
        color([0.36, 0.39, 0.43])
            cabecote_catraca(para_impressao = false, corte_visualizacao = corte);
        if (!corte) {
            color([0.40, 0.43, 0.47])
                tampa_cabecote(para_impressao = false);
        }

        // 3. Mecanismo interno e conjunto rotativo no referencial (u, v, w)
        para_espaco_mecanismo() {
            // Eletrônica de referência
            solenoide_no_mecanismo(acionado = solenoide_acionado);
            encoder_no_mecanismo();

            // Trava traseira e bucha
            color([0.92, 0.45, 0.12]) trava_eixo(para_impressao = false);
            color([0.92, 0.65, 0.15])
                rotate([0, 0, angulo_rotor])
                    bucha_traseira(para_impressao = false);

            // Conjunto rotativo solidarizado pelo eixo chaveado
            rotate([0, 0, angulo_rotor]) {
                color([0.18, 0.58, 0.82]) rotor_interno(para_impressao = false);
                color([0.85, 0.25, 0.25]) eixo_principal(para_impressao = false);
                color([0.62, 0.65, 0.69]) cubo_tripe(para_impressao = false, incluir_tampa = false);
                color([0.14, 0.15, 0.17]) tampa_cubo(para_impressao = false);
                conjunto_bracos_montado();
            }
        }
    }
    else if (modo == "explodido") {
        // Base abaixada
        translate([0, 0, -65])
            color([0.16, 0.17, 0.19]) base_catraca(para_impressao = false);

        // Coluna central
        color([0.24, 0.26, 0.29]) coluna_catraca(para_impressao = false);

        // Cabeçote elevado acima da espiga da coluna
        translate([0, 0, 55]) {
            color([0.36, 0.39, 0.43])
                cabecote_catraca(para_impressao = false, corte_visualizacao = false);

            // Tampa explodida bem acima do núcleo interno
            translate([0, 0, 145])
                color([0.40, 0.43, 0.47]) tampa_cabecote(para_impressao = false);

            // Núcleo interno elevado acima da boca do cabeçote (zero colisão)
            translate([0, 0, 90])
                para_espaco_mecanismo() {
                    translate([0, -32, 0])
                        encoder_no_mecanismo();

                    translate([-26, 0, 0])
                        solenoide_no_mecanismo(acionado = solenoide_acionado);

                    rotate([0, 0, angulo_rotor])
                        color([0.18, 0.58, 0.82]) rotor_interno(para_impressao = false);

                    translate([0, 0, -18])
                        rotate([0, 0, angulo_rotor])
                            color([0.92, 0.65, 0.15]) bucha_traseira(para_impressao = false);

                    translate([0, 0, -36])
                        color([0.92, 0.45, 0.12]) trava_eixo(para_impressao = false);
                }

            // Eixo, cubo, tampa frontal e braços explodidos pela face 45° (+w)
            para_espaco_mecanismo() {
                rotate([0, 0, angulo_rotor]) {
                    translate([0, 0, 52])
                        color([0.85, 0.25, 0.25]) eixo_principal(para_impressao = false);

                    translate([0, 0, 92])
                        color([0.62, 0.65, 0.69]) cubo_tripe(para_impressao = false, incluir_tampa = false);

                    translate([0, 0, 132])
                        color([0.14, 0.15, 0.17]) tampa_cubo(para_impressao = false);

                    translate([0, 0, 92])
                        for (i = [0 : 2]) {
                            rotate([0, 0, i * 120])
                            translate([0, 0, cubo_w_orig_braco])
                            rotate([0, cubo_ang_braco, 0])
                            translate([0, 0, 38])
                                color([0.78, 0.80, 0.84])
                                    braco_catraca(para_impressao = false);
                        }
                }
            }
        }
    }
    else if (modo == "mesa_impressao") {
        // Disposição organizada de todas as peças planas em Z = 0
        translate([-110, -70, 0]) color([0.16, 0.17, 0.19]) base_catraca(para_impressao = true);
        translate([-110,  45, 0]) color([0.24, 0.26, 0.29]) coluna_catraca(para_impressao = true);
        translate([  15, -70, 0]) color([0.36, 0.39, 0.43]) cabecote_catraca(para_impressao = true);
        translate([  15,  55, 0]) color([0.40, 0.43, 0.47]) tampa_cabecote(para_impressao = true);
        translate([ 140, -65, 0]) color([0.18, 0.58, 0.82]) rotor_interno(para_impressao = true);
        translate([ 145,   5, 0]) color([0.62, 0.65, 0.69]) cubo_tripe(para_impressao = true, incluir_tampa = true);
        translate([ 145,  70, 0]) color([0.85, 0.25, 0.25]) conjunto_eixo_e_travas(para_impressao = true);

        // 3 unidades do braço
        for (i = [0 : 2]) {
            translate([-30 + i * 25, 130, 0])
                color([0.78, 0.80, 0.84]) braco_catraca(para_impressao = true);
        }
    }
}

catraca_completa(
    modo = modo,
    solenoide_acionado = solenoide_acionado,
    angulo_rotor = angulo_rotor
);

