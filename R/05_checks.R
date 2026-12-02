# 05_checks.R  --  descriptives and robustness checks for the talk
# Run from the Project folder:  Rscript R/05_checks.R

library(lavaan)
d <- readRDS("output/clean.rds")
u <- subset(d, uses_service)
grp <- c(id = "IDs", lh = "Health", pe = "Traits", so = "Living")

# ---- 1. Descriptives: worry (everyone) and sharing (users) by data group ----
desc <- do.call(rbind, lapply(names(grp), function(g) {
  w <- rowMeans(d[, paste0("w_", g, 1:5)])
  s <- u[, paste0("s_", g, 1:5)]
  data.frame(group = grp[g],
             mean_worry_1to5 = round(mean(w), 2),
             pct_extremely_or_very = round(100 * mean(unlist(d[, paste0("w_", g, 1:5)]) >= 4), 1),
             pct_users_ever_shared = round(100 * mean(unlist(s) >= 2), 1))
}))
print(desc, row.names = FALSE)
write.csv(desc, "output/descriptives_by_group.csv", row.names = FALSE)

# item level: most and least worried / shared
iw <- sort(colMeans(d[, grep("^w_", names(d))]), decreasing = TRUE)
is <- sort(colMeans(u[, grep("^s_", names(u))] >= 2), decreasing = TRUE)
cat("\nMost worried items:\n"); print(round(head(iw, 3), 2)); print(round(tail(iw, 3), 2))
cat("\nMost shared items (share of users who ever shared):\n"); print(round(head(is, 3), 2)); print(round(tail(is, 3), 2))
cat("\nUsage frequency (users):\n"); print(table(u$freq))

# ---- 2. Robustness checks for the structural model ----
source("R/collapse.R")
s_items <- grep("^s_", names(u), value = TRUE)
w_items <- grep("^w_", names(u), value = TRUE)
c_items <- c("coll1", "coll2", "coll3", "coll4")
um <- collapse_items(u, c(s_items, w_items, c_items), min_n = 10)$data
w <- function(p, g) paste0(p, g, 1:5, collapse = " + ")
meas <- sprintf("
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
", w("w_", "id"), w("w_", "lh"), w("w_", "pe"), w("w_", "so"),
   w("s_", "id"), w("s_", "lh"), w("s_", "pe"), w("s_", "so"))
errcov <- "\n  w_id1 ~~ w_id2\n  w_lh2 ~~ w_pe2\n  s_lh2 ~~ s_pe2\n"
struct <- "
  WORRY ~ a*COLL
  SHARE ~ b*WORRY + c*COLL + freq
  indirect := a*b
"
ord <- c(s_items, w_items, c_items)
fm <- c("cfi.scaled", "rmsea.scaled", "srmr", "cfi.robust", "rmsea.robust")

run <- function(name, model, data, ...) {
  f <- sem(model, data = data, std.lv = TRUE, ...)
  pe <- standardizedSolution(f)
  get <- function(l) pe[pe$label == l, ]
  out <- data.frame(check = name,
    a = round(get("a")$est.std, 2), b = round(get("b")$est.std, 2),
    b_p = signif(get("b")$pvalue, 2), c = round(get("c")$est.std, 2),
    c_p = signif(get("c")$pvalue, 2), indirect = round(get("indirect")$est.std, 2),
    indirect_p = signif(get("indirect")$pvalue, 2))
  fmv <- fitMeasures(f)
  cfi <- if (!is.na(fmv["cfi.scaled"])) fmv["cfi.scaled"] else fmv["cfi.robust"]
  rmsea <- if (!is.na(fmv["rmsea.scaled"])) fmv["rmsea.scaled"] else fmv["rmsea.robust"]
  out$CFI <- round(unname(cfi), 3); out$RMSEA <- round(unname(rmsea), 3); out$SRMR <- round(unname(fmv["srmr"]), 3)
  out
}
res <- rbind(
  run("Main model (WLSMV, merged categories)", paste(meas, errcov, struct), um, ordered = ord, estimator = "WLSMV"),
  run("Original categories (not merged)", paste(meas, errcov, struct), u, ordered = ord, estimator = "WLSMV"),
  run("No error covariances", paste(meas, struct), um, ordered = ord, estimator = "WLSMV"),
  run("MLR, items as continuous", paste(meas, errcov, struct), u, estimator = "MLR"),
  run("Without usage control", paste(meas, errcov, sub("+ freq", "", struct, fixed = TRUE)), um, ordered = ord, estimator = "WLSMV")
)
print(res, row.names = FALSE)
write.csv(res, "output/robustness.csv", row.names = FALSE)
