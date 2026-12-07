JOB = "ssign"; read("params.gp"); read("common.gp"); read("Q.gp"); setrand(7002);
t = getwalltime(); k = unitrand(); R = ellmul(E, G, k); e = Hn("bip", [X(R), X(Q), MSG]); ss = (k + e * d) % n; s = secs(t);
save("ssig.gp", Str("Rx = ", X(R), "; ss = ", ss, ";"));
res("res_schnorrsig_sign.txt", Str("schnorrsig_sign secs=", s));
quit;
