// Miniatura de gol de futebol 3D - frente 150 x 100 mm (largura x altura)
// Traves redondas de 5 mm, laterais triangulares, rede em malha de quadrados (fio 1 mm, abertura 5 mm).
// Estrutura: 2 laterais (triangulos) + 2 travas (travessao frontal e barra traseira no chao).
// Rede: 3 pecas (2 triangulos laterais + painel inclinado teto/fundo), presas por pinos em furos da estrutura.
// Tudo imprime DEITADO, sem suporte.
//
// part: "assembled"   gol montado
//       "print_frame" 2 laterais + 2 travas
//       "print_net"   as 3 pecas de rede
//       "layout"      tudo junto
part = "assembled";

W = 150;  H = 100;      // frente: largura x altura
D = 60;                 // profundidade no chao
R = 2.5;                // raio das traves (diametro 5 mm)

g    = 0.2;             // folga rede/trave
nt   = 1.6;             // espessura da rede
rim  = 1.5;             // borda da rede
cord = 1.0;             // fio da malha
open = 5;               // abertura da malha
pitch = cord + open;
pd = 2.0; pl = 2.2;     // pino da rede
hd = 2.4; hl = 2.3;     // furo para pino da rede
bpd = 2.4; bpl = 3.0;   // pino das travas
bhd = 2.8; bhl = 3.0;   // furo das travas (nos vertices)
nodeD = 6;              // vertices B e C um pouco mais grossos

Ls = sqrt((D-2*R)*(D-2*R)+(H-2*R)*(H-2*R));
ux = (D-2*R)/Ls;  uz = -(H-2*R)/Ls;      // direcao da trave inclinada (y,z), de B para C
A = [R,R,R];  B = [R,R,H-R];  C = [R,D-R,R];

M_side = [[0,0,1,R],[1,0,0,0],[0,1,0,0],[0,0,0,1]];             // local (y,z,esp) -> mundo, lateral esquerda
M_top  = [[0,1,0,0],[ux,0,uz,R],[uz,0,-ux,H-R],[0,0,0,1]];      // local (s,x,esp) -> mundo, painel inclinado

// ---- triangulo interno (abertura) da lateral, em coordenadas (y,z) ----
ny = (H-2*R)/Ls;  nz = (D-2*R)/Ls;       // normal externa da trave inclinada
nB = ny*B[1] + nz*B[2] - R;              // n.p = nB  (linha deslocada R para dentro)
V1 = [2*R,2*R];
V2 = [2*R, (nB-ny*2*R)/nz];
V3 = [(nB-nz*2*R)/ny, 2*R];
side_poly = [V1,V3,V2];

function edge_pegs(P,Q,n,ts) = [for (t=ts) let(p=P+(Q-P)*t - n*g) [p[0],p[1],n[0],n[1]]];
side_pegs = concat(
  edge_pegs(V1,V2,[-1,0],[0.25,0.55,0.8]),     // poste frontal
  edge_pegs(V1,V3,[0,-1],[0.3,0.7]),          // barra do chao
  edge_pegs(V2,V3,[ny,nz],[0.2,0.5,0.8])      // trave inclinada
);

top_poly = [[R,2*R],[Ls-R,2*R],[Ls-R,W-2*R],[R,W-2*R]];
top_s = [18,42,66,90];
top_xp = [45,105];
top_pegs = concat(
  [for (s=top_s) [s, 2*R+g, 0,-1]],
  [for (s=top_s) [s, W-2*R-g, 0,1]],
  [for (x=top_xp) [R+g, x, -1,0]],
  [for (x=top_xp) [Ls-R-g, x, 1,0]]
);

// ---- furos ----
module hole_local(M, p) {
  multmatrix(M) translate([p[0]+p[2]*(g-0.05), p[1]+p[3]*(g-0.05), 0])
    rotate([0,0,atan2(p[3],p[2])]) rotate([0,90,0]) cylinder(d=hd, h=hl+0.05, $fn=24);
}
module hole_node(p) translate([W/2<0?0:2*R+0.5+0.05, p[1], p[2]]) rotate([0,-90,0]) cylinder(d=bhd, h=bhl+0.05, $fn=24);

// ---- estrutura ----
module tube(P,Q) hull() { translate(P) sphere(d=2*R,$fn=24); translate(Q) sphere(d=2*R,$fn=24); }

module side_world() {
  difference() {
    intersection() {
      union() {
        tube(A,B); tube(A,C); tube(B,C);
        translate(B) sphere(d=nodeD,$fn=24);
        translate(C) sphere(d=nodeD,$fn=24);
      }
      translate([0,-50,-50]) cube([20,300,300]);   // corta o que passaria da mesa
    }
    for (p=side_pegs) hole_local(M_side, p);
    for (p=top_pegs) if (p[3]<0) hole_local(M_top, p);
    hole_node(B); hole_node(C);
  }
}
module side_print() multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) side_world();

bx0 = nodeD/2 + R;     // inicio da barra (x=5.5)
bl  = W - 2*bx0;
module bar_world(y, z, front) {
  difference() {
    union() {
      translate([bx0,y,z]) rotate([0,90,0]) cylinder(r=R, h=bl, $fn=32);
      for (x=[bx0-bpl, bx0+bl-0.1]) translate([x,y,z]) rotate([0,90,0]) cylinder(d=bpd, h=bpl+0.1, $fn=24);
    }
    for (p=top_pegs) if ((front && p[2]<0) || (!front && p[2]>0)) hole_local(M_top, p);
  }
}
module bar_front_world() bar_world(R, H-R, true);
module bar_rear_world()  bar_world(D-R, R, false);
phi = atan2(uz,ux);
module bar_front_print() translate([bpl,0,R]) rotate([90-phi,0,0]) translate([-bx0,-R,-(H-R)]) bar_front_world();
module bar_rear_print()  translate([bpl,0,R]) rotate([270-phi,0,0]) translate([-bx0,-(D-R),-R]) bar_rear_world();

// ---- rede ----
module grid() for (k=[-60:60]) {
  translate([k*pitch,0]) square([cord,800], center=true);
  translate([0,k*pitch]) square([800,cord], center=true);
}
module plate2d(poly) {
  difference() { offset(delta=-g) polygon(poly); offset(delta=-g-rim) polygon(poly); }
  intersection() { offset(delta=-g-rim+0.05) polygon(poly); grid(); }
}
module plate(poly, pegs) {
  linear_extrude(height=nt, center=true) plate2d(poly);
  intersection() {   // pinos com base plana na mesa
    union() for (p=pegs) translate([p[0],p[1],0]) rotate([0,0,atan2(p[3],p[2])]) rotate([0,90,0])
      translate([0,0,-0.3]) cylinder(d=pd, h=pl+0.3, $fn=24);
    translate([-500,-500,-nt/2]) cube([1000,1000,10]);
  }
}
module net_side() plate(side_poly, side_pegs);
module net_top()  plate(top_poly, top_pegs);

// ---- montagem ----
module assembled() {
  color("white") {
    side_world();
    translate([W,0,0]) mirror([1,0,0]) side_world();
    bar_front_world(); bar_rear_world();
  }
  color("lightblue") {
    multmatrix(M_side) net_side();
    translate([W,0,0]) mirror([1,0,0]) multmatrix(M_side) net_side();
    multmatrix(M_top) net_top();
  }
}

// ---- impressao ----
module print_frame() {
  side_print();
  translate([D+10,0,0]) side_print();
  translate([0,H+10,0]) bar_front_print();
  translate([0,H+22,0]) bar_rear_print();
}
module print_net() {
  translate([0,0,nt/2]) net_top();
  for (i=[0:1]) translate([Ls+10, i*(H+6), nt/2]) translate([-V1[0]+0,0,0]) net_side();
}

if (part=="assembled") assembled();
else if (part=="print_frame") print_frame();
else if (part=="print_net") print_net();
else { print_frame(); translate([0,H+50,0]) print_net(); }
