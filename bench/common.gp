\\ Shared by every bench job. Hash = SHAKE256 (h.py), digest |n| + 16 bytes reduced mod n.
NB = (#binary(n) + 7) \ 8 + 16;
tofile(f, x) = my(h = fileopen(f, "w")); filewrite(h, if (type(x) == "t_STR", x, Strprintf("%x", x))); fileclose(h);
Hn(tag, L) = my(fs = vector(#L, i, Str("tmp_", JOB, "_", i, ".txt"))); for (i = 1, #L, tofile(fs[i], L[i])); \
  extern(Str("python3 -I h.py H ", NB, " ", tag, " ", strjoin(fs, " "))) % n;
MSG = "Kurt + Alia = Qualia";
X(P) = lift(P[1]);
\\ n is not prime (7^2 * 19 * 17419 * 49459 * C), so a random scalar must be checked for a common factor with n.
unitrand() = my(k = 0); while (gcd(k, n) != 1, k = random(n - 1) + 1); k;
setrand(20261206); d = unitrand();   \\ the bench's secret key: throwaway, deterministic, on a curve nobody should use
secs(t) = (getwalltime() - t) / 1000.;
save(f, s) = my(h = fileopen(Str(f, ".tmp"), "w")); filewrite(h, s); fileclose(h); system(Str("mv ", f, ".tmp ", f));
res(f, s) = my(h = fileopen(f, "a")); filewrite(h, s); fileclose(h);
