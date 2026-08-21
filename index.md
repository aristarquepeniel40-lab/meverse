# meverse

[![R-CMD-check](https://github.com/aristarquepeniel40-lab/meverse/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/aristarquepeniel40-lab/meverse/actions/workflows/R-CMD-check.yaml)

**Méta-package : installe et charge l’écosystème
[MEverse](https://github.com/aristarquepeniel40-lab/mecore) complet en
une seule commande.**

Sur le même principe que le package `tidyverse` pour l’écosystème
tidyverse :
[`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
attache d’un coup les six packages — plus besoin de six
[`library()`](https://rdrr.io/r/base/library.html) séparés.

## Installation

``` r

install.packages("remotes")
remotes::install_github("aristarquepeniel40-lab/meverse")
```

Ça installe automatiquement les six dépendances (`mecore`, `medata`,
`meindicator`, `mecheck`, `mereport`, `mesdg`) via leurs propres dépôts
GitHub.

## Utilisation

``` r

library(meverse)
# -- Ecosysteme MEverse charge ------------------------------------
# mecore, medata, meindicator, mecheck, mereport, mesdg

# Tout est immediatement disponible :
meta <- me_metadata(project_name = "Mon projet", organization = "o", country = "Benin",
  donor = "d", manager = "m", start_date = Sys.Date(), end_date = Sys.Date() + 365,
  version = "1.0", description = "d", objectives = "o", sdgs = character(0))

d <- me_dataset(name = "exploitants", data = data.frame(rendement = c(1200, 2400, 1800)), metadata = meta)
p <- me_project(name = "Mon projet", metadata = meta, datasets = list(d), indicators = list(), logframe = NULL)

rec <- list(me_indicator_recipe(dataset_name = "exploitants", label = "Rendement moyen",
                                  formula = ~ mean(rendement), unit = "kg/ha"))
p <- p |> compute_indicators(recipes = rec)

rapport <- run_checks(p)         # mecheck
p |> generate_report(path = "rapport.md", check = TRUE)   # mereport + mecheck
```

## L’écosystème MEverse

| Package | Rôle |
|----|----|
| [mecore](https://github.com/aristarquepeniel40-lab/mecore) | Modèle de domaine |
| [medata](https://github.com/aristarquepeniel40-lab/medata) | Import (CSV/Excel), validation, qualité |
| [meindicator](https://github.com/aristarquepeniel40-lab/meindicator) | Calcul d’indicateurs, désagrégation |
| [mecheck](https://github.com/aristarquepeniel40-lab/mecheck) | Contrôle de cohérence |
| [mereport](https://github.com/aristarquepeniel40-lab/mereport) | Génération de rapports |
| [mesdg](https://github.com/aristarquepeniel40-lab/mesdg) | Registre des indicateurs ODD (190) |

Voir
[`ARCHITECTURE.md`](https://github.com/aristarquepeniel40-lab/mecore/blob/master/ARCHITECTURE.md)
pour la conception complète de l’écosystème.

## Licence

MIT — voir
[`LICENSE`](https://aristarquepeniel40-lab.github.io/meverse/LICENSE).
