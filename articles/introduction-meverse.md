# Introduction a MEverse

## Pourquoi MEverse ?

MEverse est un ecosysteme de packages R pour le suivi-evaluation (M&E),
inspire de l’architecture du tidyverse : plutot qu’un package unique qui
fait tout, chaque etape du travail M&E a son propre package, avec une
responsabilite claire :

| Etape                  | Package       |
|------------------------|---------------|
| Modele de donnees      | `mecore`      |
| Import et nettoyage    | `medata`      |
| Calcul d’indicateurs   | `meindicator` |
| Controle qualite       | `mecheck`     |
| Generation de rapports | `mereport`    |
| Registre ODD           | `mesdg`       |

Ce tutoriel parcourt le pipeline complet, de l’import d’un fichier brut
jusqu’a un rapport final, sur un exemple realiste : une enquete aupres
d’exploitants agricoles.

``` r

library(meverse)
#> Loading required package: mecore
#> Loading required package: medata
#> Loading required package: meindicator
#> Loading required package: mecheck
#> Loading required package: mereport
#> Loading required package: mesdg
#> -- Ecosysteme MEverse charge ------------------------------------
#> mecore, medata, meindicator, mecheck, mereport, mesdg
#> Documentation : https://github.com/aristarquepeniel40-lab/mecore/blob/master/ARCHITECTURE.md
```

Un seul
[`library(meverse)`](https://github.com/aristarquepeniel40-lab/meverse)
suffit : les six packages sont attaches d’un coup.

## 1. Decrire le projet (`mecore`)

Avant meme d’avoir des donnees, un projet M&E a une identite : nom,
organisation porteuse, pays, bailleur, responsable, dates, objectifs.
C’est le role de
[`me_metadata()`](https://rdrr.io/pkg/mecore/man/me_metadata.html) :

``` r

meta <- me_metadata(
  project_name = "Suivi des exploitants agricoles",
  organization = "Ministere de l'Agriculture",
  country      = "Benin",
  donor        = "Banque mondiale",
  manager      = "A. Segue",
  start_date   = as.Date("2026-01-01"),
  end_date     = as.Date("2026-12-31"),
  version      = "1.0",
  description  = "Suivi des pratiques et revenus de 200 exploitants",
  objectives   = "Ameliorer les rendements et l'acces aux services financiers",
  sdgs         = c("1.2.1", "2.3.1")
)
meta@project_name
#> [1] "Suivi des exploitants agricoles"
```

## 2. Importer les donnees (`medata`)

`medata` importe un CSV ou un Excel, avec validation de schema
optionnelle. Ici, un petit jeu de donnees simule pour l’exemple :

``` r

chemin_csv <- tempfile(fileext = ".csv")
writeLines(c(
  "age,region,sexe,rendement,revenu,acces_credit",
  "34,Zou,Homme,1800,450000,Oui",
  "41,Zou,Femme,1200,280000,Non",
  "29,Borgou,Homme,2400,610000,Oui",
  "52,Borgou,Femme,900,190000,Oui",
  "38,Atacora,Homme,1600,390000,Non",
  "45,Atacora,Femme,1350,310000,Non"
), chemin_csv)

d <- import_csv(chemin_csv, name = "exploitants", metadata = meta)
nrow(d@data)
#> [1] 6
```

### Verifier la qualite des donnees

[`quality_report()`](https://rdrr.io/pkg/medata/man/quality_report.html)
ne modifie jamais les donnees – il se contente de les observer :

``` r

qr <- quality_report(d)
qr@summary
#>                    column      type n_missing pct_missing
#> age                   age   integer         0           0
#> region             region character         0           0
#> sexe                 sexe character         0           0
#> rendement       rendement   integer         0           0
#> revenu             revenu   integer         0           0
#> acces_credit acces_credit character         0           0
```

Aucune valeur manquante ici. Si `qr` en avait signale, on pourrait
utiliser `clean_missing(d, strategy = "flag")` pour un simple constat,
ou `strategy = "drop_rows"` pour agir.

## 3. Construire le projet

``` r

p <- me_project(
  name       = "Suivi des exploitants agricoles",
  metadata   = meta,
  datasets   = list(d),
  indicators = list(),
  logframe   = NULL
)
```

## 4. Calculer des indicateurs (`meindicator`)

Une **recette** decrit un indicateur sans encore le calculer : quel
dataset, quelle formule, quelle unite.

``` r

recettes <- list(
  me_indicator_recipe(
    dataset_name = "exploitants", label = "Rendement moyen",
    formula = ~ round(mean(rendement), 1), unit = "kg/ha"
  ),
  me_indicator_recipe(
    dataset_name = "exploitants", label = "Revenu annuel moyen",
    formula = ~ round(mean(revenu), 0), unit = "FCFA"
  )
)

p <- p |> compute_indicators(recipes = recettes)

for (i in p@indicators) cat(i@label, "=", i@value, i@unit, "\n")
#> Rendement moyen = 1541.7 kg/ha 
#> Revenu annuel moyen = 371667 FCFA
```

### Desagreger par groupe

Une moyenne globale peut cacher des ecarts reels. `group_by` calcule
**un indicateur par modalite** plutot qu’une seule valeur :

``` r

recette_desagregee <- list(
  me_indicator_recipe(
    dataset_name = "exploitants", label = "Taux acces credit",
    formula = ~ round(mean(acces_credit == "Oui") * 100, 1), unit = "%",
    group_by = "sexe"
  )
)

p <- p |> compute_indicators(recipes = recette_desagregee)

# Les 2 derniers indicateurs sont les valeurs desagregees par sexe
for (i in tail(p@indicators, 2)) cat(i@label, "=", i@value, i@unit, "\n")
#> Taux acces credit (sexe = Femme) = 33.3 % 
#> Taux acces credit (sexe = Homme) = 66.7 %
```

L’ecart entre hommes et femmes n’aurait jamais ete visible avec un seul
indicateur global.

## 5. Controler la coherence du projet (`mecheck`)

[`run_checks()`](https://rdrr.io/pkg/mecheck/man/run_checks.html)
verifie les relations **entre** les objets d’un projet (pas juste un
dataset isole) : coherence des dates, unicite des labels, indicateurs
bien rattaches a un dataset existant, cadre logique complet le cas
echeant.

``` r

rapport_qualite <- run_checks(p)
rapport_qualite@results[, c("rule", "status")]
#>                            rule status
#> 1              dates_coherentes     OK
#> 2    indicateurs_labels_uniques     OK
#> 3 indicateurs_datasets_presents     OK
#> 4              logframe_complet     OK
me_describe(rapport_qualite)
#> [1] "Controle qualite 'Suivi des exploitants agricoles' : 4/4 regles respectees. Aucun probleme detecte."
```

[`run_checks()`](https://rdrr.io/pkg/mecheck/man/run_checks.html) ne
leve jamais d’erreur – meme si plusieurs regles echouent a la fois, on
obtient un constat complet plutot qu’un arret a la premiere anomalie.
`has_failures(rapport_qualite)` donne une reponse rapide utilisable en
pipeline.

## 6. Generer un rapport (`mereport`)

``` r

chemin_rapport <- tempfile(fileext = ".md")

p |> generate_report(
  path = chemin_rapport,
  narrative = "Premiere synthese des pratiques et revenus des exploitants suivis.",
  check = TRUE
)

cat(readLines(chemin_rapport), sep = "\n")
#> # Suivi des exploitants agricoles
#> 
#> **Organisation :** Ministere de l'Agriculture  
#> **Pays :** Benin  
#> **Responsable :** A. Segue  
#> **Periode :** 2026-01-01 -- 2026-12-31  
#> 
#> ## Indicateurs
#> 
#> | Indicateur | Valeur | Unite |
#> |---|---|---|
#> | Rendement moyen | 1541.7 | kg/ha |
#> | Revenu annuel moyen | 371667 | FCFA |
#> | Taux acces credit (sexe = Femme) | 33.3 | % |
#> | Taux acces credit (sexe = Homme) | 66.7 | % |
#> 
#> ## Controle qualite
#> 
#> Toutes les regles de controle qualite sont respectees.
#> 
#> | Regle | Severite | Statut | Message |
#> |---|---|---|---|
#> | dates_coherentes | error | OK |  |
#> | indicateurs_labels_uniques | warning | OK |  |
#> | indicateurs_datasets_presents | error | OK |  |
#> | logframe_complet | warning | OK |  |
#> 
#> ## Synthese
#> 
#> Premiere synthese des pratiques et revenus des exploitants suivis.
#> 
#> ---
#> _Genere le 2026-08-22T00:26:40+0000 avec mecore 1.0.0 -- 1 dataset(s) source(s)._
```

Avec `check = TRUE`, le rapport integre directement la section controle
qualite de `mecheck`. Avec `block_on_failure = TRUE` en plus,
[`generate_report()`](https://rdrr.io/pkg/mecore/man/generate_report.html)
refuserait meme de produire le fichier si une regle echouait – utile
pour empecher la publication d’un rapport sur des donnees incoherentes.

## 7. Les indicateurs ODD officiels (`mesdg`)

Plutot que d’inventer ses propres definitions d’indicateurs, `mesdg`
expose le registre officiel des Nations Unies (190 indicateurs,
objectifs 1 a 12 integraux) :

``` r

search_sdg_indicators("poverty")[, c("code", "label_en")]
#>     code
#> 1  1.1.1
#> 2  1.2.1
#> 3  1.2.2
#> 11 1.a.1
#>                                                                                                                                         label_en
#> 1  Proportion of the population living below the international poverty line by sex, age, employment status and geographic location (urban/rural)
#> 2                                                                Proportion of population living below the national poverty line, by sex and age
#> 3                    Proportion of men, women and children of all ages living in poverty in all its dimensions according to national definitions
#> 11      Total official development assistance grants that focus on poverty reduction as a share of the recipient country's gross national income
```

[`sdg_indicator()`](https://rdrr.io/pkg/mesdg/man/sdg_indicator.html)
construit directement un indicateur MEverse a partir d’un code ODD, sans
repasser par `me_indicator_recipe` :

``` r

ind_odd <- sdg_indicator(
  "1.2.1", datasets = list(d),
  formula = ~ round(mean(revenu < 300000) * 100, 1),
  value = 40, unit = "%"
)
ind_odd@label
#> [1] "[ODD 1.2.1] Proportion of population living below the national poverty line, by sex and age"
```

## Pour aller plus loin

- `ARCHITECTURE.md` (dans le depot `mecore`) documente en detail chaque
  decision de conception et l’historique complet du projet.
- Chaque package a son propre `README.md` avec des exemples cibles.
- [`mecore::export_logframe_xlsx()`](https://rdrr.io/pkg/mecore/man/export_logframe_xlsx.html)
  /
  [`import_logframe_xlsx()`](https://rdrr.io/pkg/mecore/man/import_logframe_xlsx.html)
  /
  [`attach_indicator()`](https://rdrr.io/pkg/mecore/man/attach_indicator.html)
  permettent d’echanger un cadre logique avec les gabarits Excel
  habituels des bailleurs.
