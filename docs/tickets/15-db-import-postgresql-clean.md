# #15 — `db-import` échoue et laisse la base vide sur un dump PostgreSQL de serveur

- **Ticket** : https://gitlab.kgaut.net/Kgaut.NET/ddev-drupal-tools/-/work_items/15 (`bug`)
- **Branche** : `15-db-import-postgres-clean`
- **MR** : !13, https://gitlab.kgaut.net/Kgaut.NET/ddev-drupal-tools/-/merge_requests/13
- **Statut** : implémenté sur la branche, en MR ; pas encore releasé (milestone 0.4.2)
- **Tickets liés** : #16 (mode `pg_dump` dans `db-*-get`, reporté), #11 (mode mysqldump en flux)

## Demande

Signalé le 19/10/2026 depuis un projet client Drupal 11 en `postgres:18` (DDEV v1.25.4, addon
0.4.x) : `ddev db-import -y <dump>` d'un dump `pg_dump` 18.6 du serveur échoue
(`failed to import database: exit status 3`), et la base reste vide. Contournement appliqué sur
le projet : `zcat | sed` qui retire les `DROP`, les `DROP CONSTRAINT` / `DROP DEFAULT` et les
`OWNER TO`, puis `ddev import-db`, puis les étapes drush à la main.

## Existant

- `db-import` appelle `ddev import-db --file=…`, qui recrée la base puis la passe à
  `psql -v ON_ERROR_STOP=1`.
- Aucun test ni code ne prenait PostgreSQL en compte.

## Reproduction (projet jetable `postgres:18`)

- `pg_dump --clean` d'une base avec des tables possédées par un rôle `srvrole`, un `GRANT` à un
  rôle `reader`, une fonction dont le corps contient `DROP TABLE IF EXISTS …`, et des lignes de
  données `DROP TABLE node;` / `ALTER TABLE x OWNER TO y;`.
- Rôles supprimés du cluster, puis import : `exit status 3`, 0 table. Même échec sans `--clean`,
  sur les `OWNER TO`.
- Constat supplémentaire : le `GRANT` vers un rôle absent échoue aussi, en fin de dump.
- `import-db` affiche l'erreur de `psql` après `stderr:`, sans numéro de ligne, avant son aide.
- En environnement sans terminal, `import-db --file` sur un dump qui échoue a laissé `pv`
  bloqué à 100 % CPU dans le conteneur db. Cela n'a pas été observé par le flux stdin.
  Hors périmètre.

## Choix techniques

Filtrage au fil de l'import, ADR `0015-commandes-import-postgresql-filtre`. Elle complète
`0011-commandes-dump-mysqldump-en-flux`.

- Détection par `DDEV_DATABASE_FAMILY`, sinon le préfixe de `DDEV_DATABASE`.
- Filtre awk borné :
  - rien dans les blocs `COPY` ;
  - les `DROP` seulement avant le premier objet créé ;
  - les `GRANT` / `REVOKE` seulement dans les sections `Type: ACL`.
- Message d'échec explicite pour tout import.
- `db-*-get` refuse son mode `<ENV>_DB_NAME` sur PostgreSQL. Le mode `pg_dump` est reporté à #16.

## Implémentation

| Fichier | Rôle |
| --- | --- |
| `commands/host/db-import` | filtre PostgreSQL, dry-run, message d'échec, aide |
| `commands/host/db-{prod,preprod}-get` | refus du mode mysqldump sur PostgreSQL |
| `tests/test.bats` | stub `ddev` (capture stdin, échec simulé) + 7 tests |
| `tests/fixtures/pg_dump-clean.sql` | vrai `pg_dump --clean` PostgreSQL 18 (fixture) |
| `README.md`, `README.fr.md` | section PostgreSQL, note dans « Dump sans drush » |
| `CHANGELOG.md`, `CHANGELOG.fr.md` | entrée non publiée |
| `docs/adr/0015-…`, `docs/adr/0011-…` | nouvelle ADR, statut « Complétée par » |

## Vérifications

- ✅ bats 45/45 (host, DDEV v1.25.4).
- ✅ Projet jetable `postgres:18`, script de la branche :
  - dump `--clean` en `.sql.gz` : 11 DROP, 5 OWNER TO et 1 GRANT filtrés ;
  - données et corps de fonction intacts, tables possédées par `db` ;
  - dump sans `--clean` en `.sql` : idem, avec 0 DROP ;
  - dump `--clean --if-exists` avec extension et commentaire de schéma : importé ;
  - dump en erreur : code 1, message « vide ou incomplète », drush non lancé.
- ✅ Même empreinte de sortie du filtre sous gawk 5.3, mawk (`debian:11-slim`) et busybox awk
  (`bash:3.2`). Le script complet tourne dans les deux conteneurs.
- ⚠️ Non vérifié : awk BSD de macOS (programme POSIX uniquement), et un vrai dump Drupal de
  serveur (celui du signalement a été importé à la main sur le projet).

## Points d'attention

- Plus de barre de progression DDEV pour les imports PostgreSQL filtrés.
- Les droits et propriétaires du serveur ne sont pas reproduits en local (voulu).

## Message de commit proposé

```
fix: filter PostgreSQL server dumps in db-import (#15)
```

Corps : l'entrée de CHANGELOG.
