"""Fabrique trad/ui.csv à partir de trad/ui.src (français | anglais | hébreu)."""
import csv
lignes = [l.rstrip("\n").split("|") for l in open("trad/ui.src", encoding="utf-8") if l.strip()]
vus = set()
for l in lignes:
    assert len(l) == 3, l
    assert l[0] not in vus, "doublon : " + l[0]
    vus.add(l[0])
    for t in l[1:]:
        for m in ("%d", "%s"):
            assert t.count(m) == l[0].count(m), ("nombres de %s différents" % m, l)
with open("trad/ui.csv", "w", encoding="utf-8", newline="") as f:
    w = csv.writer(f, quoting=csv.QUOTE_ALL, lineterminator="\n")
    w.writerow(["keys", "en", "he"])
    w.writerows(lignes)
print(len(lignes), "textes")
