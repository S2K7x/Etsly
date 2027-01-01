"""Petit serveur local pour tester build/web.
  python3 outils/serveur.py [port]        sur ce Mac
  python3 outils/serveur.py --telephone   sur un téléphone du même Wi-Fi

Godot refuse de démarrer sans HTTPS ailleurs que sur ce Mac. Pour le téléphone, on fabrique donc un
certificat local : le navigateur affiche un avertissement la première fois, c'est normal.
"""
import functools, http.server, os, socket, ssl, subprocess, sys

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(ICI, "..", "build", "web")
telephone = "--telephone" in sys.argv
port = int(next((a for a in sys.argv[1:] if a.isdigit()), 8443 if telephone else 8090))


class S(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


def ip_locale():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("192.0.2.1", 9))  # aucune donnée n'est envoyée : sert à connaître l'adresse du Mac
        return s.getsockname()[0]
    except OSError:
        sys.exit("Pas de réseau : connecte le Mac au Wi-Fi.")
    finally:
        s.close()


if not os.path.exists(os.path.join(DOSSIER, "index.html")):
    sys.exit("Version web absente : lance d'abord « make web ».")
serveur = http.server.ThreadingHTTPServer(("0.0.0.0" if telephone else "127.0.0.1", port), functools.partial(S, directory=DOSSIER))
if telephone:
    ip = ip_locale()
    cle, cert = (os.path.join(ICI, "..", "build", n) for n in ("local.key", "local.crt"))
    os.umask(0o077)
    subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "30", "-subj", "/CN=Etsly (test local)",
                    "-addext", f"subjectAltName=IP:{ip}", "-keyout", cle, "-out", cert], check=True, capture_output=True)
    c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    c.load_cert_chain(cert, cle)
    serveur.socket = c.wrap_socket(serveur.socket, server_side=True, do_handshake_on_connect=False)
    print(f"Sur le téléphone (même Wi-Fi) : https://{ip}:{port}\nAccepte l'avertissement. Ctrl+C ici pour arrêter.", flush=True)
try:
    serveur.serve_forever()
except KeyboardInterrupt:
    pass
