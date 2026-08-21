# Changelog

## meverse 1.0.0

Première version stable du méta-package.

### Fonctionnalités

- [`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
  attache d’un coup les 6 packages de l’écosystème : `mecore`, `medata`,
  `meindicator`, `mecheck`, `mereport`, `mesdg` (mécanisme `Depends:`,
  sur le même principe que le package `tidyverse`).
- Message d’accueil au chargement.

### Écosystème complet à cette version

| Package     | Rôle                                                 |
|-------------|------------------------------------------------------|
| mecore      | Modèle de domaine, interopérabilité Excel (logframe) |
| medata      | Import (CSV/Excel), validation, qualité              |
| meindicator | Calcul d’indicateurs, désagrégation par groupe       |
| mecheck     | Contrôle de cohérence à l’échelle d’un projet        |
| mereport    | Génération de rapports, intégration mecheck          |
| mesdg       | Registre de 190 indicateurs ODD officiels            |
