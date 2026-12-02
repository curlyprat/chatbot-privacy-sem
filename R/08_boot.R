# 08_boot.R  --  one bootstrap run for the revised main model
# Every draw is saved with a flag: failed, converged but not admissible, or clean.
# Both the "all converged" and the "clean only" intervals come from THIS run,
# so the comparison is not mixed up with run-to-run noise.
# Standardized (std.all) and unstandardized values are both saved.
# Run from the Project folder:  Rscript R/08_boot.R   (about an hour on 2 cores)

source("R/models.R")
g <- substr(w_items, 3, 4)
pairs_dom <- paste0("  ", w_items, " ~~ r", g, "*", sub("^w_", "s_", w_items), collapse = "\n")
model <- paste(meas, pairs_dom, struct_new)
labs <- c("a", "b", "c", "indirect", "total")

fitb <- function(data) sem(model, data = data, ordered = ord, estimator = "DWLS",
                           std.lv = TRUE, parameterization = "theta", se = "none", test = "none",
                           control = list(iter.max = 3000))
admissible <- function(f) {
  ok <- tryCatch(suppressWarnings(lavInspect(f, "post.check")), error = function(e) FALSE)
  th <- lavInspect(f, "est")$theta
  ok && min(eigen(cov2cor(th), only.values = TRUE)$values) > 0
}
grab <- function(f) {
  pe <- parameterEstimates(f, se = FALSE); st <- standardizedSolution(f, se = FALSE)
  c(setNames(sapply(labs, function(l) pe$est[pe$label == l][1]), paste0(labs, "_u")),
    setNames(sapply(labs, function(l) st$est.std[st$label == l][1]), paste0(labs, "_s")))
}

set.seed(588)
B <- as.integer(Sys.getenv("BOOT", "1000"))
idx <- lapply(1:B, function(i) sample(nrow(u), replace = TRUE))
one <- function(i) {
  f <- try(suppressWarnings(fitb(u[idx[[i]], ])), silent = TRUE)
  if (inherits(f, "try-error") || !lavInspect(f, "converged"))
    return(c(setNames(rep(NA, 10), c(paste0(labs, "_u"), paste0(labs, "_s"))), ok = NA))
  c(grab(f), ok = as.numeric(admissible(f)))
}
# run in chunks of 50 draws and save each chunk, so a stopped run can pick up where it left off
dir.create("output/boot2_chunks", showWarnings = FALSE)
t0 <- Sys.time(); done_now <- 0
max_chunks <- as.integer(Sys.getenv("MAXCHUNKS", "1000"))
for (k in seq(1, B, by = 50)) {
  fn <- sprintf("output/boot2_chunks/chunk_%04d.rds", k)
  if (file.exists(fn)) next
  if (done_now >= max_chunks) { cat("stopping early; rerun to continue\n"); quit(save = "no") }
  done_now <- done_now + 1
  ids <- k:min(B, k + 49)
  ch <- do.call(rbind, parallel::mclapply(ids, one, mc.cores = parallel::detectCores(), mc.preschedule = FALSE))
  saveRDS(ch, fn); cat("draws", min(ids), "-", max(ids), "done at", format(Sys.time() - t0), "\n")
}
draws <- do.call(rbind, lapply(sort(list.files("output/boot2_chunks", full.names = TRUE)), readRDS))
print(Sys.time() - t0)
saveRDS(draws, "output/boot2_draws.rds")

failed <- sum(is.na(draws[, "ok"])); inadm <- sum(draws[, "ok"] == 0, na.rm = TRUE)
clean <- sum(draws[, "ok"] == 1, na.rm = TRUE)
cat("failed:", failed, " converged but not admissible:", inadm, " clean:", clean, "\n")
writeLines(sprintf("failed %d; converged but not admissible %d; clean %d (of %d)", failed, inadm, clean, B),
           "output/boot2_counts.txt")

full <- fitb(u); est <- grab(full)
ci <- function(x) quantile(x, c(.025, .975), na.rm = TRUE)
out <- do.call(rbind, lapply(names(est), function(p) {
  a <- ci(draws[!is.na(draws[, "ok"]), p]); k <- ci(draws[which(draws[, "ok"] == 1), p])
  data.frame(param = p, estimate = est[[p]], all_lo = a[1], all_hi = a[2], clean_lo = k[1], clean_hi = k[2])
}))
print(out, digits = 3, row.names = FALSE)
write.csv(out, "output/boot2_ci.csv", row.names = FALSE)
