#!/usr/bin/env python3
"""verify.py: check libsecp256kk1's parameters with nothing but the Python standard library.

    python3 verify.py            rebuild p from its index, check the files, re-derive G (seconds)
    python3 verify.py --prime    also check the primality certificate for p (one 262,144-bit modular exponentiation: slow)

If gmpy2 happens to be installed it is used for the big exponentiation (much faster); otherwise plain pow() does it.
"""
import hashlib
import json
import math
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
M = 262144          # p < 2^M
INDEX = 46473       # p is the first prime in the list, at this index


def rebuild():
    """List every valid v largest-first and return (k, t, v, p) for entry INDEX."""
    k = int(M / (3 * math.log2(3))) - 2
    while not 3 ** (3 * k) > 2 ** M:          # strict rule: the smallest k with 3^(3k) > 2^M
        k += 1
    T = 3 ** k
    t = 1 + 2 * T
    allowed8 = (1, 7) if t % 8 in (3, 5) else (3, 5)
    vlim = math.isqrt((4 * 2 ** M - t * t) // 3)
    while (t * t + 3 * vlim * vlim) // 4 >= 2 ** M:
        vlim -= 1
    q = vlim // T
    q0, T8, idx = q, T % 8, -1
    while True:                                # v = q*T + 1 then q*T - 1, q going down
        for s in (1, -1):
            if q == q0 and q * T + s > vlim:
                continue
            if ((q & 7) * T8 + s) % 8 in allowed8:
                idx += 1
                if idx == INDEX:
                    v = q * T + s
                    return k, t, v, (t * t + 3 * v * v) // 4
        q -= 1


def hexfile(name):
    return int(open(os.path.join(HERE, "params", name)).read().strip(), 16)


def powmod(a, e, m):
    try:
        import gmpy2
        return int(gmpy2.powmod(a, e, m))
    except ImportError:
        return pow(a, e, m)


def check(label, ok):
    print(("PASS " if ok else "FAIL ") + label)
    if not ok:
        sys.exit(1)


def main():
    curve = json.load(open(os.path.join(HERE, "params", "curve.json")))
    k, t, v, p = rebuild()
    check(f"k = {k} (t = 1 + 2*3^{k})", k == curve["k"])
    check("p rebuilt from index 46473 matches params/p.hex", p == hexfile("p.hex"))
    check("p has 262,144 bits", p.bit_length() == M)
    check("v matches params/v.hex", v == hexfile("v.hex"))
    n = p + 1 - t
    check("n = p + 1 - t matches params/n.hex", n == hexfile("n.hex"))
    check("sha256(p as lowercase hex) matches curve.json",
          hashlib.sha256(format(p, "x").encode()).hexdigest() == curve["p_sha256_hex"])
    check("p = 1 mod 3 (so j = 0 curves have CM twists) and p = 3 mod 4", p % 3 == 1 and p % 4 == 3)
    small = 1
    for f, e in curve["n_small_factors"]:
        small *= f ** e
    check("n's listed small factors divide n", n % small == 0)
    if hasattr(sys, "set_int_max_str_digits"):
        sys.set_int_max_str_digits(0)
    check("params/p.dec is the same p", int(open(os.path.join(HERE, "params", "p.dec")).read().strip()) == p)
    b, gx, gy = int(curve["b"]), int(curve["Gx"], 16), int(curve["Gy"], 16)
    ctr = curve["generator_counter"]
    x = int.from_bytes(hashlib.shake_256((curve["generator_seed"] + str(ctr)).encode()).digest(M // 8 + 16), "big") % p
    check(f"Gx = SHAKE256(\"{curve['generator_seed']}{ctr}\") mod p", x == gx)
    check("Gy is even and below p", gy % 2 == 0 and 0 < gy < p)
    if ctr != 0:
        print(f"note: counters 0..{ctr - 1} are claimed to give non-squares; that needs one big exponentiation each (not checked)")
    check("G is on y^2 = x^3 + b", (gy * gy - gx ** 3 - b) % p == 0)
    if "--prime" in sys.argv:
        cert = json.load(open(os.path.join(HERE, "cert", "p-bls.json")))
        F, w = 3 ** cert["e"], cert["w"]
        check("F = 3^e divides p - 1 and F^3 > p", (p - 1) % F == 0 and F ** 3 > p)
        print(f"computing {w}^((p-1)/3) mod p, a {M}-bit exponent; this takes a while...", flush=True)
        t0 = time.time()
        c = powmod(w, (p - 1) // 3, p)
        print(f"  done in {time.time() - t0:.0f} s")
        check("c != 1 and c^3 = 1 mod p", c != 1 and pow(c, 3, p) == 1)
        check("gcd(c - 1, p) = 1", math.gcd(c - 1, p) == 1)
        c2, c1 = divmod((p - 1) // F, F)
        d = c1 * c1 - 4 * c2
        check("c1^2 - 4*c2 is not a perfect square", d < 0 or math.isqrt(d) ** 2 != d)
        print("p is PRIME (Brillhart-Lehmer-Selfridge 1975, the F >= N^(1/3) theorem, one witness).")
    else:
        print("(run with --prime to check the primality certificate too)")


if __name__ == "__main__":
    main()
