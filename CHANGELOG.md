# Changelog

## [1.2.2] - 2026-12-21

- Correction des tests sous Windows. L’application ne change pas.

## [1.2.1] - 2026-12-21

- La base de données est refermée quand son ouverture échoue.

## [1.2.0] - 2026-12-21

- Une ligne importée peut être liée à une transaction choisie du même compte, dans l’interface et avec `import/link`.
- Une ligne que la banque a modifiée est signalée comme doublon possible.
- Une liaison prend la date de la ligne et remplit la description et les notes vides. Une transaction rapprochée ne change pas.
- Changer la date d’un côté d’un virement ne change plus la date de l’autre côté.
- La carte du compte et `accounts/list` affichent la date de la dernière transaction importée.
- Deux comptes du même type ne peuvent plus avoir le même nom.
- Les groupes de comptes sont renommés **Comptes courants** et **Placements** dans l’interface et le CLI.

## [1.1.1] - 2026-12-19

- Une catégorie dont toutes les prévisions valent 0 peut être supprimée.

## [1.1.0] - 2026-12-19

- Les placements sont des lignes d'épargne du budget. Les virements sans catégorie vers eux y comptent.
- Le réglage **Afficher dans le budget** masque la ligne d'un placement.
- La base de données passe à la version 2.
