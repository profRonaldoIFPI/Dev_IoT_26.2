// Miniatura de gol de futebol / futsal 3D - modelo estilo trave escolar/quadra
// Totalmente desmontavel (encaixes por pressao sem cola) e 100% imprimivel DEITADO em PETG, sem suportes.
// Pensado para apresentacao escolar (SNCT) com passagem frontal livre para deteccao da bola por sensores.
//
// part:
//   "assembled"     gol montado completo (padrao)
//   "exploded"      vista explodida mostrando todos os encaixes
//   "print_frame"   mesa 1: 2 laterais + 3 travessas (deitados, z=0)
//   "print_net"     mesa 2: 4 paineis de rede (deitados, z=0)
//   "layout"        todas as 9 pecas juntas na mesa
//   "side_l" | "side_r" | "bar_front" | "bar_top_rear" | "bar_bot_rear"
//   "net_side_l" | "net_side_r" | "net_top" | "net_back"
part = "assembled";

// ---------------- PARAMETROS PRINCIPAIS ----------------
W       = 150;    // largura externa frontal (mm)
H       = 100;    // altura externa frontal (mm)
Db      = 62;     // profundidade na base (mm)
Dt      = 28;     // profundidade no topo (mm) -> inclinacao traseira ~20 graus

frame_t = 7.0;    // espessura lateral das travas/laterais (eixo X)
front_w = 8.0;    // largura dos postes frontais e travessao (visual mais robusto)
rear_w  = 6.5;    // largura das barras superiores, traseiras e de base

// ---------------- REDE E MALHA ----------------
nt      = 2.0;    // espessura das pecas de rede (rigida e duravel em PETG)
rim     = 1.8;    // moldura perimetral de cada painel de rede
cord    = 1.2;    // espessura do fio da malha (3 perimetros em bico 0.4 mm)
open    = 5.2;    // abertura quadrada da malha
pitch   = cord + open;

// ---------------- TOLERANCIAS E ENCAIXES (PETG) ----------------
tol     = 0.20;   // folga por lado nos encaixes por pressao
gap     = 0.25;   // folga visual entre painel de rede e estrutura

tenon_l = 4.5;    // comprimento da espiga das travessas
tab_w   = 3.6;    // largura das abas da rede (teto e fundo)
tab_l   = 3.0;    // comprimento das abas da rede

// Orelhas e pinos verticais das redes laterais (encaixe direto sem dobrar)
ear_len = 6.5;    // comprimento da orelha ao longo da barra
ear_ext = 2.5;    // avanco da orelha sobre a face interna da lateral
lug_len = 3.8;    // comprimento do pino retangular
lug_w   = 1.8;    // largura do pino retangular
lug_h   = 2.2;    // altura do pino

// ---------------- SENSORES OPCIONAIS NOS POSTES ----------------
sensor_holes = false;     // true para furar os postes frontais para sensores (ex: IR/laser 5 mm)
sensor_d     = 5.2;       // diametro do furo do sensor (5.2 mm para LED/fototransistor 5 mm)
sensor_zs    = [25, 55];  // alturas dos furos nos dois postes frontais

$fn = 32;

// ---------------- GEOMETRIA DERIVADA ----------------
span = W - 2*frame_t;

// Centros dos cantos arredondados traseiros da lateral (y, z)
P_tr = [Dt - rear_w/2, H - rear_w/2];
P_br = [Db - rear_w/2, rear_w/2];

d_tr_br = P_br - P_tr;
Ls = norm(d_tr_br);
uy = d_tr_br[0]/Ls;  uz = d_tr_br[1]/Ls;   // vetor unitario ao longo da escora (P_tr -> P_br)
ny = -uz;            nz = uy;              // normal externa (apontando para fora do gol)

// Matriz de transformacao do painel traseiro inclinado: local (x, s, d_perp) -> mundo (x, y, z)
M_back = [
  [1, 0,  0,  0],
  [0, uy, ny, P_tr[0]],
  [0, uz, nz, P_tr[1]],
  [0, 0,  0,  1]
];

// Abertura trapezoidal interna da lateral em (y, z)
n_line_in = ny*P_tr[0] + nz*P_tr[1] - rear_w/2;
V_bf = [front_w, rear_w];
V_br = [(n_line_in - nz*rear_w)/ny, rear_w];
V_tr = [(n_line_in - nz*(H - rear_w))/ny, H - rear_w];
V_tf = [front_w, H - rear_w];
side_open_poly = [V_bf, V_br, V_tr, V_tf];

// Dimensoes dos paineis de rede de teto e fundo
top_y0 = front_w + gap;
top_y1 = Dt - rear_w - gap;
top_x0 = frame_t + gap;
top_x1 = W - frame_t - gap;

s_margin = (rear_w/2)*(abs(uy) + abs(uz)) + gap;
back_s0 = s_margin;
back_s1 = Ls - s_margin;

// Posicoes das abas de rede
top_tab_xs  = [35, 75, 115];
top_side_y  = 18.0;                        // afastado da orelha superior (y=11.5) e da espiga
back_tab_xs = [27, 59, 91, 123];           // intercalados com top_tab_xs para maior rigidez
back_side_s = [18, 40, 62, 82];

// Orelhas da rede lateral: [y_base, z_base, dir_y, dir_z, norm_y, norm_z, len]
// Convencao: dir = (cos(ang), sin(ang)) e a direcao ao longo da barra tal que (-dir_z, dir_y) aponta para DENTRO da barra.
// Posicionadas fora dos cantos, das espigas e dos bolsos das redes de teto/fundo.
side_ears = [
  [front_w, 35,          0,  1, -1,  0, ear_len],  // poste frontal baixo
  [front_w, 72,          0,  1, -1,  0, ear_len],  // poste frontal alto
  [22,      rear_w,     -1,  0,  0, -1, ear_len],  // barra de base frente
  [40,      rear_w,     -1,  0,  0, -1, ear_len],  // barra de base fundo
  [11.5,    H - rear_w,  1,  0,  0,  1, 5.6],      // braco superior (entre front_w e top_side_y)
  [P_tr[0] + 29*uy - (rear_w/2)*ny, P_tr[1] + 29*uz - (rear_w/2)*nz, uy, uz, ny, nz, ear_len],
  [P_tr[0] + 72*uy - (rear_w/2)*ny, P_tr[1] + 72*uz - (rear_w/2)*nz, uy, uz, ny, nz, ear_len]
];

// Posicoes das espigas (mortises nas laterais / tenons nas travessas)
// Cada entrada: [y0, y1, z0, z1] sem folga (folga adicionada na fura da lateral)
m_front    = [2.2, 5.8, H - front_w, H - front_w + 3.6];
m_top_rear = [Dt - rear_w, Dt - rear_w + 3.2, H - rear_w + 1.65, H - 1.65];
m_bot_rear = [Db - rear_w, Db - rear_w + 3.2, 1.65, rear_w - 1.65];

// ---------------- MODULOS AUXILIARES ----------------
module box_yz(y0, y1, z0, z1, x0, x1) {
  translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

// Aba 2D chanfrada na ponta, saindo da borda em +Y local (largura w ao longo de X, comprimento len)
module chamfer_tab2d(w, len, ch=0.45) {
  polygon([
    [-w/2, -0.5],
    [ w/2, -0.5],
    [ w/2,  len - ch],
    [ w/2 - ch, len],
    [-w/2 + ch, len],
    [-w/2,  len - ch]
  ]);
}

// Espiga retangular chanfrada na ponta ao longo de X (dir = -1 para x<x_face, +1 para x>x_face)
module tenon_x(x_face, dir, y0, y1, z0, z1, len, ch=0.5) {
  yc = (y0 + y1)/2;  zc = (z0 + z1)/2;
  yw = y1 - y0;      zw = z1 - z0;
  // Corpo ate len - ch + ponta chanfrada
  hull() {
    translate([dir > 0 ? x_face - 0.1 : x_face - (len - ch), y0, z0])
      cube([len - ch + 0.1, yw, zw]);
    translate([dir > 0 ? x_face + len - ch : x_face - len, yc - (yw/2 - ch), zc - (zw/2 - ch)])
      cube([ch, yw - 2*ch, zw - 2*ch]);
  }
}

// Malha quadrada 2D dentro de um poligono ou retangulo
module square_grid2d(span_max=220) {
  n = ceil(span_max / pitch) + 2;
  for (k = [-n : n]) {
    translate([k*pitch, 0]) square([cord, span_max*2], center=true);
    translate([0, k*pitch]) square([span_max*2, cord], center=true);
  }
}

// ---------------- ESTRUTURA: LATERAIS ----------------
module side2d() {
  difference() {
    union() {
      // Poste frontal robusto (cantos limpos no chao e chanfro suave no topo frontal)
      polygon([[0,0], [front_w,0], [front_w,H], [1.0,H], [0,H-1.0]]);
      // Braco superior ate curva traseira
      hull() {
        translate([1.0, H - rear_w]) square([front_w - 1.0, rear_w]);
        translate(P_tr) circle(d=rear_w);
      }
      // Escora traseira inclinada
      hull() {
        translate(P_tr) circle(d=rear_w);
        translate(P_br) circle(d=rear_w);
      }
      // Barra de base
      hull() {
        square([front_w, rear_w]);
        translate(P_br) circle(d=rear_w);
      }
    }
    // Garante abertura interna perfeitamente nitida
    polygon(side_open_poly);
  }
}

module side_ear_cut(e, is_lug=false) {
  // e = [yb, zb, dy, dz, ny, nz, len]
  len = e[6];
  ang = atan2(e[3], e[2]);
  translate([0, e[0], e[1]])
    rotate([ang, 0, 0]) {
      if (!is_lug) {
        // Assento raso para a orelha (profundidade nt)
        translate([frame_t - nt, -(len/2 + tol), -0.3])
          cube([nt + 0.2, len + 2*tol, ear_ext + tol + 0.3]);
      } else {
        // Furo fundo para o pino retangular
        translate([frame_t - nt - lug_h - 0.4, -(lug_len/2 + tol), (ear_ext - lug_w)/2 - tol])
          cube([lug_h + 0.6, lug_len + 2*tol, lug_w + 2*tol]);
      }
    }
}

module side_world() {
  difference() {
    // Corpo extrudado de x=0 (face externa, fica na mesa) ate x=frame_t (face interna)
    multmatrix([[0,0,1,0], [1,0,0,0], [0,1,0,0], [0,0,0,1]])
      linear_extrude(frame_t) side2d();

    // 1. Tres encaixes das travessas (furados direto da face interna x=frame_t)
    for (m = [m_front, m_top_rear, m_bot_rear]) {
      box_yz(m[0] - tol, m[1] + tol, m[2] - tol, m[3] + tol, frame_t - tenon_l - 0.4, frame_t + 0.2);
    }

    // 2. Bolso lateral da rede de teto
    box_yz(top_side_y - tab_w/2 - tol, top_side_y + tab_w/2 + tol,
           H - rear_w/2 - nt/2 - tol, H - rear_w/2 + nt/2 + tol,
           frame_t - tab_l - 0.4, frame_t + 0.2);

    // 3. Bolsos laterais da rede de fundo (inclinada)
    for (s = back_side_s) {
      multmatrix(M_back)
        translate([frame_t - tab_l - 0.4, s - tab_w/2 - tol, -nt/2 - tol])
          cube([tab_l + 0.6, tab_w + 2*tol, nt + 2*tol]);
    }

    // 4. Assentos e furos das 7 orelhas da rede lateral
    for (e = side_ears) {
      side_ear_cut(e, false);
      side_ear_cut(e, true);
    }

    // 5. Furos opcionais para sensores no poste frontal (impresso verticalmente -> sem suportes)
    if (sensor_holes) {
      for (sz = sensor_zs)
        translate([-0.2, front_w/2, sz])
          rotate([0, 90, 0])
            cylinder(d=sensor_d, h=frame_t + 0.4);
    }
  }
}

module side_print_l() {
  // Face externa x=0 vira z_print=0; poste frontal ao longo de +Y_print, base ao longo de +X_print
  multmatrix([[0,1,0,0], [0,0,1,0], [1,0,0,0], [0,0,0,1]]) side_world();
}

module side_print_r() {
  // Espelho da lateral esquerda mantem x=0 na mesa (z_print=0)
  translate([Db, 0, 0]) mirror([1,0,0]) side_print_l();
}

// ---------------- ESTRUTURA: TRAVESSAS ----------------
module bar_front_world() {
  difference() {
    union() {
      // Secao frontal em y=0..front_w, z=H-front_w..H com chanfro sutil na quina superior frontal (y=0, z=H)
      translate([frame_t, 0, H])
        rotate([0, 90, 0])
          linear_extrude(span)
            polygon([[1.0,0], [front_w,0], [front_w,front_w], [0,front_w], [0,1.0]]);
      // Espigas nas duas extremidades, rentes a face inferior (z = H - front_w)
      tenon_x(frame_t,     -1, m_front[0], m_front[1], m_front[2], m_front[3], tenon_l);
      tenon_x(W - frame_t,  1, m_front[0], m_front[1], m_front[2], m_front[3], tenon_l);
    }
    // Rasgos para as abas frontais da rede de teto
    for (tx = top_tab_xs) {
      translate([tx - tab_w/2 - tol, front_w - tab_l - 0.4, H - rear_w/2 - nt/2 - tol])
        cube([tab_w + 2*tol, tab_l + 0.6, nt + 2*tol]);
    }
  }
}

module bar_top_rear_world() {
  difference() {
    union() {
      // Corpo com chanfro de 1.0 mm na quina externa traseira (Dt, H)
      translate([frame_t, 0, 0])
        rotate([0, 90, 0])
          linear_extrude(span)
            polygon([
              [-H, Dt - rear_w],
              [-(H - rear_w), Dt - rear_w],
              [-(H - rear_w), Dt],
              [-(H - 1.0), Dt],
              [-H, Dt - 1.0]
            ]);
      tenon_x(frame_t,     -1, m_top_rear[0], m_top_rear[1], m_top_rear[2], m_top_rear[3], tenon_l);
      tenon_x(W - frame_t,  1, m_top_rear[0], m_top_rear[1], m_top_rear[2], m_top_rear[3], tenon_l);
    }
    // Rasgos frontais (-Y) para a rede de teto
    for (tx = top_tab_xs) {
      translate([tx - tab_w/2 - tol, Dt - rear_w - 0.2, H - rear_w/2 - nt/2 - tol])
        cube([tab_w + 2*tol, tab_l + 0.6, nt + 2*tol]);
    }
    // Rasgos inclinados para a rede de fundo
    for (bx = back_tab_xs) {
      multmatrix(M_back)
        translate([bx - tab_w/2 - tol, s_margin - gap - tab_l - 0.4, -nt/2 - tol])
          cube([tab_w + 2*tol, tab_l + 0.8, nt + 2*tol]);
    }
  }
}

module bar_bot_rear_world() {
  difference() {
    union() {
      // Corpo apoiado plano no chao (z=0) com chanfro na quina externa traseira (Db, 0)
      translate([frame_t, 0, 0])
        rotate([0, 90, 0])
          linear_extrude(span)
            polygon([
              [-rear_w, Db - rear_w],
              [0, Db - rear_w],
              [0, Db - 1.0],
              [-1.0, Db],
              [-rear_w, Db]
            ]);
      tenon_x(frame_t,     -1, m_bot_rear[0], m_bot_rear[1], m_bot_rear[2], m_bot_rear[3], tenon_l);
      tenon_x(W - frame_t,  1, m_bot_rear[0], m_bot_rear[1], m_bot_rear[2], m_bot_rear[3], tenon_l);
    }
    // Rasgos inclinados para a rede de fundo
    for (bx = back_tab_xs) {
      multmatrix(M_back)
        translate([bx - tab_w/2 - tol, Ls - s_margin + gap - 0.4, -nt/2 - tol])
          cube([tab_w + 2*tol, tab_l + 0.8, nt + 2*tol]);
    }
  }
}

// Orientacoes de impressao das 3 travessas: espigas 100% rentes a mesa (z=0), sem suportes
module bar_front_print() {
  translate([-(frame_t - tenon_l), 0, -(H - front_w)]) bar_front_world();
}
module bar_top_rear_print() {
  translate([-(frame_t - tenon_l), rear_w, 0])
    rotate([90, 0, 0])
      translate([0, -(Dt - rear_w), -(H - rear_w)])
        bar_top_rear_world();
}
module bar_bot_rear_print() {
  translate([-(frame_t - tenon_l), rear_w, 0])
    rotate([90, 0, 0])
      translate([0, -(Db - rear_w), 0])
        bar_bot_rear_world();
}

// ---------------- REDES (4 PAINEIS PLANOS) ----------------
// 1. Rede de teto: local em z = 0..nt, X = top_x0..top_x1, Y = top_y0..top_y1
module net_top_local() {
  linear_extrude(nt) {
    // Moldura + malha interna
    difference() {
      translate([top_x0, top_y0]) square([top_x1 - top_x0, top_y1 - top_y0]);
      translate([top_x0 + rim, top_y0 + rim]) square([top_x1 - top_x0 - 2*rim, top_y1 - top_y0 - 2*rim]);
    }
    intersection() {
      translate([top_x0 + rim - 0.05, top_y0 + rim - 0.05])
        square([top_x1 - top_x0 - 2*rim + 0.1, top_y1 - top_y0 - 2*rim + 0.1]);
      translate([W/2, (top_y0 + top_y1)/2]) square_grid2d(W);
    }
    // Abas frontais (entram em bar_front) e traseiras (entram em bar_top_rear)
    for (tx = top_tab_xs) {
      translate([tx, top_y0]) rotate([0, 0, 180]) chamfer_tab2d(tab_w, gap + tab_l);
      translate([tx, top_y1]) chamfer_tab2d(tab_w, gap + tab_l);
    }
    // Abas laterais (entram nas laterais esquerda e direita)
    translate([top_x0, top_side_y]) rotate([0, 0,  90]) chamfer_tab2d(tab_w, gap + tab_l);
    translate([top_x1, top_side_y]) rotate([0, 0, -90]) chamfer_tab2d(tab_w, gap + tab_l);
  }
}

module net_top_world() {
  translate([0, 0, H - rear_w/2 - nt/2]) net_top_local();
}
module net_top_print() {
  translate([-top_x0 + tab_l + gap, -top_y0 + tab_l + gap, 0]) net_top_local();
}

// 2. Rede de fundo inclinada: local em z = 0..nt, X = top_x0..top_x1, Y = back_s0..back_s1
module net_back_local() {
  linear_extrude(nt) {
    difference() {
      translate([top_x0, back_s0]) square([top_x1 - top_x0, back_s1 - back_s0]);
      translate([top_x0 + rim, back_s0 + rim]) square([top_x1 - top_x0 - 2*rim, back_s1 - back_s0 - 2*rim]);
    }
    intersection() {
      translate([top_x0 + rim - 0.05, back_s0 + rim - 0.05])
        square([top_x1 - top_x0 - 2*rim + 0.1, back_s1 - back_s0 - 2*rim + 0.1]);
      translate([W/2, (back_s0 + back_s1)/2]) square_grid2d(W);
    }
    // Abas superior e inferior (entram em bar_top_rear e bar_bot_rear)
    for (bx = back_tab_xs) {
      translate([bx, back_s0]) rotate([0, 0, 180]) chamfer_tab2d(tab_w, gap + tab_l);
      translate([bx, back_s1]) chamfer_tab2d(tab_w, gap + tab_l);
    }
    // Abas laterais (entram nas laterais esquerda e direita)
    for (s = back_side_s) {
      translate([top_x0, s]) rotate([0, 0,  90]) chamfer_tab2d(tab_w, gap + tab_l);
      translate([top_x1, s]) rotate([0, 0, -90]) chamfer_tab2d(tab_w, gap + tab_l);
    }
  }
}

module net_back_world() {
  multmatrix(M_back) translate([0, 0, -nt/2]) net_back_local();
}
module net_back_print() {
  translate([-top_x0 + tab_l + gap, -back_s0 + tab_l + gap, 0]) net_back_local();
}

// 3. Redes laterais trapezoidais (em 2D no plano YZ antes de posicionar)
// Em impressao: face que encosta em x=frame_t fica em z_print=0; pinos sobem em +Z_print (0 overhang)
module net_side_print_l() {
  // Placa 2D no plano XY (x = y_mundo, y = z_mundo)
  linear_extrude(nt) {
    difference() {
      offset(delta=-gap) polygon(side_open_poly);
      offset(delta=-gap-rim) polygon(side_open_poly);
    }
    intersection() {
      offset(delta=-gap-rim+0.05) polygon(side_open_poly);
      translate([front_w, rear_w]) square_grid2d(H);
    }
    // 7 orelhas que apoiam nos assentos da lateral
    for (e = side_ears) {
      ang = atan2(e[3], e[2]);
      translate([e[0], e[1]]) rotate([0, 0, ang])
        translate([-e[6]/2, -gap - 0.1]) square([e[6], ear_ext + gap + 0.1]);
    }
  }
  // 7 pinos verticais subindo a partir de z_print = nt, com chanfro na ponta
  for (e = side_ears) {
    ang = atan2(e[3], e[2]);
    translate([e[0], e[1], nt - 0.1]) rotate([0, 0, ang])
      translate([0, (ear_ext - lug_w)/2 + lug_w/2, 0]) {
        hull() {
          translate([-lug_len/2, -lug_w/2, 0]) cube([lug_len, lug_w, lug_h - 0.4 + 0.1]);
          translate([-(lug_len/2 - 0.35), -(lug_w/2 - 0.35), lug_h + 0.1 - 0.01])
            cube([lug_len - 0.7, lug_w - 0.7, 0.01]);
        }
      }
  }
}

module net_side_print_r() {
  translate([Db, 0, 0]) mirror([1,0,0]) net_side_print_l();
}

module net_side_world_l() {
  // Face z_print=0 fica em x=frame_t; placa ocupa x=frame_t-nt..frame_t; pinos vao para -X
  multmatrix([[0, 0, -1, frame_t], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
    net_side_print_l();
}

// ---------------- MONTAGEM E VISTA EXPLODIDA ----------------
module assembled(exp=0) {
  color("white") {
    translate([-exp, 0, 0]) side_world();
    translate([W + exp, 0, 0]) mirror([1,0,0]) side_world();
    translate([0, 0,  exp*0.6]) bar_front_world();
    translate([0, exp*0.3, exp*0.3]) bar_top_rear_world();
    translate([0, exp*0.3, 0]) bar_bot_rear_world();
  }
  color("#dce6f2") {
    translate([-exp*0.55, 0, 0]) net_side_world_l();
    translate([W + exp*0.55, 0, 0]) mirror([1,0,0]) net_side_world_l();
    translate([0, 0, exp*1.1]) net_top_world();
    translate([0, exp*1.0, -exp*0.3]) net_back_world();
  }
}

// ---------------- MESAS DE IMPRESSAO (100% EM Z=0) ----------------
module print_frame() {
  // 2 laterais lado a lado (encaixadas invertidas para economizar espaco)
  side_print_l();
  translate([Db + 8, H, 0]) rotate([0, 0, 180]) translate([-Db, 0, 0]) side_print_r();
  // 3 travessas logo acima
  translate([0, H + 8,  0]) bar_front_print();
  translate([0, H + 22, 0]) bar_top_rear_print();
  translate([0, H + 35, 0]) bar_bot_rear_print();
}

module print_net() {
  // Rede de fundo + rede de teto + 2 redes laterais compactadas dentro de 200x190 mm
  net_back_print();
  translate([0, (back_s1 - back_s0) + 2*tab_l + 8, 0]) net_top_print();
  translate([0, (back_s1 - back_s0) + (top_y1 - top_y0) + 4*tab_l + 68, 0]) {
    translate([-4, 0, 0]) rotate([0, 0, -90]) net_side_print_l();
    translate([196, -62, 0]) rotate([0, 0, 90]) net_side_print_r();
  }
}

// ---------------- SELECAO DE MODO ----------------
if      (part == "assembled")    assembled(0);
else if (part == "exploded")     assembled(28);
else if (part == "print_frame")  print_frame();
else if (part == "print_net")    print_net();
else if (part == "layout")       { print_frame(); translate([165, 0, 0]) print_net(); }
else if (part == "side_l")       side_print_l();
else if (part == "side_r")       side_print_r();
else if (part == "bar_front")    bar_front_print();
else if (part == "bar_top_rear") bar_top_rear_print();
else if (part == "bar_bot_rear") bar_bot_rear_print();
else if (part == "net_side_l")   net_side_print_l();
else if (part == "net_side_r")   net_side_print_r();
else if (part == "net_top")      net_top_print();
else if (part == "net_back")     net_back_print();
else echo("ERRO: valor desconhecido para 'part':", part);
