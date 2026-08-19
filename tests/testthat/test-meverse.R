test_that("les 6 packages MEverse sont bien attaches par library(meverse)", {
  attaches <- search()
  for (pkg in c("mecore", "medata", "meindicator", "mecheck", "mereport", "mesdg")) {
    expect_true(paste0("package:", pkg) %in% attaches,
                info = sprintf("%s n'est pas attache", pkg))
  }
})

test_that("le pipeline complet fonctionne apres un seul library(meverse)", {
  meta <- me_metadata(project_name = "p", organization = "o", country = "c", donor = "d",
    manager = "m", start_date = Sys.Date(), end_date = Sys.Date() + 1,
    version = "0.1", description = "d", objectives = "o", sdgs = character(0))
  d <- me_dataset(name = "d1", data = data.frame(x = c(1, 2, 3)), metadata = meta)
  p <- me_project(name = "p", metadata = meta, datasets = list(d), indicators = list(), logframe = NULL)

  rec <- list(me_indicator_recipe(dataset_name = "d1", label = "Moyenne", formula = ~ mean(x), unit = "u"))
  p <- p |> compute_indicators(recipes = rec)

  rapport <- run_checks(p)
  expect_false(has_failures(rapport))

  expect_equal(nrow(list_sdg_goals()), 17)

  chemin <- tempfile(fileext = ".md")
  p |> generate_report(path = chemin, check = TRUE)
  expect_true(file.exists(chemin))
})
