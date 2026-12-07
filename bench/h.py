#!/usr/bin/env python3
"""Helper the PARI/GP bench scripts call through extern() (stdlib only).

  h.py G <curve.json>                      -> prints "[0xGx, 0xGy]" (the published generator)
  h.py H <nbytes> <tag> <file> [file ...]  -> prints "0x" + SHAKE256(tag ":" file1 ":" file2 ...).hexdigest(nbytes)

Each file holds one value as lowercase hex (or the message text). The bench reduces the digest mod n."""
import hashlib
import json
import sys

if sys.argv[1] == "G":
    d = json.load(open(sys.argv[2]))
    print("[0x%s, 0x%s]" % (d["Gx"], d["Gy"]))
elif sys.argv[1] == "H":
    nbytes, tag, files = int(sys.argv[2]), sys.argv[3], sys.argv[4:]
    data = tag.encode() + b":" + b":".join(open(f, "rb").read().strip() for f in files)
    print("0x" + hashlib.shake_256(data).hexdigest(nbytes))
else:
    sys.exit("usage: h.py G <curve.json> | h.py H <nbytes> <tag> <file>...")
