# Changelog

## [1.4.0] - 2026-12-24

- L’interface et le CLI fonctionnent aussi sous Linux, à partir d’un paquet deb.
- Le **Chat IA** fonctionne avec Scaleway, OVHcloud ou Mistral, chacun avec sa clé API et son modèle. La conservation des données de chaque fournisseur est affichée.
- Les prix des modèles sont remplacés par l’adresse des prix officiels.
- Correction : le **Restant** des catégories de revenus a le bon signe, dans l’interface et le CLI. Il est positif quand vous recevez plus que prévu et négatif quand vous recevez moins.
- Correction : les comptes créés avec la version 1.0.0 sont gardés lors d’une reconstruction et reçus sur les autres appareils.

## [1.3.0] - 2026-12-21

- Un chat IA facultatif répond aux questions sur le budget, dans la page **Chat IA** et avec `ai/ask`. Il utilise les modèles de Scaleway avec votre propre clé API, et ne peut pas modifier le budget.
- Les données utiles à la réponse sont envoyées à Scaleway, sans vos notes. Sans clé API, rien n’est envoyé.
- **Paramètres** et les commandes `ai/` règlent la clé API, le modèle et les limites d’une question.
- Les sessions d’agent ne peuvent pas utiliser le chat ni modifier ses réglages.
- L’avertissement s’affiche dans l’interface et le CLI.
- Le CLI garde les retours à la ligne dans les tableaux et retire les caractères de contrôle.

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
