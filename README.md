# Calibration thermique d’une caméra FLIR avec MATLAB et PySpin

Ce projet relie la température mesurée au thermomètre au niveau de gris moyen d’une zone de la plaque observée. MATLAB pilote la série d’acquisitions. Avant la première image, il lance le script Python qui désactive la correction automatique de non-uniformité (NUC).

## Pourquoi régler le NUC avant la mesure ?

Les pixels du capteur infrarouge répondent légèrement différemment à un même signal. Le NUC compense une partie de ces écarts. Si la caméra déclenche une correction entre deux acquisitions, le niveau de gris d’une même zone peut changer et perturber la calibration. Désactiver le déclenchement automatique évite cette source de variation, au prix de défauts fixes potentiellement plus visibles.

## Préparer l’acquisition

1. Connecter une seule caméra FLIR compatible GigE Vision. Fermer les applications qui l’utilisent. Le code Python choisit la première caméra détectée et le code MATLAB attend une seule adresse IP.
2. Installer le SDK Spinnaker et son interface Python PySpin dans un environnement Python compatible avec MATLAB. Vérifier que MATLAB dispose de la prise en charge GigE Vision et des fonctions de sélection de région de l’Image Processing Toolbox.
3. Dans `sensor_flir.m`, adapter le chemin Windows passé à `pyenv` pour désigner l’exécutable Python de cet environnement. Placer les deux scripts dans le dossier courant de MATLAB.
4. **Dans la version fournie**, remplacer `imwrite(I,` par `imwrite(IR,` avant de lancer la série. La variable contenant l’image s’appelle `IR`. Avec `I`, MATLAB s’arrête à la première sauvegarde.

## Réaliser les dix mesures

Dans MATLAB, exécuter `sensor_flir`. Le script ferme la session Python précédente, configure Python en mode `OutOfProcess` et exécute `Deactivate.py`. PySpin initialise la caméra, lit le nœud GenICam `NUCMode` et sélectionne l’entrée `Off` si la valeur courante est différente de zéro. Il désinitialise ensuite la caméra et vide la liste des périphériques. L’appel explicite à `ReleaseInstance()` est commenté dans cette version.

Le test suppose que la valeur entière zéro correspond à `Off`. Vérifier cette correspondance sur le modèle utilisé, ainsi que la présence du nœud et son accès en écriture. Le script suppose que la caméra conserve ce réglage entre sa fermeture par PySpin et son ouverture par MATLAB.

MATLAB ouvre ensuite la caméra en `Mono16`. Pour chaque température de référence :

1. Saisir la température lue au thermomètre, en °C. MATLAB capture alors une image.
2. Tracer un rectangle sur la plaque dans l’image affichée. Pour comparer les mesures, sélectionner la même zone physique à chaque température.
3. MATLAB calcule la moyenne des valeurs de pixels dans le rectangle, l’affiche et l’associe à la température saisie. Après la correction de sauvegarde indiquée ci-dessus, il écrit l’image complète sous le nom `calib_T<température>.png`. Deux saisies identiques utilisent le même nom de fichier.

## Lire la courbe

Le graphique place le niveau de gris moyen **G** en abscisse et la température de référence **T** en ordonnée. Les points représentent les dix mesures. La droite rouge en tirets correspond à l’ajustement par moindres carrés **T = a × G + b**. MATLAB conserve la pente dans `p(1)` et l’ordonnée à l’origine dans `p(2)`. Les mesures restent dans les vecteurs `grayLevel` et `temperature` de l’espace de travail.

La description du NUC et du passage de PySpin à MATLAB s’appuie sur *Rôle de Deactivate.py dans l’acquisition FLIR* (16 août 2026, sections 1 à 4.1).
