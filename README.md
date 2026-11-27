# qgis-pag-plugin
Plugin QGIS pour la gestion des PAG du Ministère de l'Intérieur du Grand-Duché de Luxembourg

## Installation

Version 2.0.0, pour **QGIS 4.2 ou plus récent**.

1. Construire le zip d'installation (voir [Compilation](#compilation)).
2. Dans QGIS : *Extensions > Installer/Gérer les extensions > Installer depuis un ZIP*, choisir le zip construit, puis *Installer l'extension*.
3. Dans l'onglet *Installées*, vérifier que les extensions **Geometry Checker** et **Topology Checker**, fournies avec QGIS, sont activées : le plugin en a besoin.

## Compilation

Le script `package.bat` construit le zip d'installation à partir des fichiers du
dossier, avec la version indiquée dans `metadata.txt`. Depuis la racine du
dossier, par double-clic ou en ligne de commande :

```
.\package.bat
```

Le zip est créé dans `dist\PagLuxembourg-<version>.zip` (le dossier `dist` est
ignoré par Git) ; un zip existant de la même version est remplacé. Il contient
un seul dossier `PagLuxembourg/`, sans les fichiers de développement.

Le zip proposé par GitHub (*Code > Download ZIP*) ne s'installe pas tel quel
dans QGIS : l'extraire, puis lancer `package.bat` dans le dossier extrait.

### Contraintes

Le script ne fonctionne que sous Windows 10 ou 11 : il utilise PowerShell,
`robocopy.exe` et `tar.exe`, fournis avec le système.

### Nouvelle version

1. Mettre à jour `version=` dans `metadata.txt`.
2. Lancer `package.bat`.
3. Tester le zip dans un profil QGIS de test : le plugin doit se charger et
   afficher la bonne version.

### Fichiers

| Fichier | Rôle |
|---|---|
| `package.bat` | Lanceur, utilisable par double-clic : appelle `package.ps1`. |
| `package.ps1` | Copie les fichiers, crée le zip et affiche les erreurs. |
| `package.config.json` | Réglages. C'est le seul fichier à modifier pour changer le contenu ou l'emplacement du zip. |

### Réglages (`package.config.json`)

| Clé | Rôle |
|---|---|
| `nomDossierPlugin` | Dossier racine du zip, et début du nom du zip (sans point : Python ne pourrait pas l'importer). |
| `dossierSortie` | Dossier où est créé le zip, exclu automatiquement de la copie. |
| `exclusions.dossiers` | Dossiers (et leur contenu) exclus du zip. |
| `exclusions.fichiers` | Fichiers exclus du zip. |

Tout fichier non exclu part dans le zip, donc un nouveau fichier de
développement doit être ajouté à `exclusions`. Dans les deux listes, un nom
sans `/` (ex. `__pycache__`, `*.pyc`, `pylintrc`) est exclu à tous les niveaux
du plugin, et un chemin avec `/` (ex. `help/source`) ne vise que cet élément.
Il faut donc éviter de créer dans le plugin un fichier ou un dossier qui porte
le même nom qu'une exclusion sans `/` : il serait retiré du zip sans
avertissement.

Après un changement de `dossierSortie`, supprimer l'ancien dossier de sortie,
qui partirait sinon dans le zip, et mettre à jour `.gitignore`.

### Fonctionnement

1. `package.ps1` lit `package.config.json` et la version dans `metadata.txt`.
2. Il copie le dossier dans un dossier temporaire
   (`%TEMP%\pag_package_NNNN\PagLuxembourg`), sans les fichiers exclus.
3. Il zippe cette copie, place le zip dans le dossier de sortie (`dist\` par
   défaut), puis supprime le dossier temporaire.

Si le message `impossible d'ecrire ...` s'affiche, fermer le zip de `dist\`
ouvert dans un autre programme, puis relancer : l'ancien zip reste intact.

## Documentation

[Aide utilisateur du plugin PAG Luxembourg](https://rawcdn.githack.com/Geoportail-Luxembourg/qgis-pag-plugin/d8acd21551f2b6f0a3e4f8c203c2cffca0c3dd3a/help/user/index.html)
