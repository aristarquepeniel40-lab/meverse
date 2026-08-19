library(meverse)

cat("--- Verification : les 6 packages sont attaches ---\n")
attaches <- search()
for (pkg in c("mecore", "medata", "meindicator", "mecheck", "mereport", "mesdg")) {
  present <- paste0("package:", pkg) %in% attaches
  cat(sprintf("%-15s : %s\n", pkg, if (present) "OK" else "MANQUANT"))
  stopifnot(present)
}

cat("\n--- Pipeline complet, sans autre library() ---\n")
meta <- me_metadata(
  project_name = "Test meverse", organization = "o", country = "Benin",
  donor = "d", manager = "m", start_date = as.Date("2026-01-01"), end_date = as.Date("2026-12-31"),
  version = "0.1", description = "Test du meta-package", objectives = "o", sdgs = character(0)
)
d <- me_dataset(name = "d1", data = data.frame(rendement = c(1200, 2400, 1800)), metadata = meta)
p <- me_project(name = "Test meverse", metadata = meta, datasets = list(d), indicators = list(), logframe = NULL)

rec <- list(me_indicator_recipe(dataset_name = "d1", label = "Rendement moyen", formula = ~ mean(rendement), unit = "kg/ha"))
p <- p |> compute_indicators(recipes = rec)

rapport <- run_checks(p)
cat(me_describe(rapport), "\n")
stopifnot(!has_failures(rapport))

goals <- list_sdg_goals()
stopifnot(nrow(goals) == 17)

chemin <- tempfile(fileext = ".md")
p |> generate_report(path = chemin, check = TRUE)
stopifnot(file.exists(chemin))

cat("\nTOUS LES TESTS MEVERSE PASSENT.\n")
