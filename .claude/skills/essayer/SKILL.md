---
name: essayer
description: Lance Etsly pour de vrai (Mac, web, émulateur Android, simulateur ou vrai téléphone) et regarde le résultat. À utiliser après un changement de project.godot, d'export, de tactile, d'affichage ou de son, ou quand Shai veut voir le jeu.
---
« Ça compile » ne prouve rien : un écran rose et un bouton retour cassé n'ont été vus qu'en lançant l'app.

| Où | Comment |
|---|---|
| Mac | `make jouer` |
| Captures | `make photos L=fr`, `L=en`, `L=he`, puis les regarder |
| Web | `make web`, puis `python3 outils/serveur.py` : http://localhost:8090 |
| Téléphone, même Wi-Fi | `python3 outils/serveur.py --telephone` : adresse HTTPS, accepter l'avertissement |
| Android | `make android`, puis `sh outils/android_essai.sh [appareil]` |
| Vrai iPhone | `make ios`, brancher l'iPhone, ouvrir `build/ios/etsly.xcodeproj`, choisir l'iPhone, bouton Lancer |
| iPhone simulé | `make ios && make simulateur`, puis `xcrun simctl install booted build/simulateur/etsly.app` |

Pièges :
- Godot arrête `adb` après un export : `adb start-server`, puis attendre l'appareil. Vérifier que l'installation a réussi avant de toucher l'écran.
- Le simulateur iPhone n'est pas un iPhone : fluidité et son restent à tester sur un vrai.

À essayer à chaque fois : nouvelle partie, pseudo au clavier, une journée, fermer et rouvrir (la partie est là), bouton retour, hébreu.
Dire sur quel appareil exact, et ce qui n'a pas été essayé. N'utiliser que son propre émulateur et l'éteindre ensuite.
