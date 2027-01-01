"""marque_simulateur.py entree.a sortie.a : copie une bibliothèque iPhone arm64 en la marquant « simulateur ».

Godot 4.7.2 ne fournit le simulateur qu'en x86_64, refusé par iOS 26. Pour un essai local seulement, jamais à publier.
"""
import struct
import sys

src, dst = sys.argv[1:]
b = bytearray(open(src, "rb").read())
assert b[:8] == b"!<arch>\n", "pas une bibliothèque"
p, n = 8, 0
while p + 60 <= len(b):
    nom, taille = b[p : p + 16], int(b[p + 48 : p + 58])
    d = p + 60 + (int(nom[3:]) if nom.startswith(b"#1/") else 0)
    if b[d : d + 4] == b"\xcf\xfa\xed\xfe":  # Mach-O 64 bits
        q = d + 32
        for _ in range(struct.unpack_from("<I", b, d + 16)[0]):
            commande, longueur = struct.unpack_from("<II", b, q)
            if commande == 0x32 and struct.unpack_from("<I", b, q + 8)[0] == 2:  # LC_BUILD_VERSION, iOS
                struct.pack_into("<I", b, q + 8, 7)  # simulateur iOS
                n += 1
            q += longueur
    p += 60 + taille + (taille & 1)
open(dst, "wb").write(b)
print(n, "objets marqués")
