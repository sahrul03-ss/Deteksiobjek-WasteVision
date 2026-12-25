from pathlib import Path
from collections import Counter

names = ['BIODEGRADABLE', 'CARDBOARD', 'GLASS', 'METAL', 'PAPER', 'PLASTIC']
base = Path(r"D:\Deteksiobjek\dataset\final\labels")

hasil = {}
for s in ("train", "val", "test"):
    c = Counter()
    for f in (base / s).glob("*.txt"):
        for ln in f.read_text().splitlines():
            if ln.strip():
                c[int(ln.split()[0])] += 1
    hasil[s] = c

print(f"{'Kelas':<15}{'Latih':>8}{'Validasi':>10}{'Uji':>8}{'Total':>8}")
tot = [0, 0, 0, 0]
for i, n in enumerate(names):
    a, b, t = hasil["train"][i], hasil["val"][i], hasil["test"][i]
    print(f"{n:<15}{a:>8}{b:>10}{t:>8}{a+b+t:>8}")
    tot[0] += a; tot[1] += b; tot[2] += t; tot[3] += a + b + t
print(f"{'Total':<15}{tot[0]:>8}{tot[1]:>10}{tot[2]:>8}{tot[3]:>8}")