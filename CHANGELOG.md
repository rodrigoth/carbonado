# Changelog

## [Unreleased]

- Un compte du groupe **Placements** peut contenir plusieurs placements. Le bouton **Mettre à jour les montants** permet de les ajouter, de saisir leur montant chaque mois, de les vendre et de les supprimer.
- Un virement change les liquidités d’un PEA, d’un PEA-PME, d’un CTO ou d’un livret. Pour sortir de l’argent d’un PEA, d’un PEA-PME ou d’un CTO, il faut d’abord vendre.
- Le solde du compte suit le total de ses placements. L’ajustement est affiché avant l’enregistrement.
- Un compte de placement a un type, un établissement et un titulaire. L’établissement et le titulaire sont affichés sur sa carte.
- La section **Répartition** de la page **Comptes** montre une barre par classe d’actifs, de la plus risquée à la moins risquée, avec la part actuelle et la cible, et la liste de tous les placements.
- Un montant à investir est réparti selon la cible.
- Pour un PEA ou un PEA-PME, les versements, le plafond restant et la date des 5 ans sont affichés.
- L’épargne de sécurité indique combien de mois de dépenses vos livrets couvrent.
- Le CLI a le groupe `investments/`, et de nouvelles options pour `accounts/create` et `accounts/update`.
- La recherche de la page **Comptes** trouve aussi l’établissement et le titulaire.
- Correction : les comptes créés avec la version 1.0.0 sont gardés lors d’une reconstruction et reçus sur les autres appareils.
- La base de données passe à la version 4. Mettez à jour tous vos appareils.
- Le **Chat IA** fonctionne avec Scaleway, OVHcloud ou Mistral, chacun avec sa clé API et son modèle. La conservation des données de chaque fournisseur est affichée.
- Les prix des modèles sont remplacés par l’adresse des prix officiels.
- Correction : le **Restant** des catégories de revenus a le bon signe, dans l’interface et le CLI. Il est positif quand vous recevez plus que prévu et négatif quand vous recevez moins.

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
