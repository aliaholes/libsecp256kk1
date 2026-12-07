# bench

The scripts behind the README's benchmark table. Plain PARI/GP (tested on 2.15.4) plus Python 3 for SHAKE256 (`h.py`, stdlib only).
They read the published curve from `../params/`.

```
cd bench
gp -q -D parisizemax=2147483648 micro.gp        # field / scalar / point ops, minutes (one square root takes ~10 min)
gp -q -D parisizemax=2147483648 keygen.gp       # ~2 h, writes Q.gp
gp -q -D parisizemax=2147483648 ecdsa_sign.gp   # ~2 h per attempt, writes sig.gp
gp -q -D parisizemax=2147483648 ecdsa_verify.gp # needs Q.gp + sig.gp, ~4 h
gp -q -D parisizemax=2147483648 schnorr_sign.gp # needs Q.gp, ~2 h, writes ssig.gp
gp -q -D parisizemax=2147483648 schnorr_verify.gp # needs Q.gp + ssig.gp, ~4 h
gp -q -D parisizemax=2147483648 ecdh.gp         # ~2 h
```

Each job appends its time to `res_<job>.txt`. They can run side by side. The secret key comes from a fixed seed
(`setrand(20261206)` in `common.gp`): it is a throwaway on a curve nobody should use.

Textbook forms: ECDSA (s = (h + r d) / k mod n; a signature whose s shares a factor with n is thrown away and re-signed, because n is
not prime), Schnorr (R = kG, e = H(Rx, Px, m), s = k + e d), ECDH (x of d * peer, hashed). H = SHAKE256 over `tag:` plus the values as
hex, |n| + 16 bytes reduced mod n.
