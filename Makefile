# Commandes du projet
GODOT = sh outils/godot.sh
.PHONY: check rapide test robot photos dessins sons jouer web ios simulateur android

check:      ## tout vérifier (obligatoire avant de garder un changement)
	@sh outils/verifie.sh
rapide:     ## traductions, compilation et tests unitaires
	@RAPIDE=1 sh outils/verifie.sh
test:       ## tests unitaires seuls
	@$(GODOT) 120 --headless --path . -s addons/gut/gut_cmdln.gd
robot:      ## simuler 1 000 vies et écrire rapports/robot.md
	@$(GODOT) 200 --headless --path . -s tests/robot.gd -- 1000
photos:     ## captures des écrans : make photos L=he
	@sh outils/photos.sh rapports/photos $(or $(L),fr)
dessins:    ## redessiner toutes les images
	@node outils/pixel/dessine.js && node outils/pixel/icone.js
sons:       ## refabriquer les sons
	@node outils/sons.js
jouer:      ## lancer le jeu sur ce Mac
	@/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 450x900
web:        ## fabriquer la version web dans build/web
	@sh outils/exporte.sh web
ios:        ## fabriquer le projet Xcode et le compiler (sans signature)
	@sh outils/exporte.sh ios
simulateur: ## après « make ios » : app pour le simulateur iPhone (essai local)
	@sh outils/simulateur.sh
android:    ## fabriquer build/android/etsly.apk (signé pour essai)
	@sh outils/exporte.sh android
