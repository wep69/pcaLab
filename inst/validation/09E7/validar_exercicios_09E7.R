# Static inventory and R syntax checks; no automatic execution of tutorial recipes.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
root <- normalizePath(args[[1]], mustWork = TRUE)
stopifnot(as.character(utils::packageVersion("pcaLab")) == "0.8.0.9026")
ledger <- read.csv(file.path(root, "inst", "validation", "09E7", "exercise_inventory_09E7.csv"), stringsAsFactors = FALSE)
stopifnot(nrow(ledger) == 200L, length(unique(ledger$id)) == 200L,
          length(unique(ledger$chapter)) == 40L, all(table(ledger$chapter) == 5L),
          all(nzchar(ledger$question)), all(nzchar(ledger$solution)),
          all(file.exists(file.path(root, "vignettes", unique(ledger$source)))))
recipes <- list.files(file.path(root, "inst", "validation", "editorial09BR11", "scripts"),
                     pattern = "^v[0-9][0-9]-.*[.]R$", full.names = TRUE)
stopifnot(length(recipes) == 40L)
parsed <- vapply(recipes, function(f) !inherits(try(parse(file = f), silent = TRUE), "try-error"), logical(1))
print(data.frame(file = basename(recipes), parse_ok = unname(parsed)))
print(sessionInfo())
stopifnot(all(parsed))
message("Inventory and recipe syntax checks passed. Exercise execution and scientific review are still required.")
