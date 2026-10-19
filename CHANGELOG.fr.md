# Changelog

> 🇬🇧 [English version](CHANGELOG.md)

## 0.4.2 — 2026-10-19

- `db-import` importe les dumps PostgreSQL de serveur : sur un projet PostgreSQL, les dumps `.sql[.gz|.bz2|.xz]` passent par un filtre qui retire les `DROP` de `pg_dump --clean`, les `OWNER TO` et les `GRANT`/`REVOKE` de droits, qui arrêtaient `psql` sur la base fraîchement recréée et la laissaient vide ; données et corps de fonction ne sont pas touchés. Un import en échec signale désormais que la base est vide ou incomplète. `db-*-get` refuse son mode `mysqldump` sur un projet PostgreSQL. Voir l'ADR `0015-commandes-import-postgresql-filtre` (#15)

## 0.4.1 — 2026-09-17

- `ddev start` ne liste plus les commandes globales de l'addon comme configuration personnalisée (« Remove unexpected '#ddev-generated' comments ») dans tous les projets sauf celui de l'installation : DDEV ne reconnaît les fichiers d'un addon que par le manifeste du projet courant, les fichiers installés portent donc aussi `#ddev-silent-no-warn`. Voir l'ADR `0012-installation-marqueur-ddev-silent-no-warn` (#12)
- `db-{prod,preprod}-dump` contrôle `<ENV>_DRUSH` avant `<ENV>_PATH` : un projet en mode `<ENV>_DB_NAME` est orienté vers `db-*-get` au lieu de se voir réclamer un chemin inutile ; un `mysqldump` en échec dans `db-*-get` cite aussi `<ENV>_DB_NAME`, MariaDB répondant « Access denied » pour une base inexistante (#14)

## 0.4.0 — 2026-09-17

- `db-{prod,preprod}-get` sait dumper sans drush : avec `<ENV>_DB_NAME` et sans `<ENV>_DB_PATH`, il envoie un `mysqldump` compressé (identifiants dans le `~/.my.cnf` du serveur) directement dans le dossier de dumps local, et ne garde le fichier qu'après contrôle de l'archive et de la dernière ligne de mysqldump ; `db-{prod,preprod}-import` suit, et `db-{prod,preprod}-dump` y renvoie quand drush manque. Voir l'ADR `0011-commandes-dump-mysqldump-en-flux` (#11)

## 0.3.0 — 2026-09-17

- `db-import` et `db-export` suivent le type DDEV du projet (clé `type` du `.ddev/config.yaml`) : étapes `drush` inchangées pour Drupal, `console cache:clear` après un import pour Symfony, aucune étape automatique pour les autres types, dont les étapes propres se déclarent dans les hooks `post-import-db` de DDEV. Voir l'ADR `0009-commandes-etapes-selon-le-type-ddev` (#9)
- Lecture du `.env.local` avant le `.env` pour toutes les variables du projet (`<ENV>_*`, `LOCAL_DB_PATH`, `DB_DUMP_DIR`) : les projets Symfony versionnent leur `.env` et gardent les valeurs locales dans `.env.local`. Voir l'ADR `0009-config-env-local-avant-env` (#9)
- `db-{prod,preprod}-dump` explique qu'il passe par drush quand `<ENV>_DRUSH` manque sur un projet non Drupal (#9)
- Correction du double slash dans les chemins distants quand `<ENV>_PATH` ou `<ENV>_DB_PATH` se termine par `/` (#13)

## 0.2.0 — 2026-09-17

- Correction de `db-{prod,preprod}-dump` qui sortait en code 2 après un dump réussi : le listage final du dossier de dumps se lançait depuis le home SSH, où un `<ENV>_DB_PATH` relatif n'existe pas. Il se lance désormais depuis `<ENV>_PATH`, comme le dump lui-même (#10)
- Correction de `ddev <commande> -h` qui exécutait les commandes distantes (`db-{prod,preprod}-{dump,get,import}`, `ssh-{prod,preprod}`) au lieu d'afficher leur aide : sans annotation `## Flags:`, DDEV transmettait `-h` au script. Les options inconnues sont désormais refusées, par exemple `ddev db-prod-import -y` (#10)
- `db-{prod,preprod}-get` affiche la date du dump récupéré et avertit s'il a plus de 24 h : un `<ENV>_DB_PATH` qui pointe vers un dossier abandonné ne passe plus inaperçu (#10)

## 0.1.3 — 2026-08-31

- Correction de `db-{prod,preprod}-get` qui cherchait les dumps dans le mauvais dossier distant : un `<ENV>_DB_PATH` relatif était résolu depuis le home SSH, alors que `db-{prod,preprod}-dump` le résout depuis `<ENV>_PATH` — les dumps étaient donc écrits dans un dossier et cherchés dans un autre. Les deux commandes s'accordent désormais, et `<ENV>_PATH` devient une variable requise pour `db-*-get` (#8)

## 0.1.2 — 2026-08-06

- Correction de `db-import` et de son autocomplétion sur macOS : `mapfile` (bash 4+) et `find -printf` / `date -d` (GNU) sont remplacés par des constructions qui fonctionnent aussi avec le bash 3.2 et les outils BSD fournis par macOS (#7)
- Correction de `db-{prod,preprod}-dump` quand le dossier de dumps distant commence par `~` : le tilde n'était pas développé dans la redirection distante entre guillemets, il passe désormais par `$HOME`, évalué par le shell du serveur (#7)
- README : ne conseiller d'ignorer que le manifeste de l'addon (`.ddev/addon-metadata/drupal-tools/manifest.yaml`) plutôt que tout le dossier `addon-metadata/`, dont les manifestes d'addons de projet ont vocation à être commités (#6)

## 0.1.1 — 2026-07-30

- README : documentation de la mise à jour et de la suppression — toujours depuis le projet qui a servi à l'installation, DDEV enregistrant l'installation par projet (`.ddev/addon-metadata/`, limitation DDEV, cf. ddev/ddev#6145) (#5)
- README : note sur le contexte de projet DDEV exigé par `ddev add-on get` (lancer depuis un dossier de projet ou utiliser `--project`) (#4)
- Changelog basculé en anglais, version française conservée dans `CHANGELOG.fr.md` et liée depuis l'en-tête (#3)
- README principal traduit en anglais, version française conservée dans `README.fr.md` et liée depuis l'en-tête (#2)

## 0.1.0 — 2026-07-29

- Implémentation initiale de l'addon : les 10 commandes globales (`db-import`, `db-export`, `db-{prod,preprod}-{dump,get,import}`, `ssh-{prod,preprod}`) et l'autocomplétion de `db-import`, installées via `global_files`, avec tests bats en HOME isolé (#1)
