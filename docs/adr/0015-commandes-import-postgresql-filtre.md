# 0015 — Sur PostgreSQL, `db-import` filtre le dump au fil de l'import

- **Statut** : En vigueur
- **Date** : 19/10/2026
- **Ticket** : #15
- **Périmètre** : commandes
- **Remplace** : —
- **Amende** : —
- **Complète** : `0011-commandes-dump-mysqldump-en-flux`

## Contexte

Mesuré le 19/10/2026 :

- Sur un projet Drupal 11 en `postgres:18` (DDEV v1.25.4), `ddev db-import -y` d'un dump
  `pg_dump` 18.6 venu d'un serveur échoue : `failed to import database: exit status 3`. La base
  reste **vide**, car `import-db` l'a supprimée et recréée avant, et les étapes drush ne sont pas
  lancées.
- `ddev import-db` passe le dump à `psql -v ON_ERROR_STOP=1` : la première erreur arrête tout.
  Dans ce dump, les erreurs venaient de deux sources :
  - `pg_dump --clean` sans `--if-exists` : 861 `DROP …`, 262 `ALTER TABLE ONLY … DROP CONSTRAINT`
    et 33 `ALTER … DROP DEFAULT` en tête, qui visent des objets absents d'une base neuve ;
  - 272 `ALTER … OWNER TO <rôle du serveur>`, rôle inconnu du conteneur DDEV.
- Reproduit sur un projet jetable `postgres:18`, avec un vrai `pg_dump --clean`. Ce test met au
  jour une troisième cause : un `GRANT` vers un rôle absent échoue aussi. Il se trouve en fin
  de dump, **après** les données.
- Dans ce même dump, `pg_dump` place tous les `DROP` de `--clean` avant le premier `CREATE`.
  Il n'écrit `OWNER TO` et les droits que hors des blocs `COPY … FROM stdin` / `\.`. Il annonce
  les droits par une en-tête `-- Name: …; Type: ACL;` (ou `DEFAULT ACL`).
- Les lignes de données et les corps de fonction peuvent contenir du texte de la forme
  `DROP TABLE …;` ou `ALTER … OWNER TO …;`. Un filtre `sed` sur tout le dump, comme le
  contournement appliqué à la main sur le projet, les modifierait.
- `ddev import-db` accepte le dump sur l'entrée standard. En cas d'échec, il affiche l'erreur
  de `psql` après `stderr:`, sans numéro de ligne, avant sa propre aide.
- Le filtre awk donne une sortie identique (même empreinte) avec gawk 5.3, mawk (Debian 11)
  et busybox awk (conteneur `bash:3.2`).
- DDEV transmet `DDEV_DATABASE_FAMILY=postgres` et `DDEV_DATABASE=postgres:18` aux commandes
  host.

Supposé :
- les dumps `pg_dump` en format texte gardent cette structure (en-têtes, ordre des sections) ;
  elle est stable depuis des versions, mais aucun contrat ne la garantit ;
- awk BSD (macOS) se comporte comme les trois awk testés : le programme n'utilise que du POSIX.

## Décision

- Sur un projet PostgreSQL (`DDEV_DATABASE_FAMILY`, sinon le préfixe de `DDEV_DATABASE`),
  `db-import` décompresse les dumps `.sql`, `.sql.gz`, `.sql.bz2` et `.sql.xz` sur le host. Il
  les fait passer par un filtre awk, puis les envoie à `ddev import-db --no-progress` par
  l'entrée standard. Le filtre :
  - ne touche **jamais** aux blocs `COPY … FROM stdin` / `\.` ;
  - retire les lignes `DROP …` et `ALTER … DROP|DETACH …` **avant** le premier objet créé
    (premier `CREATE`, `COPY` ou en-tête `-- Name:`) ;
  - retire les lignes `ALTER … OWNER TO <rôle>;`. Tout appartient alors à l'utilisateur DDEV,
    comme avec `pg_restore --no-owner` ;
  - retire `GRANT`, `REVOKE` et `ALTER DEFAULT PRIVILEGES` **dans les sections de droits**
    seulement, comme avec `pg_restore --no-acl` ;
  - réécrit `CREATE SCHEMA public;` en `CREATE SCHEMA IF NOT EXISTS public;`, puisque son `DROP`
    a été retiré.
- Le filtrage est systématique sur PostgreSQL, sans détection préalable. Un dump propre en sort
  inchangé. Le nombre d'instructions retirées est affiché.
- Les archives (`.zip`, `.tgz`, `.tar.gz`) et un décompresseur absent donnent l'import direct
  d'avant, avec un avertissement.
- Tout import en échec (MariaDB et MySQL compris) affiche que la base est vide ou incomplète,
  et que les étapes suivantes ne sont pas lancées. Sur PostgreSQL, il renvoie à l'erreur de
  `psql` affichée après `stderr:`.
- MariaDB et MySQL gardent `ddev import-db --file=…`, avec sa barre de progression.
- `db-{prod,preprod}-get` **refuse** son mode `<ENV>_DB_NAME` (mysqldump) sur un projet
  PostgreSQL, avant tout appel SSH, et renvoie vers `<ENV>_DB_PATH`. Ceci **complète**
  `0011-commandes-dump-mysqldump-en-flux`, qui reste en vigueur pour MySQL et MariaDB.
- Limites :
  - pas de filtrage des archives ;
  - pas d'option pour importer sans filtre ;
  - pas de mode `pg_dump` dans `db-*-get`.

## Options écartées

- **Un message explicite, sans filtrage** : la base resterait vide, et le contournement à la
  main serait à refaire à chaque import d'un dump de serveur. C'est le cas courant sur
  PostgreSQL, pas l'exception.
- **Le `sed` du contournement**, appliqué à tout le dump : il modifie les lignes de données et
  les corps de fonction qui ressemblent à ces instructions (vérifié sur le dump de test).
- **Désactiver `ON_ERROR_STOP`** (import par `psql` sans `import-db`) : les vraies erreurs
  passeraient inaperçues et donneraient une base partielle présentée comme importée. On perdrait
  aussi le hook `post-import-db` de DDEV.
- **Créer en local les rôles du serveur** : il faudrait les deviner dans le dump, ils
  persisteraient dans le conteneur, et ils ne servent à rien en développement.
- **Ne filtrer qu'après détection** (en-tête du dump) : ce serait un deuxième parcours de
  décompression. Une détection limitée à l'en-tête raterait aussi les `GRANT`, écrits après les
  données.
- **Retirer les `GRANT` / `REVOKE` partout** : une ligne de corps de fonction pourrait commencer
  ainsi. Les sections de droits suffisent.
- **Un mode `pg_dump` dans `db-*-get`** : non testable sans serveur PostgreSQL réel, et il
  faudrait trancher l'authentification (`.pgpass`, socket, `PGHOST`). Ce point est reporté à un
  ticket dédié ; en attendant, le refus explicite évite un dump inimportable.

## Conséquences

- Interdit désormais :
  - filtrer à l'intérieur des blocs `COPY` ;
  - retirer un `DROP` après le premier objet créé ;
  - retirer un `GRANT` / `REVOKE` hors d'une section de droits.
- Sur PostgreSQL, l'import d'un dump compressé n'a plus la barre de progression de DDEV.
- Les droits (`GRANT`) et propriétaires du serveur ne sont pas reproduits en local. Un projet
  qui en dépend doit les recréer dans son hook `post-import-db`.
- Rien ne garantit la structure des futurs dumps `pg_dump`. Le test bats repose sur un vrai dump
  PostgreSQL 18 (`tests/fixtures/pg_dump-clean.sql`) et devra être rejoué avec une nouvelle
  version majeure.
- Les `GRANT` ne sont reconnus que sous une en-tête `-- Name: …; Type: ACL;`. Un dump dont ces
  en-têtes auraient été retirées (à la main, ou par un autre outil que `pg_dump`) pourrait
  encore échouer. `pg_dump --no-comments` les garde : il ne retire que les `COMMENT ON`
  (vérifié en PostgreSQL 18).

## Suivi

- **19/10/2026** : ADR écrite dans #15, à partir du constat d'une session de travail sur un
  projet client Drupal 11 / PostgreSQL 18, reproduit sur un projet jetable.
