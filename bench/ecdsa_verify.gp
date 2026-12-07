JOB = "everify"; read("params.gp"); read("common.gp"); read("Q.gp"); read("sig.gp");
t = getwalltime(); oc = ellisoncurve(E, Q); h = Hn("m", [MSG]); w = lift(Mod(sg, n)^-1); u1 = h * w % n; u2 = r * w % n;
V = elladd(E, ellmul(E, G, u1), ellmul(E, Q, u2)); ok = if (V == [0], 0, oc && X(V) % n == r); s = secs(t);
res("res_ecdsa_verify.txt", Str("ecdsa_verify secs=", s, " valid=", ok));
quit;
