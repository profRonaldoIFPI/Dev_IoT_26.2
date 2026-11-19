// Miniatura de gol de futebol 3D - frente 150 x 100 mm (largura x altura)
// Estrutura: 2 laterais + 3 travessas (sem barra inferior na frente) (encaixe por pinos)
// Rede: 4 pecas (fundo, 2 laterais, teto) que se encaixam por pinos nos furos da estrutura.
// Todas as pecas sao impressas DEITADAS, sem suporte.
//
// part: "assembled"  gol montado (visualizacao)
//       "print_frame" laterais (x2) + travessas (x4)
//       "print_net"   as 4 pecas de rede (fundo, teto, lateral x2)
//       "layout"      tudo junto
part = "assembled";

W  = 150;  H = 100;      // frente: largura x altura
D  = 60;                 // profundidade no chao
Hb = 50;                 // altura do travessao traseiro
bar = 6;                 // secao das barras (6 x 6)

g   = 0.2;               // folga entre rede e barras
nt  = 1.6;               // espessura da rede
rim = 2; cord = 1.0; pitch = 5;   // borda e malha da rede
pd = 2.5; pl = 2.6;       // pino da rede (diametro = espessura da rede)
hd = 2.9; hl = 3.0;      // furo (diametro, profundidade)
bpd = 2.6;               // pino das travessas

k  = (H-Hb)/(D-6);               // inclinacao da barra superior
L  = sqrt((D-6)*(D-6)+(Hb-H)*(Hb-H));
ux = (D-6)/L;  uz = (Hb-H)/L;     // direcao da barra superior (y,z)
function zl(y) = (H-3) - k*(y-3) - 3*sqrt(1+k*k);   // face inferior da barra inclinada

// ---------------- ESTRUTURA ----------------
module side2d() {
  c0=[3,H-3]; c1=[D-3,Hb-3]; n=[-uz,ux];   // normal (para cima)
  square([bar,H]);
  translate([D-bar,0]) square([bar,Hb]);
  square([D,bar]);
  polygon([c0+3*n, c1+3*n, c1-3*n, c0-3*n]);
}
// mapeamentos locais->mundo das pecas de rede
M_side = [[0,0,1,3],[1,0,0,0],[0,1,0,0],[0,0,0,1]];
M_back = [[1,0,0,0],[0,0,-1,D-3],[0,1,0,0],[0,0,0,1]];
M_top  = [[0,1,0,0],[ux,0,uz,3],[uz,0,-ux,H-3],[0,0,0,1]];

// pegs: [a, b, da, db] no plano local da peca (a,b) com direcao de saida
side_pegs = concat(
  [for (y=[18,40]) [y, 6+g, 0,-1]],
  [for (z=[25,60]) [6+g, z, -1,0]],
  [for (z=[14,30]) [D-6-g, z, 1,0]],
  [for (y=[18,38]) [y, zl(y)-g*sqrt(1+k*k), k/sqrt(1+k*k), 1/sqrt(1+k*k)]]
);
back_pegs = concat(
  [for (z=[20,36]) [6+g, z, -1,0]],
  [for (z=[20,36]) [W-6-g, z, 1,0]],
  [for (x=[40,110]) [x, 6+g, 0,-1]],
  [for (x=[40,110]) [x, Hb-6-g, 0,1]]
);
top_pegs = concat(
  [for (yc=[10,28,48]) [(yc-3)/ux, 6+g, 0,-1]],
  [for (yc=[10,28,48]) [(yc-3)/ux, W-6-g, 0,1]]
);

module hole_local(M, p) {
  multmatrix(M) translate([p[0]+p[2]*(g-0.05), p[1]+p[3]*(g-0.05), 0])
    rotate([0,0,atan2(p[3],p[2])]) rotate([0,90,0]) translate([0,0,0]) cylinder(d=hd, h=hl+0.05, $fn=24);
}
module hole_x(y,z) translate([6.05,y,z]) rotate([0,-90,0]) cylinder(d=hd, h=hl+0.05, $fn=24);

module side_world() {
  difference() {
    multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) linear_extrude(bar) side2d();
    for (p=side_pegs) hole_local(M_side, p);
    for (p=top_pegs)  if (p[3]<0) hole_local(M_top, p);
    for (p=back_pegs) if (p[2]<0) hole_local(M_back, p);
    hole_x(3,H-3); hole_x(D-3,3); hole_x(D-3,Hb-3);   // travessas
  }
}
module side_print() multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) side_world();

module bar_part() {
  cube([W-2*bar, bar, bar]);
  for (x=[-pl, W-2*bar-0.1]) translate([x,3,3]) rotate([0,90,0]) cylinder(d=bpd, h=pl+0.1, $fn=24);
}

// ---------------- REDE ----------------
module grid() for (kk=[-60:60]) translate([kk*pitch,0]) {
  rotate(45)  square([cord,800], center=true);
  rotate(-45) square([cord,800], center=true);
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
side_poly = [[6,6],[D-6,6],[D-6,zl(D-6)],[6,zl(6)]];
back_poly = [[6,6],[W-6,6],[W-6,Hb-6],[6,Hb-6]];
top_poly  = [[3/ux,6],[(D-9)/ux,6],[(D-9)/ux,W-6],[3/ux,W-6]];

module net_side() plate(side_poly, side_pegs);
module net_back() plate(back_poly, back_pegs);
module net_top()  plate(top_poly, top_pegs);

// ---------------- MONTAGEM ----------------
module assembled() {
  color("white") {
    side_world();
    translate([W,0,0]) mirror([1,0,0]) side_world();
    for (b=[[0,H-6],[D-6,Hb-6],[D-6,0]]) translate([6,b[0],b[1]]) bar_part();
  }
  color("lightblue") {
    multmatrix(M_side) net_side();
    translate([W,0,0]) mirror([1,0,0]) multmatrix(M_side) net_side();
    multmatrix(M_back) net_back();
    multmatrix(M_top)  net_top();
  }
}

// ---------------- IMPRESSAO ----------------
module print_frame() {
  side_print();
  translate([D+10,0,0]) side_print();
  for (i=[0:2]) translate([0, H+10+i*10, 0]) bar_part();
}
module print_net() {
  translate([0,0,nt/2]) net_back();
  translate([0, Hb+10, nt/2]) rotate([0,0,0]) net_top();
  for (i=[0:1]) translate([i*(D+4)+W+10, 0, 0]) translate([-5,0,nt/2]) net_side();
}

if (part=="assembled") assembled();
else if (part=="print_frame") print_frame();
else if (part=="print_net") print_net();
else { print_frame(); translate([0,H+60,0]) print_net(); }
