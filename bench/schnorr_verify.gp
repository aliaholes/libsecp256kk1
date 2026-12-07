JOB = "sverify"; read("params.gp"); read("common.gp"); read("Q.gp"); read("ssig.gp");
t = getwalltime(); e = Hn("bip", [Rx, X(Q), MSG]);
V = elladd(E, ellmul(E, G, ss), ellneg(E, ellmul(E, Q, e))); ok = if (V == [0], 0, X(V) == Rx); s = secs(t);
res("res_schnorrsig_verify.txt", Str("schnorrsig_verify secs=", s, " valid=", ok));
quit;
