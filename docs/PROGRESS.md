# PROGRESS

> Fichier tenu à jour par l'agent de code après chaque étape.

## Statut global

| Étape | Contenu | Statut |
|---|---|---|
| 0 | Initialisation : projet Flutter, architecture, thèmes clair/sombre, coque responsive, base Drift, i18n fr/en/ar, CI | **Fait** (vérification manuelle Android/Windows en attente) |
| 1 | Tâches (créer, modifier, cocher, supprimer), listes, priorité, date | **Fait** (dossiers : écran à venir) |
| 2 | Sous-tâches, tags, vues Today / Next 7 Days / Inbox, ajout rapide, sélecteur de date | **Partiel** : sous-tâches, vues, ajout rapide et sélecteur faits ; tags et ajout en langage naturel à faire |
| 3 | Rappels, notifications locales, récurrence | À faire |
| 4 | Compte Supabase et synchronisation | À faire |
| 5 | Calendrier, Kanban, Matrice d'Eisenhower | **Fait** sauf Timeline (phase 4) et drag-and-drop calendrier |
| 6 | Pomodoro, habitudes, statistiques | **Fait** : minuteur, chronomètre, sessions enregistrées, écran de statistiques, habitudes |
| 7 | Widgets Android, Premium, finitions, publication | À faire |

## Étape 0 — ce qui est fait

- Projet Flutter `taskflow` (Android + Windows) à la racine, architecture feature-first `lib/features/<domaine>/{data,domain,presentation}` + `lib/core` + `lib/shared`.
- Dépendances : `flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `shared_preferences`, `supabase_flutter` (installé, **pas initialisé**), `flutter_localizations`, `intl` (`any`), `build_runner` + `drift_dev` (dev).
- Design system : jetons de l'annexe D.2 dans `lib/core/theme/app_colors.dart`, thème clair/sombre construit à partir de ces jetons (`app_theme.dart`), extension `context.colors`, espacements/rayons/points de rupture dans `app_spacing.dart`.
- Réglages Apparence : Clair / Sombre / Système (Système par défaut), 8 couleurs d'accent (bleu `#4772FA` par défaut, turquoise `#3FA796`), densité (confortable / compacte) et langue (système / fr / en / ar) — les quatre sont **mémorisés** via `shared_preferences` et réellement appliqués : la densité change `ThemeData.visualDensity`, la langue passe par `appLocaleProvider` lu depuis les réglages, donc le choix survit au redémarrage.
- Composants de base : carte (`AppCard`), case à cocher carrée dont le contour porte la priorité (`TaskCheckbox`), ligne de tâche (`TaskTile`), bouton flottant « + » (`AddTaskButton`), feuille basse arrondie (`AppBottomSheet`), coquille de page (`PageScaffold`) + état vide (`EmptyStateView`).
- Coque responsive : `< 700 px` barre du bas à **5 icônes sans texte** (Tâches, Calendrier, Matrice, Concentration, Plus) + tiroir latéral ; `700–1000 px` rail + barre latérale ; `> 1000 px` 4 zones (rail, barre latérale, contenu, panneau de détail).
- Base Drift : `folders`, `lists`, `tasks` (`parent_id`, `status`, `priority`, RRULE, rappels JSON…), `tags`, `task_tags`, `sections`, toutes avec `id` UUID + `updated_at` + `deleted_at` (mixins `SyncColumns`), suppression logique, clés étrangères activées ; dépôts `Folder`, `List`, `Task`, `Tag` + providers Riverpod.
- i18n : ARB `app_en.arb`, `app_fr.arb` (accord grammatical corrigé), `app_ar.arb` → `fr`, `en`, `ar` (RTL), aucune chaîne en dur.
- Tests : base de données (schéma, CRUD, sous-tâches, suppression logique, tags), thème et contraste WCAG, réglages, domaine (UUID, priorités, rappels), coque mobile/bureau, navigation go_router, i18n (parité des clés, RTL).
- Prérequis de version explicites dans `pubspec.yaml` : `sdk: ^3.8.0` et `flutter: ">=3.35.0"` (première stable exposant `AppBarThemeData` / `InputDecorationThemeData`, utilisés par le thème).
- Dossiers `android/` (Kotlin, Gradle 9.5, AGP 9.3.1, `com.taskflow.taskflow`) et `windows/` (CMake + runner C++) générés depuis les templates officiels Flutter 3.50.1, icône applicative dessinée pour le projet (aucune reprise de la marque d'origine).
- CI : deux workflows **actifs** — `.github/workflows/ci.yml` (format, analyze, test) et `.github/workflows/main.yml` (**APK Android** + **bundle Windows x64** en artefacts). Ils ont été copiés depuis `docs/ci/` par le propriétaire du dépôt, le jeton de l'agent n'ayant pas la permission « workflows » (voir décisions 11 et 17).
- `README.md`, `CLAUDE.md` créés.

## Décisions prises

1. **Branche unique `arena/756ca8d6-tick-tick-to-do-list`** avec **un PR par étape vers `main`** (la session est verrouillée sur cette branche) — validé par l'utilisateur.
2. **Vérification** : CI (analyze + format + tests) à chaque push + l'utilisateur lance l'app sur Android et Windows dans les deux thèmes et renvoie le résultat (pas de SDK Flutter dans l'environnement de l'agent).
3. **Étape 0 démarrée sans attendre le « OK »** (l'attente du plan validé reste la règle à partir de l'étape 1).
4. **`shared_preferences` ajouté** pour mémoriser thème/accent/densité (annexe D.1 « réglages mémorisés ») ; plus petit stockage clé-valeur fonctionnant sur Android et Windows.
5. **Dossiers de plateforme écrits depuis les templates officiels** : l'environnement de génération n'a ni Flutter, ni Java, ni SDK Android, ni accès aux téléchargements de SDK (storage.googleapis.com et pub.dev sont bloqués). `android/` et `windows/` ont donc été reconstruits à partir des templates Flutter 3.50.1 (`packages/flutter_tools/templates/app`) et de l'archive du Gradle wrapper 9.5.0 ; ils n'ont pas encore été compilés, la première compilation se fera sur la machine de l'utilisateur.
6. **Génération de code versionnée** : `app_database.g.dart` et `lib/l10n/generated/*.dart` sont commités (voir décisions 11 et 12).
7. **UUID généré localement** (`lib/core/ids/id_generator.dart`) plutôt qu'avec le paquet `uuid`, pour ne pas ajouter de dépendance non prévue ; générateur injectable pour les tests.
8. **Contraste** : la table de l'annexe D.2 est reprise à l'identique, puis quatre familles sont ajustées par `Contrast` (texte secondaire clair `#6B7280` à 4.36:1, priorités sur la surface, accent, et **rail teinté par l'accent** — le turquoise `#3FA796` ne portait que 3.84:1 avec des icônes blanches) pour tenir la règle 4.5:1 / 3:1 de la **même annexe**. Le test de thème vérifie les 8 accents, en clair et en sombre. La palette de 8 accents est en revanche une proposition (seuls le bleu et le turquoise étaient imposés).
9. **Case à cocher** : contour coloré par la priorité et remplissage par la couleur de priorité quand elle est cochée (le cahier ne décrit que le contour).
10. **Onglet « Plus » / icône du rail** : la 5ᵉ icône de la barre ouvre le tiroir latéral sur mobile (A4 : le tiroir n'a pas d'autre point d'entrée) et la page « Plus » sur bureau.
11. **Workflows copiés par l'utilisateur** : le jeton disponible dans l'environnement de génération ne peut ni pousser `.github/workflows/` (« refusing to allow a GitHub App to create or update workflow ») ni déclencher un workflow. Les fichiers sources restent donc dans `docs/ci/` et c'est l'utilisateur qui les copie sous `.github/workflows/` ; ils y sont désormais (`ci.yml`, `main.yml`) et tournent à chaque push.
12. **Sept clés ARB supprimées** (`appTagline`, `shellOpenMenu`, `shellCloseMenu`, `navFolders`, `commonAdd`, `commonCancel`, `commonClose`) : elles décrivaient des écrans pas encore écrits et n'étaient lues nulle part. `test/app/localization_test.dart` vérifie désormais que **chaque** clé de `app_en.arb` est lue dans `lib/` ou `test/`, donc une clé morte fait échouer les tests. Elles reviendront à l'étape qui en a besoin (le tiroir mobile a son propre bouton de fermeture fourni par `Drawer`).
13. **Code généré** : `lib/l10n/generated/app_localizations*.dart` reste versionné, `app_database.g.dart` **ne l'est plus** et `tool/generate_drift_code.py` est supprimé. Raison : le fichier Drift avait été écrit à la main faute de SDK, et la première exécution de la CI a montré qu'il ne correspondait pas à la sortie de `drift_dev` (il déclarait `icon` en `String` au lieu de `Value<String>` dans `ListsCompanion.insert`), ce qui cassait les deux builds. Les workflows régénèrent le fichier avant d'analyser, de tester et de compiler : c'est le générateur qui fait foi.

14. **Densité et langue appliquées puis mémorisées** : ces deux réglages existaient dans l'écran Paramètres mais n'avaient aucun effet (la densité était figée à `VisualDensity.standard` dans le thème, et la langue vivait dans un `StateProvider` perdu au redémarrage). Ils passent désormais par `AppSettings` (`density`, `languageCode`), donc par `shared_preferences` ; `AppSettings.languageCode` accepte `null` = langue du système, d'où le drapeau `clearLanguage` de `copyWith` (un `null` explicite est sinon indistinguable d'un paramètre omis).
15. **`strict-casts` / `strict-raw-types` reportés à l'étape 1** : `CLAUDE.md` les annonçait, `analysis_options.yaml` ne les active pas. Les activer sans pouvoir lancer `flutter analyze` reviendrait à livrer un fichier non vérifié ; ils seront activés à la première exécution réelle de l'analyseur, avec le reste du code sous les yeux.

16. **Workflows de fabrication** : `.github/workflows/main.yml` (copié de `docs/ci/build.yml`) construit l'APK Android (runner Linux, SDK Android, `flutter build apk --release`) et le bundle Windows x64 (runner Windows, toolchain C++ fourni par `windows-latest`, `flutter build windows --release` puis zip). Flutter est **épinglé à 3.50.1** dans le workflow, la version dont les templates ont servi à écrire `android/` et `windows/` : la monter en même temps que ces dossiers. L'APK est signé avec la clé de **debug** (voir le `TODO` de `android/app/build.gradle.kts`) : installable et testable, mais pas publiable sur le Play Store — la configuration d'une vraie clé est reportée à l'étape 7 (publication).
17. **Correctifs issus du premier run de CI** : le premier passage réel a révélé cinq erreurs de compilation, toutes corrigées — collision de noms `DatabaseConnection` (drift ≥ 2.28 exporte le sien, notre interface devient `AppDatabaseConnection`), `barrierColor` inexistant dans `BottomSheetThemeData` (le voile est passé par `AppBottomSheet.show`), `SmartView.all` manquant dans le `switch` de `AppRoutes.smartView`, et le `Value<String>` de l'erreur ci-dessus. Leçon retenue : l'audit statique ne remplace pas un compilateur, ces quatre-là étaient invisibles à la lecture.

## Questions ouvertes

1. **Palette d'accent** : les 6 couleurs ajoutées aux deux imposées conviennent-elles ?
2. **Icônes** : le jeu Flutter intégré (Material Icons via `Icons.*`) est utilisé pour l'instant ; faut-il livrer le paquet `material_symbols_icons` (Material Symbols) ou des SVG Lucide pour coller à l'annexe D.4 ?
3. **Écran « Paramètres »** : livré dès l'étape 0 (thème + accent + densité + langue) alors que l'annexe le place à l'étape 7 ; conserver ou déplacer les réglages densité/langue à l'étape 7 ?
4. **Nom du paquet** : `taskflow` / `com.taskflow.taskflow` — à confirmer pour une publication (identifiant Play Store + signature Windows).
5. **Résolution de la langue** : langue système par défaut, repli sur l'anglais pour toute langue non supportée (le cahier ne tranche pas).

## Points « à confirmer » du cahier des charges

- Rôle exact de l'onglet « Durée » du sélecteur de date.
- Icône ampoule dans la vue « Today » (PC).
- Dernière icône du rail PC (carré avec étoile).
- Raccourci « lune » du sélecteur de date PC (ce soir ?).
- Contenu exact de l'onglet « Plus » (⋯) sur Android.

## Étape 1 (faite) — les écrans de tâches

- **Formulaire** `TaskFormSheet` : titre, note, priorité, date + heure, liste ; création et édition partagent le même widget et la même validation.
- **Sélecteur de date** `DatePickerSheet` (annexe B.3) : grille du mois (lundi → dimanche), jour choisi en pastille, ligne « Heure », action « Effacer ». L'onglet « Durée » et les lignes Rappel / Récurrence de la maquette sont *volontairement absents* : ils relèvent de l'étape 3 et seraient des contrôles morts.
- **Liste** : tâches ouvertes et terminées en deux groupes, une carte par groupe, séparateurs, méta « date · liste · heure », retard en couleur d'alerte, états vides.
- **Détail** : coche, priorité / date / liste, note, sous-tâches cochables avec ajout en ligne, dates de création et de modification, suppression.
- **Barre latérale** : création de liste (`ListFormSheet`, nom + couleur parmi les 8 accents) et entrée « Nouvelle liste ».
- **Données** : `watchInbox`, `watchDueToday`, `watchNext7Days`, `watchCompleted`, `watchById`, `watchOpenCounts`, toutes construites sur un helper unique pour que l'ordre des vues ne diverge pas.
- **i18n** : 84 clés par langue, parité vérifiée par les tests, aucune clé morte.

### Deux pièges rencontrés (et corrigés)

1. **`AppColors` sans import** : quatre fichiers déclaraient `final AppColors colors = context.colors` sans importer `app_colors.dart`. Le code ne compilait pas et *deux fichiers de test ne se chargeaient plus* — d'où des messages « loading … [E] » qui ressemblent à des échecs de test alors que c'est une erreur de compilation.
2. **Timer drift en attente** : la page de liste ouvre sa propre requête drift ; annulée au démontage de l'arbre, elle programme un timer que `flutter_test` signale après la fin du test. Les tests de coque épinglent désormais *tous* les flux de tâches : ils testent la coque, pas les données.

### Workflow

La CI remonte désormais format, analyse et tests en **annotations de check-run**, et un **bot de formatage** optionnel (`[format]` dans le message de commit) applique `dart format` avec le SDK du runner et pousse le résultat. C'était le seul moyen fiable de satisfaire `Check formatting` sans SDK local.

## Étape 5 et 6 (partielles) — calendrier, matrice, concentration

Les trois écrans qui n'étaient qu'un `EmptyStateView` de 18 lignes.

- **Calendrier** (annexe A.6) : bande de semaine **lundi → dimanche**, initiale grise + numéro, jour sélectionné en **pastille pleine accent**, **point** sous chaque jour qui contient des tâches, flèches semaine précédente / suivante. Carte du jour : titre « Aujourd'hui » ou la date longue, puis une ligne par tâche — **barre verticale colorée** au bord gauche (couleur de la liste, gris pour la boîte de réception), case cochable, titre sur une ligne, **heure en bleu à droite**. Tri : les tâches horodatées d'abord par heure, puis celles sans heure.
- **Matrice** (annexe A.7) : 4 cartes, en-tête = **chiffre romain dans un disque coloré** (I rouge, II ambre, III bleu, IV vert) + libellé de la même couleur. Tâches actives puis **terminées grisées** avec leur date de réalisation, **« Voir plus »** au-delà de 5 lignes, FAB `+`. Classement automatique dans `lib/features/matrix/domain/eisenhower.dart` : **important** = porte une priorité, **urgent** = échéance dans les 2 jours ou en retard. Ce fichier ne contient aucun widget, donc la règle se teste sans monter d'écran.
- **Concentration** (annexe A.8) : onglets **Pomo** (noir gras + soulignement accent) et **Chronomètre**, anneau fin de 260 px qui se remplit en couleur d'accent, temps restant en **gros chiffres fins**, bouton pilule **Début / Pause / Reprendre**, durée réglable de 10 à 60 min (25 par défaut), choix de la tâche de la session, réinitialisation, et **pas de FAB** sur cet écran comme sur la maquette.
- **Données** : `watchAllWithStatus()` + `allTasksProvider`, le flux global que ces trois écrans classent (les vues existantes sont par liste ou par période).
- **Piège** : un `Timer.periodic` de une seconde ne bloque pas `pumpAndSettle` (`pumpAndSettle` n'attend que les animations), mais il doit être annulé dans `dispose` — c'est le cas — et il ne faut toujours **aucun `CircularProgressIndicator` indéterminé** dans un écran monté par un test, d'où l'anneau piloté par une `value` explicite.
- **Décision** : la grille semaine/année du calendrier et les statistiques de concentration sont vendues avec le Premium dans le cahier des charges ; les icônes de vue et l'icône statistiques de la maquette ne sont donc **pas** rendues (ni actives ni grisées) tant que l'offre Premium (étape 7) n'existe pas.

### Reste à faire pour clore les étapes 5 et 6

- Enregistrement des sessions de concentration et écran de statistiques.
- Vue mensuelle colorée des habitudes (spec 5.10) : elle demande l'écran de
  statistiques, aujourd'hui absent.
- Rappels/notifications (étape 3), Supabase (étape 4), Kanban livré.
- Timeline, glisser une tâche sur un jour du calendrier, vues semaine/année Premium.

## Où en est le dépôt (25 novembre)

- `main` porte la fusion de la PR #8 ; la release **v0.3.0** publie `taskflow-v0.3.0.apk` (57,8 Mo) et `taskflow-windows-x64-v0.3.0.zip` (13,3 Mo).
- CI verte sur `main` (`1cde627`) et sur le tag ; le premier passage du tag a échoué sur le téléchargement Gradle du job Android et a réussi à la relance.
- Écrans encore en placeholder : **Kanban**, et l'onglet « Plus » (dont le contenu exact reste une question ouverte du cahier des charges).

## Étape 5 (fin) — vue Kanban

- **Données** : la table `sections` existait depuis l'étape 0 mais n'était reliée à rien. `SectionRepository` (`watchByList`, `create`, `rename`, `move`, `delete`) et `TaskRepository.moveToSection` / `setSortOrder` la rendent utilisable ; `TaskActions.moveToSection` / `reorder` sont le seul chemin d'écriture depuis l'UI, comme pour les autres mutations.
- **Colonnes** : les sections de la liste (ajout, renommage, déplacement gauche/droite, suppression) plus les deux colonnes fixes du cahier des charges — la première pour les tâches sans section, « Terminé » pour les tâches cochées, en lecture seule.
- **Glisser-déposer** : déposer une carte sur une autre colonne la déplace ; la déposer sur un emplacement la réordonne. Le nouvel ordre est calculé comme **l'intervalle entre ses deux nouveaux voisins** (une seule ligne écrite au lieu de renuméroter la colonne), et **la carte glissée est retirée du calcul d'abord** — sinon un dépôt sur sa propre position calculait un intervalle contre elle-même.
- **Suppression d'une colonne** : ses tâches sont détachées (`section_id = null`) avant la suppression logique, sinon elles pointeraient vers une colonne qu'aucun tableau n'affiche plus.
- **Bascule de vue** dans la page de liste, et une liste créée avec le **tableau par défaut** (spec 5.8) s'ouvre directement en tableau.
- **Tests** : `test/features/board_columns_test.dart` (mise en page des colonnes et calcul d'insertion, fonctions pures, sans widget), `test/data/section_repository_test.dart` (persistance, déplacement, détachement), `test/features/board_view_test.dart` (une carte atterrit dans la bonne colonne, écran vide).
- **Pièges rencontrés** :
  - les getters de `lib/l10n/generated/` sont édités à la main faute de SDK ; `flutter gen-l10n` en CI les écrase de toute façon, donc c'est sans risque mais il faut garder l'ordre et les commentaires.
  - un `IconButton` qui ouvre un menu popup puis une feuille doit passer par une **feuille** pour le menu : le contexte du popup est démonté dès sa fermeture.
  - `_Column` avait été converti en `StatelessWidget` alors qu'il lisait `ref` : erreur de compilation trouvée par l'analyseur, pas à la lecture.

## Étape 6 (partie habitudes) — l'écran Habitude

- **Base** : deux tables, `habits` et `habit_logs`, et une migration **1 → 2** qui les crée sans toucher aux lignes existantes. La fréquence est un **ensemble de bits de jours de semaine** dans `habits.weekdays` (bit 0 = lundi), donc une habitude quotidienne et une habitude bihebdomadaire passent par le même code. Un jour pointé est stocké en **date ISO** (`yyyy-mm-dd`), pas en horodatage : une habitude se pointe par jour calendaire, et un horodatage ferait glisser le jour au changement de fuseau.
- **Séries** (`lib/features/habits/domain/habit_streak.dart`, aucune dépendance UI) : seuls les jours **dus** comptent (une habitude lundi/mercredi/vendredi garde sa série sur une semaine qui saute mardi), un jour encore ouvert ne casse pas la série du matin, le record survit à une interruption ultérieure, et un objectif quotidien supérieur à 1 exige ce nombre de pointages.
- **Écran** (annexe B.4) : bande des **7 derniers jours finissant aujourd'hui** (aujourd'hui à droite), un anneau sous chaque jour indiquant la part du jour tenue, la bande étant un **pager** — glisser vers la gauche remonte le temps pour pointer un jour oublié. Une ligne par habitude due le jour choisi : couleur, nom, série, record quand il diffère, et une case qui se remplit jusqu'à l'objectif. État vide avec le réveil, « Vous avez une journée libre » et « Chaque petit effort compte ».
- **Accès** : entrée « Habitudes » dans l'onglet Plus (comme l'annexe B.4), et **branche de coque** à part pour que la barre du bas suive.
- **Pièges rencontrés** :
  - `watchCounts` ne renvoie que les habitudes qui ont au moins un pointage : la bande indexait `counts[habit.id]!` et **plantait sur une habitude neuve**. Trouvé par un test d'écran, corrigé avec un test dédié.
  - les **pluriels** ARB demandent la forme anglaise complète (`{count, plural, =1{…} other{…}}`) ; sinon `gen-l10n` ne génère qu'une méthode à un argument et la forme française casse.
  - un `CircularProgressIndicator` **sans `value`** (indéterminé) anime sans fin et bloque `pumpAndSettle` : l'anneau des jours est piloté par une valeur 0..1.
  - quatre clés ARB n'avaient aucun lecteur (`habitsHabit`, `habitsEmptyBody`, `commonDecrease`, `commonIncrease`) et ont été supprimées plutôt que livrées mortes.

## Étape 6 (partie statistiques) — sessions enregistrées et écran de statistiques

- **Base** : table `focus_sessions` (`kind` = `pomodoro` | `stopwatch`, `task_id` en `onDelete: setNull`, `started_at`, `ended_at`, `seconds`), migration **2 → 3**, `schemaVersion => 3`. Les colonnes de synchronisation sont les mêmes que partout (`SyncColumns`), donc l'étape 4 n'aura rien à ajouter.
- **Enregistrement** : le minuteur écrit une ligne quand une session **se termine** — Pomodoro arrivé à zéro, chronomètre mis en pause, minuteur remis à zéro, longueur changée, ou écran quitté en pleine session (`dispose`). Une session de moins d'une minute est ignorée : c'est un clic de trop, pas une session.
- **Pomodoro interrompu ≠ Pomodoro** : seule une session **arrivée au bout** compte comme `pomodoro` et alimente le compteur de pomodoros ; un Pomodoro arrêté en route est enregistré en `stopwatch`, donc il ajoute du temps de concentration sans gonfler le nombre de pomodoros. Cette règle n'est pas dans la maquette, elle est déduite du sens des cartes (« Today's Pomos » = pomodoros terminés).
- **Écran** (annexe C.10) : quatre cartes (pomodoros du jour, durée du jour, pomodoros au total, durée totale), un histogramme des **7 derniers jours** (aujourd'hui en couleur d'accent, les autres en gris) puis l'**historique groupé par date** avec, par session, sa plage horaire, le titre de la tâche et sa durée. Deux colonnes au-delà de 1000 px, empilé en dessous ; état vide quand rien n'a encore été enregistré.
- **Accès** : bouton dans la barre d'onglets de l'écran Concentration (`Icons.donut_large`), route `/focus/stats` **imbriquée** sous `/focus` pour que la barre du bas garde l'onglet Concentration actif.
- **Release** : `v0.6.0` publiée avec `taskflow-v0.6.0.apk` (58,9 Mo) et `taskflow-windows-x64-v0.6.0.zip` (13,4 Mo), artefacts produits depuis le tag et vérifiés par `gh release view`.
- **Écart assumé avec la maquette** : le `+` de C.10 crée une session **manuelle**. Il n'est pas implémenté : une session est une mesure, l'inventer à la main fausserait les statistiques, et le cahier des charges ne décrit pas de formulaire de session. À décider si l'utilisateur le veut.
- **Titres de tâche** : l'historique fait une jointure externe sur `tasks` pour afficher le titre courant ; une session dont la tâche est supprimée reste affichée, sans titre (`onDelete: setNull`).
- **Pièges rencontrés** :
  - la jointure Drift ne permet pas de filtrer `deleted_at` dans le `where` du `JoinedSelectStatement` de la même façon qu'un `select` simple : le filtre des lignes supprimées se fait donc à la lecture (`deletedAt == null`), ce qui laisse la ligne en base pour la synchronisation de l'étape 4.
  - `ref.read` est **interdit** dans `dispose` : le dépôt est lu une fois dans `initState`.
  - le bouton « Reset » n'apparaissait qu'avec une longueur différente de 25 min : il apparaît maintenant dès que la session a bougé, et la longueur est toujours réglable avant un Pomodoro.
  - après un Pomodoro terminé, l'anneau restait à zéro et un nouvel appui sur « Start » aurait terminé une session d'une seconde : la longueur est restaurée au démarrage.

## Étape 3 — récurrence et rappels (spec 5.4, 5.5, annexe B.3)

- **Base** : quatre colonnes ajoutées à `tasks` (`recurrence_rule`, `reminders`, `recurrence_mode`, `recurrence_count`), migration **3 → 4**, `schemaVersion => 4`. La règle est stockée en **RRULE** (`FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;COUNT=10`) : c'est le format que la spec cite, il est lisible en clair dans une ligne SQLite, et `RecurrenceRule.parse` / `toRRule` le font aller-retour sans bibliothèque. Les rappels sont une liste de décalages en JSON triés (`[0, 30, 1440]` minutes) : plusieurs rappels par tâche, l'ordre est significatif (du plus proche au plus tôt).
- **Domaine** : `recurrence_rule.dart` (fréquence, intervalle, jours, jour du mois, fin `COUNT`), `recurrence_schedule.dart` (`nextAfter`, `nextAfterCompletion`), `reminder_schedule.dart` (décalages → instants, `upcomingOf` pour tout l'écran). Aucun de ces fichiers ne touche à l'UI ni à la base, donc la règle se teste seule.
- **Complétion** : `TaskRepository.complete` coche la tâche **et**, si elle se répète, insère une **ligne neuve** pour l'occurrence suivante, avec `recurrence_count + 1`. Deux décisions à noter : l'occurrence suivante est une nouvelle ligne et non un déplacement de la même, parce que l'historique des occurrences terminées doit rester lisible (et parce que le calendrier affiche les tâches passées) ; et `basis` vaut la date prévue, ou la date de complétion quand le mode est `completion` — c'est la différence entre « tous les lundis » et « trois jours après chaque fois ».
- **UI** : le sélecteur de date a maintenant **trois lignes** (heure, rappel, répétition) dans une seule carte, sous la grille du calendrier. « Effacer » purge les quatre à la fois (date, heure, rappels, règle). Deux sous-feuilles : `ReminderSheet` (les cinq presets de 5.4 en cases à cocher, donc plusieurs possibles) et `RecurrenceSheet` (fréquence, intervalle, jours de la semaine, fin, et le mode prévu/complétion).
- **Retour à l'utilisateur** : `TaskToggleAction.run` remplace les six appels directs à `toggle` ; quand une occurrence a été créée, un SnackBar annonce sa date. La liste préfixe les tâches répétées par leur règle.
- **Rappels** : le port `ReminderScheduler` est défini et câblé au démarrage (`ReminderScheduleSync.refresh` sur chaque émission de `allTasksProvider`), mais son seul adaptateur, `NoopReminderScheduler`, ne fait rien. Une notification locale demande un greffon (`flutter_local_notifications` ou équivalent) et l'étape interdit toute nouvelle dépendance, donc **aucune notification ne s'affiche** : les rappels sont saisis, stockés, affichés et ordonnancés, mais silencieux. C'est l'écart assumé de l'étape, avec les deux autres ci-dessous.
- **Écarts assumés** :
  - `UNTIL` n'est pas produit : la feuille propose « jamais » ou « après N fois », comme la maquette. Le format RRULE le supporterait sans changer le schéma, il manque le sélecteur de date de fin.
  - `BYSETPOS` (« le dernier vendredi du mois ») n'est pas proposé non plus : le cahier des charges ne le décrit pas et la feuille reste une suite de choix simples.
  - rappels **silencieux** (voir ci-dessus), et non persistés côté OS : à chaque lancement, `App` réordonnance les rappels encore à venir.
- **Pièges rencontrés** :
  - `copyWith(count: null)` ne peut pas **effacer** un champ nullable : `withoutEnd` construisait une règle qui gardait son `COUNT`. Il faut un constructeur complet.
  - le repli de feuille par défaut ne fait pas passer les nouvelles valeurs : une sous-feuille doit **rendre** ses choix à l'appelant, et la feuille parente garder l'état (`mounted` vérifié après chaque `await`).
  - `SegmentedButton` et une `Row` de boutons **débordent** sur un téléphone dès que le libellé est une phrase ; les puces (`ChoiceChip`) dans un `Wrap` passent à la ligne.
  - `reminder_sheet.dart:229` appelait `ReminderSheet.description` alors que la méthode vivait dans l'état privé : les libellés partagés sont maintenant dans `ReminderLabels`.
  - `flutter analyze` signale `use_build_context_synchronously` dès qu'un `context` traverse un `await` : le libellé et le `ScaffoldMessenger` sont capturés **avant** l'attente.
  - la CI n'expose que dix annotations : une sortie d'analyse complète se lit par une sonde temporaire (commentaire d'issue), retirée une fois la verte obtenue.
