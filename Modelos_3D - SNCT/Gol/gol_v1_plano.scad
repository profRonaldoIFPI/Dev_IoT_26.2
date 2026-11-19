// Miniatura de gol de futebol - trave 150 x 100 mm
// Rede em 3 pecas com encaixe rabo-de-andorinha, impressas deitadas.
// part: "layout" (tudo para impressao), "assembled" (montado), "frame", "net1", "net2", "net3"
part = "layout";

W = 150;  H = 100;      // trave (mm)
bar = 6;                // largura das barras no plano
dep = 8;                // espessura (profundidade) da trave
pk  = 3;                // profundidade do rebaixo da rede (face traseira)
edge = 3;               // borda do rebaixo
tol = 0.3;              // folga rede/rebaixo
clr = 0.15;             // folga dos encaixes

nt  = 2.5;              // espessura da rede
nW  = W - 2*edge - tol; // largura total da rede
nH  = H - 2*edge - tol;
pw  = nW/3;             // largura de cada peca
cord = 1.6; pitch = 6;  // malha
rim = 3; sockBar = 8;   // borda e barra do lado do encaixe
tz  = [nH*0.25, nH*0.75]; // posicao dos encaixes
tl = 4; tn = 6; th = 9;   // comprimento, pescoco, cabeca do rabo

module dovetail(c=0) { // perfil no plano XZ, base em x=0, projeta para +x
  polygon([[-0.01,-(tn/2+c)],[0,-(tn/2+c)],[tl+c,-(th/2+c)],[tl+c,(th/2+c)],[0,(tn/2+c)],[-0.01,(tn/2+c)]]);
}
module d2(c=0,z=0){ translate([0,z]) dovetail(c); }

// Pecas: 2D em (x,z), extrusao em y (espessura)
module net2d(i) {
  L = (i==0) ? rim : sockBar;
  difference() {
    union() {
      difference() {
        square([pw, nH]);
        translate([L,rim]) square([pw-L-rim, nH-2*rim]);
      }
      intersection() { // malha diagonal
        translate([L,rim]) square([pw-L-rim, nH-2*rim]);
        for (k=[-40:40]) {
          translate([k*pitch,0]) rotate(45) translate([-cord/2,-200]) square([cord,400]);
          translate([k*pitch,0]) rotate(-45) translate([-cord/2,-200]) square([cord,400]);
        }
      }
      if (i<2) for (z=tz) translate([pw,0]) d2(0,z);   // rabos
    }
    if (i>0) for (z=tz) d2(clr,z);                        // encaixes
  }
}
module net(i) { rotate([90,0,0]) translate([0,0,-nt]) linear_extrude(nt) net2d(i); }

module frame() {
  difference() {
    cube([W, dep, H]);
    translate([bar,-1,bar]) cube([W-2*bar, dep+2, H-2*bar]);       // abertura
    translate([edge,dep-pk,edge]) cube([W-2*edge, pk+1, H-2*edge]); // rebaixo traseiro
  }
}

// montagem: rede encaixada no rebaixo (face traseira = y=dep)
module assembled() {
  frame();
  translate([edge+tol/2, dep, edge+tol/2]) for (i=[0:2]) translate([i*pw,0,0]) net(i);
}

if (part=="frame") frame();
else if (part=="net1") net(0);
else if (part=="net2") net(1);
else if (part=="net3") net(2);
else if (part=="assembled") assembled();
else { // layout para impressao (todas deitadas, face plana na mesa)
  translate([0,H,0]) rotate([90,0,0]) frame();   // deitada: dep vira altura Z
  for (i=[0:2]) translate([i*(pw+8), H+15+nH, 0]) rotate([90,0,0]) translate([0,0,0]) net(i);
}
