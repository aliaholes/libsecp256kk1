\\ The published curve, read from ../params (the same files verify.py checks). y^2 = x^3 + 67 over F_p.
p = eval(Str("0x", readstr("../params/p.hex")[1]));
n = eval(Str("0x", readstr("../params/n.hex")[1]));
E = ellinit([0, 67], p);
g = extern("python3 -I h.py G ../params/curve.json"); G = [Mod(g[1], p), Mod(g[2], p)];
if (!ellisoncurve(E, G), error("G is not on the curve"));
