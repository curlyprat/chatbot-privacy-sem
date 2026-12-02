# 06_boot_check.R  --  look closely at the bootstrap draws
# Question: 23 draws failed and 57 were "non-admissible". Do those draws change
# the confidence intervals? We save every draw and compare intervals with and
# without the non-admissible ones.
# Run from the Project folder:  Rscript R/06_boot_check.R   (about 25 minutes)

library(lavaan)
d <- readRDS("output/clean.rds")
u <- subset(d, uses_service)
source("R/collapse.R")
s_items <- grep("^s_", names(u), value = TRUE)
w_items <- grep("^w_", names(u), value = TRUE)
c_items <- c("coll1", "coll2", "coll3", "coll4")
u <- collapse_items(u, c(s_items, w_items, c_items), min_n = 10)$data
w <- function(p, g) paste0(p, g, 1:5, collapse = " + ")
model <- paste0(sprintf("
  COLL  =~ coll1 + coll2 + coll3 + coll4
  W_ID =~ %s
  W_LH =~ %s
  W_PE =~ %s
  W_SO =~ %s
  WORRY =~ W_ID + W_LH + W_PE + W_SO
  S_ID =~ %s
  S_LH =~ %s
  S_PE =~ %s
  S_SO =~ %s
  SHARE =~ S_ID + S_LH + S_PE + S_SO
  w_id1 ~~ w_id2
  w_lh2 ~~ w_pe2
  s_lh2 ~~ s_pe2
", w("w_", "id"), w("w_", "lh"), w("w_", "pe"), w("w_", "so"),
   w("s_", "id"), w("s_", "lh"), w("s_", "pe"), w("s_", "so")), "
  WORRY ~ a*COLL
  SHARE ~ b*WORRY + c*COLL + freq
  indirect := a*b
  total    := c + a*b
")
ord <- c(s_items, w_items, c_items)
fit <- sem(model, data = u, ordered = ord, estimator = "DWLS", std.lv = TRUE)

# one bootstrap draw: refit on a resample, return a, b, c, indirect, total and
# whether the solution is admissible (no negative variances, positive definite)
set.seed(588)
B <- 1000
one <- function(i) {
  idx <- sample(nrow(u), replace = TRUE)
  f <- try(suppressWarnings(sem(model, data = u[idx, ], ordered = ord,
                                estimator = "DWLS", std.lv = TRUE)), silent = TRUE)
  if (inherits(f, "try-error") || !lavInspect(f, "converged")) return(c(a = NA, b = NA, c = NA, indirect = NA, total = NA, ok = NA))
  pe <- parameterEstimates(f)
  g <- function(l) pe$est[pe$label == l]
  adm <- tryCatch(suppressWarnings(lavInspect(f, "post.check")), error = function(e) FALSE)
  c(a = g("a"), b = g("b"), c = g("c"), indirect = g("indirect"), total = g("total"), ok = as.numeric(adm))
}
t0 <- Sys.time()
draws <- do.call(rbind, parallel::mclapply(1:B, one, mc.cores = 4))
print(Sys.time() - t0)
saveRDS(draws, "output/boot_draws.rds")

failed <- sum(is.na(draws[, "ok"]))
inadm  <- sum(draws[, "ok"] == 0, na.rm = TRUE)
clean  <- sum(draws[, "ok"] == 1, na.rm = TRUE)
cat("failed:", failed, " converged but non-admissible:", inadm, " clean:", clean, "\n")

ci <- function(x) round(quantile(x, c(.025, .975), na.rm = TRUE), 3)
est <- parameterEstimates(fit); e <- function(l) round(est$est[est$label == l], 3)
out <- do.call(rbind, lapply(c("a", "b", "c", "indirect", "total"), function(p) {
  allc <- ci(draws[!is.na(draws[, "ok"]), p])
  cl   <- ci(draws[which(draws[, "ok"] == 1), p])
  data.frame(param = p, estimate = e(p),
             all_converged_lo = allc[1], all_converged_hi = allc[2],
             admissible_only_lo = cl[1], admissible_only_hi = cl[2])
}))
print(out, row.names = FALSE)
write.csv(out, "output/boot_check.csv", row.names = FALSE)
writeLines(sprintf("failed %d; converged but non-admissible %d; clean %d (of %d)", failed, inadm, clean, B),
           "output/boot_check_counts.txt")
