JOB = "esign"; read("params.gp"); read("common.gp"); setrand(7001);
\\ ECDSA wants a prime group order. Ours isn't, so a signature whose s shares a factor with n cannot be verified: throw it away, sign again.
a = 0; tot = 0;
while (1, a++; t = getwalltime(); k = unitrand(); R = ellmul(E, G, k); r = X(R) % n; h = Hn("m", [MSG]); \
  sg = (h + r * d) * lift(Mod(k, n)^-1) % n; dt = secs(t); tot += dt; \
  if (r != 0 && gcd(sg, n) == 1, break); \
  res("res_ecdsa_sign.txt", Str("attempt ", a, " thrown away: gcd(s, n) = ", gcd(sg, n), " secs=", dt)));
save("sig.gp", Str("r = ", r, "; sg = ", sg, ";"));
res("res_ecdsa_sign.txt", Str("ecdsa_sign secs=", dt, " attempts=", a, " total_secs=", tot));
quit;
