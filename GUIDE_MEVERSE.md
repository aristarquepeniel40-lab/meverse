# Guide d’intégration — meverse

Contrairement aux 6 packages précédents, celui-ci est trivial en termes
de code (juste un `DESCRIPTION` avec `Depends:` sur les 6 autres + un
message d’accueil). Testé réellement : R et les 6 packages réinstallés
depuis les vrais dépôts GitHub,
[`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
exécuté, pipeline complet confirmé fonctionnel sans aucun autre
[`library()`](https://rdrr.io/r/base/library.html).

## 1. Pré-requis

Les 6 packages MEverse doivent être installés (ou seront installés
automatiquement via le `Remotes:` de ce package si tu passes par
`remotes::install_github()`).

## 2. Installation

``` r

setwd("chemin/vers/meverse")
devtools::document()
devtools::load_all(".")
source("walking_skeleton.R")   # doit afficher "TOUS LES TESTS MEVERSE PASSENT."
devtools::test()
devtools::check()
```

## 3. Pourquoi `Depends:` et pas `Imports:`

Un package normal utilise `Imports:` (les fonctions des dépendances sont
disponibles en interne, mais pas automatiquement visibles pour
l’utilisateur final après un simple
[`library()`](https://rdrr.io/r/base/library.html)). Ici, on veut
exactement l’inverse : que
[`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
attache les 6 packages sur le search path, comme le ferait l’utilisateur
en tapant 6 [`library()`](https://rdrr.io/r/base/library.html) à la
main. C’est le rôle de `Depends:` — usage généralement déconseillé pour
un package normal (préférer `Imports:`), mais c’est le mécanisme
standard et approprié pour un méta-package comme celui-ci (c’est
essentiellement ce que fait `tidyverse` lui-même, avec une
sophistication supplémentaire pour le message d’accueil).

## 4. Ce que fait ce package

- [`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
  → charge `mecore`, `medata`, `meindicator`, `mecheck`, `mereport`,
  `mesdg` d’un coup, avec un message d’accueil.
- Aucune fonction propre : c’est un point d’entrée unique, pas un
  package fonctionnel supplémentaire.

## 5. Sortie réelle du walking skeleton (testée ici)

    -- Ecosysteme MEverse charge ------------------------------------
    mecore, medata, meindicator, mecheck, mereport, mesdg
    Documentation : https://github.com/aristarquepeniel40-lab/mecore/blob/master/ARCHITECTURE.md
    --- Verification : les 6 packages sont attaches ---
    mecore          : OK
    medata          : OK
    meindicator     : OK
    mecheck         : OK
    mereport        : OK
    mesdg           : OK

    --- Pipeline complet, sans autre library() ---
    Controle qualite 'Test meverse' : 4/4 regles respectees. Aucun probleme detecte.

    TOUS LES TESTS MEVERSE PASSENT.
