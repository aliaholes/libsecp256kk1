JOB = "micro"; read("params.gp"); read("common.gp"); setrand(7004);
a = Mod(random(p), p); b = Mod(random(p), p); na = random(n); nb = random(n);
N = 200; t = getwalltime(); c = a; for (i = 1, N, c = c * b); fm = secs(t) / N;
t = getwalltime(); c = na; for (i = 1, N, c = c * nb % n); sm = secs(t) / N;
M = 5; t = getwalltime(); for (i = 1, M, c = 1 / (a + i)); fi = secs(t) / M;
P1 = random(E); P2 = random(E);
t = getwalltime(); for (i = 1, M, P3 = elladd(E, P1, P2)); pa = secs(t) / M;
t = getwalltime(); for (i = 1, M, P3 = elladd(E, P1, P1)); pd = secs(t) / M;
t = getwalltime(); z = sqrt(P1[2]^2); fq = secs(t);
t = getwalltime(); hh = Hn("m", [MSG]); hs = secs(t);
res("res_micro.txt", Str("field_mul secs=", fm, "\nscalar_mul secs=", sm, "\nfield_inverse secs=", fi, "\npoint_add secs=", pa, \
  "\npoint_double secs=", pd, "\nfield_sqrt secs=", fq, "\nhash_to_scalar secs=", hs, "\nloops N=", N, " M=", M));
quit;
