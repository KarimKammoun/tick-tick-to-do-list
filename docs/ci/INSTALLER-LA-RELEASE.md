# Installer TaskFlow (Android + Windows)

Les deux binaires sont publiés sur la page **Releases** du dépôt :

<https://github.com/KarimKammoun/tick-tick-to-do-list/releases/latest>

Téléchargement direct, sans compte GitHub, liens permanents :

| Fichier | Taille | Plateforme |
|---|---|---|
| `taskflow-v0.1.1.apk` | 54,7 Mo | Android |
| `taskflow-windows-x64-v0.1.1.zip` | 12,7 Mo | Windows 64 bits |

---

## Android

1. Télécharger `taskflow-v0.1.1.apk` **sur le téléphone** (ou le transférer).
2. Ouvrir le fichier depuis la notification ou l'app Fichiers.
3. Android demande d'autoriser l'installation : *Paramètres* → autoriser
   « Installer des applications inconnues » pour l'app utilisée (Fichiers,
   Chrome…), puis revenir en arrière et confirmer.
4. Lancer **TaskFlow**.

L'APK est signé avec la clé de **debug** de Flutter : c'est suffisant pour
installer et tester, mais Play Protect peut afficher un avertissement — c'est
normal, choisir « Installer quand même ». Ce n'est pas une signature de
publication Play Store.

Si l'installation est refusée avec `INSTALL_FAILED_UPDATE_INCOMPATIBLE`,
désinstaller l'ancienne version d'abord.

## Windows

1. Télécharger `taskflow-windows-x64-v0.1.1.zip`.
2. Clic droit → **Extraire tout** (ou 7-Zip). Ne pas double-cliquer sur le zip
   pour lancer l'exe depuis l'aperçu : Windows bloquerait les DLL.
3. Ouvrir le dossier extrait et lancer `taskflow.exe`.

Le dossier contient des DLL (`flutter_windows.dll`, `data/`…) qui sont
**nécessaires** : ne pas déplacer `taskflow.exe` seul, et garder
l'arborescence intacte.

Au premier lancement, Windows SmartScreen peut afficher « Windows a protégé
votre PC » : *Informations complémentaires* → *Exécuter quand même*. L'exe n'est
pas signé (un certificat de signature de code coûte ~300 €/an), c'est attendu.

Prérequis : Windows 10 ou 11 en 64 bits. Si `taskflow.exe` ne démarre pas,
installer le [Visual C++ Redistributable x64](https://aka.ms/vs/17/release/vc_redist.x64.exe).

---

## Comment la release est produite

Rien n'est construit à la main. Un tag `v*` déclenche le workflow **Build**, qui :

1. construit l'APK sur `ubuntu-latest` et le `.zip` sur `windows-latest` ;
2. attend les deux ;
3. crée la release et y attache les deux fichiers.

Pour une nouvelle version :

```bash
git tag -a v0.1.2 -m "TaskFlow 0.1.2"
git push origin v0.1.2
```

Les noms de fichiers prennent le tag (`taskflow-v0.1.2.apk`), et le SHA court du
commit pour les builds de branche.

Les deux fichiers restent aussi disponibles en tant qu'**artifacts** dans
l'onglet Actions pendant 30 jours, mais ceux de la release n'expirent pas.

---

## Notes de version

### v0.1.1

Première version avec binaires installables.

- Interface mobile (barre à 5 icônes + tiroir) et desktop (rail, sidebar,
  contenu, panneau de détail à partir de 1000 px), tablette entre les deux.
- Thème clair/sombre, accents, densité compacte.
- Français, anglais, arabe (RTL).
- Base SQLite locale (Drift) : listes, dossiers, tâches, sous-tâches,
  priorités, échéances, rappels.
