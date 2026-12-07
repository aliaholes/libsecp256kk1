JOB = "keygen"; read("params.gp"); read("common.gp");
t = getwalltime(); Q = ellmul(E, G, d); s = secs(t);
save("Q.gp", Str("Q = [Mod(", lift(Q[1]), ", p), Mod(", lift(Q[2]), ", p)];"));
res("res_keygen.txt", Str("ec_keygen secs=", s, " on_curve=", ellisoncurve(E, Q)));
quit;
