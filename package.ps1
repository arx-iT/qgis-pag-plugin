# package.ps1 - construit le zip d'installation du plugin, lance par package.bat.
# Mode d'emploi et reglages : README.md, section Compilation.

# --- Variables ------------------------------------------------------------
$DossierPlugin   = $PSScriptRoot
$FichierConfig   = Join-Path $DossierPlugin 'package.config.json'
$FichierMetadata = Join-Path $DossierPlugin 'metadata.txt'
# tar de Windows appele explicitement : un tar GNU (Git, MSYS) ne sait pas faire de zip.
$Tar             = Join-Path $env:SystemRoot 'System32\tar.exe'
$DossierTemp     = Join-Path $env:TEMP ('pag_package_' + [guid]::NewGuid().ToString('N').Substring(0, 8))

$ErrorActionPreference = 'Stop'

# Renvoie les exclusions de package.config.json pour robocopy :
#  - entree sans / : nom exclu a tous les niveaux (ex. __pycache__, *.pyc) ;
#  - entree avec / ou \ : chemin relatif au plugin, converti en chemin complet ;
#    un avertissement s'affiche s'il n'existe pas (faute de frappe, element renomme).
function Get-Exclusions($valeurs) {
    foreach ($v in @($valeurs)) {
        if (-not $v) { continue }
        if ($v -notmatch '[/\\]') { $v; continue }
        $Chemin = Join-Path $DossierPlugin ($v -replace '/', '\')
        if (-not (Test-Path -LiteralPath $Chemin)) { Write-Host "Attention : exclusion introuvable : $v" -ForegroundColor Yellow }
        $Chemin
    }
}

$CodeRetour = 1
try {
    # -- 1. Lecture des reglages et de la version
    try { $Config = Get-Content -LiteralPath $FichierConfig -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { throw "package.config.json n'est pas un JSON valide." }
    $NomPlugin     = $Config.nomDossierPlugin
    $DossierSortie = Join-Path $DossierPlugin ($Config.dossierSortie -replace '/', '\')

    $LigneVersion = Select-String -LiteralPath $FichierMetadata -Pattern '^version=' | Select-Object -First 1
    if (-not $LigneVersion) { throw "version= introuvable dans metadata.txt." }
    $Version = ($LigneVersion.Line -split '=', 2)[1].Trim()
    $Zip     = Join-Path $DossierSortie "$NomPlugin-$Version.zip"

    # -- 2. Copie du plugin dans un dossier temporaire, sans les fichiers exclus
    Write-Host "Copie des fichiers du plugin (version $Version)..."
    $Copie          = Join-Path $DossierTemp $NomPlugin
    $DossiersExclus = @(Get-Exclusions $Config.exclusions.dossiers) + $DossierSortie
    $FichiersExclus = @(Get-Exclusions $Config.exclusions.fichiers)
    $OptionsRobocopy = @(
        '/E'                                    # sous-dossiers compris
        '/R:1', '/W:1'                          # fichier verrouille : echec au lieu de bloquer
        '/NFL', '/NDL', '/NJH', '/NJS', '/NP'   # n'affiche que les erreurs
    )
    & robocopy.exe $DossierPlugin $Copie $OptionsRobocopy /XD $DossiersExclus /XF $FichiersExclus
    if ($LASTEXITCODE -ge 8) { throw "echec de la copie des fichiers, voir le message ci-dessus." }
    $NombreFichiers = @(Get-ChildItem -LiteralPath $Copie -Recurse -File -Force).Count

    # -- 3. Zip, puis remplacement de celui de la meme version
    $ZipTemp = Join-Path $DossierTemp 'plugin.zip'
    & $Tar -a -c -f $ZipTemp -C $DossierTemp $NomPlugin
    if ($LASTEXITCODE -ne 0) { throw "echec de la creation du zip." }
    New-Item -ItemType Directory -Force -Path $DossierSortie | Out-Null
    try {
        Move-Item -LiteralPath $ZipTemp -Destination $Zip -Force
    } catch {
        throw "impossible d'ecrire `"$Zip`", fichier ouvert ailleurs ?"
    }
    Write-Host "Zip pret : `"$Zip`" ($NombreFichiers fichiers)"
    $CodeRetour = 0
} catch {
    Write-Host "ERREUR : $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if (Test-Path -LiteralPath $DossierTemp) { Remove-Item -LiteralPath $DossierTemp -Recurse -Force -ErrorAction SilentlyContinue }
}
exit $CodeRetour
