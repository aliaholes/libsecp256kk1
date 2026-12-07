JOB = "ecdh"; read("params.gp"); read("common.gp"); setrand(7003);
P2 = random(E);   \\ the peer's public key (not timed)
t = getwalltime(); oc = ellisoncurve(E, P2); S = ellmul(E, P2, d); sx = Hn("ecdh", [X(S)]); s = secs(t);
res("res_ecdh.txt", Str("ecdh secs=", s, " peer_valid=", oc));
quit;
