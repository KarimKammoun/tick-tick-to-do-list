# Obtenir les binaires installables (APK + Windows)

Les deux binaires sont produits à chaque `Push` (workflow **Build**) sous forme
d'**artifacts** :

- `taskflow-android-apk` (25 Mo) → `taskflow-*.apk`
- `taskflow-windows-x64` (12 Mo) → `taskflow-windows-x64-*.zip`

Ces artifacts ont deux défauts : GitHub les supprime au bout de 30 jours et il
faut être connecté pour les télécharger. Le job `release` les transforme en
**release GitHub permanente**, avec un lien direct.

Ce job est déjà écrit et validé (il a produit les deux binaires) : il attend
seulement d'être actif dans `.github/workflows/main.yml`.

---

## Étape 1 — activer le job de release (une seule fois)

Le job se trouve à la fin de `docs/ci/build.yml`, à partir du commentaire
`# Without this job the two binaries only exist as workflow artifacts`.
Il suffit de recopier **tout** `docs/ci/build.yml` dans
`.github/workflows/main.yml`, puis de pousser sur `main`.

Deux options :

### Option A — accord de la permission *Workflows* (je fais tout)

1. Ouvrir <https://github.com/settings/installations>
2. Cliquer sur **Configure** à côté de l'app GitHub utilisée par Arena.
3. Dans **Repository access**, vérifier que le dépôt `tick-tick-to-do-list` est
   bien dans la liste.
4. Dans **Permissions** → **Repository permissions**, passer **Workflows** de
   *No access* à **Read and write**, puis **Save**.

Dites-le-moi ensuite : je pousse la modification et je crée le tag moi-même,
sans aucune action de votre part.

### Option B — copier-coller (sans changer les droits)

```bash
cp docs/ci/build.yml .github/workflows/main.yml
git add .github/workflows/main.yml
git commit -m "ci(build): publish the binaries as a GitHub release on tags"
git push origin main
```

> C'est exactement la commande que j'ai tentée ici : elle échoue avec
> `refusing to allow a GitHub App to create or update workflow ... without
> workflows permission`. Seule la personne propriétaire du dépôt peut la
> exécuter (ou l'option A ci-dessus).

---

## Étape 2 — créer le tag qui déclenche la release

Une fois l'étape 1 faite, une seule commande suffit :

```bash
git tag -a v0.1.1 -m "TaskFlow 0.1.1"
git push origin v0.1.1
```

Le workflow **Build** démarre alors sur le tag et enchaîne :

1. `Android APK` → `taskflow-android-apk`
2. `Windows executable` → `taskflow-windows-x64`
3. `Publish the installable builds` → crée la release `v0.1.1`

La release apparaît dans <https://github.com/KarimKammoun/tick-tick-to-do-list/releases>
avec deux fichiers téléchargeables sans compte :

- **`taskflow-0.1.1.apk`** — Android, signé en debug. Sur le téléphone :
  autoriser « installer depuis une source inconnue », puis ouvrir le fichier.
- **`taskflow-windows-x64-0.1.1.zip`** — Windows x64. Décompresser **tout** le
  dossier, puis lancer `taskflow.exe` depuis le dossier extrait (les DLL à côté
  sont nécessaires, ne pas déplacer l'exe seul).

---

## En attendant : télécharger les artifacts existants

Sans créer de release, les binaires du dernier commit vert sont déjà là :
<https://github.com/KarimKammoun/tick-tick-to-do-list/actions/runs/48074233647>

En bas de la page, section **Artifacts** : `taskflow-android-apk` et
`taskflow-windows-x64`. Il faut être connecté à GitHub, et ils expirent au bout
de 30 jours.
