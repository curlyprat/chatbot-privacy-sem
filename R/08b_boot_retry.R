# 08b_boot_retry.R  --  refit the bootstrap draws that failed in 08_boot.R
# Why: the failed draws were optimizer stops (nlminb "false convergence"), not
# impossible data. Refitting the same resamples with the BFGS optimizer usually
# converges. Same seed, so draw i is the same resample as in 08_boot.R.
# Run from the Project folder after 08_boot.R:  Rscript R/08b_boot_retry.R

source("R/models.R")
g <- substr(w_items, 3, 4)
pairs_dom <- paste0("  ", w_items, " ~~ r", g, "*", sub("^w_", "s_", w_items), collapse = "\n")
model <- paste(meas, pairs_dom, struct_new)
labs <- c("a", "b", "c", "indirect", "total")
fitb <- function(data, method = "nlminb") sem(model, data = data, ordered = ord, estimator = "DWLS",
  std.lv = TRUE, parameterization = "theta", se = "none", test = "none", optim.method = method)
admissible <- function(f) {
  ok <- tryCatch(suppressWarnings(lavInspect(f, "post.check")), error = function(e) FALSE)
  ok && min(eigen(cov2cor(lavInspect(f, "est")$theta), only.values = TRUE)$values) > 0
}
grab <- function(f) {
  pe <- parameterEstimates(f, se = FALSE); st <- standardizedSolution(f, se = FALSE)
  c(setNames(sapply(labs, function(l) pe$est[pe$label == l][1]), paste0(labs, "_u")),
    setNames(sapply(labs, function(l) st$est.std[st$label == l][1]), paste0(labs, "_s")))
}

# check: both optimizers give the same answer on the full sample
f1 <- fitb(u); f2 <- fitb(u, "BFGS")
cat("max difference nlminb vs BFGS on full data:", signif(max(abs(grab(f1) - grab(f2))), 3), "\n")

set.seed(588)
B <- 1000
idx <- lapply(1:B, function(i) sample(nrow(u), replace = TRUE))
draws <- readRDS("output/boot2_draws.rds")
fl <- which(is.na(draws[, "ok"]))
cat("refitting", length(fl), "failed draws with BFGS\n")
one <- function(i) {
  f <- try(suppressWarnings(fitb(u[idx[[i]], ], "BFGS")), silent = TRUE)
  if (inherits(f, "try-error") || !lavInspect(f, "converged")) return(rep(NA, 11))
  c(grab(f), ok = as.numeric(admissible(f)))
}
re <- do.call(rbind, parallel::mclapply(fl, one, mc.cores = parallel::detectCores(), mc.preschedule = FALSE))
draws[fl, ] <- re
saveRDS(draws, "output/boot2_draws_final.rds")

failed <- sum(is.na(draws[, "ok"])); inadm <- sum(draws[, "ok"] == 0, na.rm = TRUE)
clean <- sum(draws[, "ok"] == 1, na.rm = TRUE)
cat("after retry -- failed:", failed, " converged but not admissible:", inadm, " clean:", clean, "\n")
writeLines(sprintf("failed %d; converged but not admissible %d; clean %d (of %d); %d first-pass failures refitted with BFGS",
                   failed, inadm, clean, B, length(fl)), "output/boot2_counts.txt")
est <- grab(f1)
ci <- function(x) quantile(x, c(.025, .975), na.rm = TRUE)
out <- do.call(rbind, lapply(names(est), function(p) {
  a <- ci(draws[!is.na(draws[, "ok"]), p]); k <- ci(draws[which(draws[, "ok"] == 1), p])
  data.frame(param = p, estimate = est[[p]], all_lo = a[1], all_hi = a[2], clean_lo = k[1], clean_hi = k[2])
}))
print(out, digits = 3, row.names = FALSE)
write.csv(out, "output/boot2_ci.csv", row.names = FALSE)
