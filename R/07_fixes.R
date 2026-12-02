# 07_fixes.R  --  revised main model and every check from the second methods review
# Run from the Project folder:  Rscript R/07_fixes.R
# Writes output/fix_*.csv and output/07_fixes_log.txt

source("R/models.R")
sink("output/07_fixes_log.txt", split = TRUE)
g <- substr(w_items, 3, 4)
pairs_dom <- paste0("  ", w_items, " ~~ r", g, "*", sub("^w_", "s_", w_items), collapse = "\n")
labs <- c("a", "b", "c", "indirect", "total")
th_eig <- function(f) tryCatch({th <- lavInspect(f, "est")$theta; dg <- diag(th)
  if (any(dg <= 0)) return(-1); min(eigen(cov2cor(th), only.values = TRUE)$values)}, error = function(e) NA)
okfit <- function(f) isTRUE(lavInspect(f, "post.check")) && isTRUE(th_eig(f) > 0)
paths <- function(f) {
  st <- standardizedSolution(f)
  sapply(labs, function(l) st$est.std[st$label == l][1])
}
fitrow <- function(name, f, note = "") {
  fmv <- fitMeasures(f, fm); p <- paths(f)
  data.frame(model = name, a = p["a"], b = p["b"], c = p["c"], indirect = p["indirect"],
             total = p["total"], chisq = fmv["chisq.scaled"], df = fmv["df.scaled"],
             cfi_scaled = fmv["cfi.scaled"], rmsea_scaled = fmv["rmsea.scaled"],
             cfi_robust = fmv["cfi.robust"], rmsea_robust = fmv["rmsea.robust"],
             srmr = fmv["srmr"], admissible = okfit(f), note = note, row.names = NULL)
}

# ---------------------------------------------------------------- 1. main model
cat("\n=== 1. Revised main model ===\n")
main <- fitsem(paste(meas, pairs_dom, struct_new), parameterization = "theta")
print(round(fitMeasures(main, fm), 3))
cat("admissible:", okfit(main), " smallest residual-matrix eigenvalue:", round(th_eig(main), 3), "\n")
st <- standardizedSolution(main)
sp <- subset(st, op %in% c("~", ":="))[, c("lhs", "op", "rhs", "label", "est.std", "se", "pvalue", "ci.lower", "ci.upper")]
print(sp, digits = 3); write.csv(sp, "output/fix_main_paths_std.csv", row.names = FALSE)
r2 <- lavInspect(main, "r2")[c("COLL", "WORRY", "SHARE")]; print(round(r2, 3))
write.csv(t(round(r2, 3)), "output/fix_main_r2.csv", row.names = FALSE)
pe <- parameterEstimates(main)
pr <- unique(subset(pe, grepl("^r(id|lh|pe|so)$", label))[, c("label", "est", "ci.lower", "ci.upper", "pvalue")])
cat("\nMatched worry-sharing residual correlations (one per data group):\n"); print(pr, digits = 3)
write.csv(pr, "output/fix_pair_correlations.csv", row.names = FALSE)
ld <- subset(st, op == "=~")
rng <- aggregate(est.std ~ lhs, ld, function(x) sprintf("%.2f-%.2f", min(x), max(x)))
print(rng); write.csv(subset(ld, TRUE, c(lhs, rhs, est.std)), "output/fix_main_loadings.csv", row.names = FALSE)
saveRDS(main, "output/fix_main.rds")
rr <- lavResiduals(main); rc <- if (!is.null(rr$cov)) rr$cov else rr$res.cov
big <- sum(abs(rc[upper.tri(rc)]) > .10)
cat("Residual correlations above .10:", big, "of", sum(upper.tri(rc)), "\n")
writeLines(paste(big, sum(upper.tri(rc))), "output/fix_main_bigres.txt")

# --------------------------------------------- 2. why the robust indices are missing
cat("\n=== 2. Sample polychoric matrix ===\n")
R <- lavInspect(main, "sampstat")$res.cov
cat("smallest eigenvalue of the 260-user polychoric matrix:", round(min(eigen(R, only.values = TRUE)$values), 3), "\n")

# robust fit for each half on its own (each half's matrix is checked too)
cat("\n=== 2b. Robust fit of each part, 260 users ===\n")
w_ord <- c(w_items, c_items); s_ord <- s_items
part_c <- cfa(sprintf("COLL =~ coll1 + coll2 + coll3 + coll4
  W_ID =~ %s
  W_LH =~ %s
  W_PE =~ %s
  W_SO =~ %s
  WORRY =~ W_ID + W_LH + W_PE + W_SO", w("w_", "id"), w("w_", "lh"), w("w_", "pe"), w("w_", "so")),
  data = u, ordered = w_ord, estimator = "WLSMV", std.lv = TRUE)
part_s <- cfa(sprintf("S_ID =~ %s
  S_LH =~ %s
  S_PE =~ %s
  S_SO =~ %s
  SHARE =~ S_ID + S_LH + S_PE + S_SO", w("s_", "id"), w("s_", "lh"), w("s_", "pe"), w("s_", "so")),
  data = u, ordered = s_ord, estimator = "WLSMV", std.lv = TRUE)
parts <- rbind(concern_24_items = fitMeasures(part_c, fm), sharing_20_items = fitMeasures(part_s, fm))
for (nm in c("part_c", "part_s")) {
  Rp <- lavInspect(get(nm), "sampstat")$cov
  cat(nm, "smallest eigenvalue:", round(min(eigen(Rp, only.values = TRUE)$values), 3), "\n")
}
print(round(parts, 3)); write.csv(round(parts, 3), "output/fix_parts_fit.csv")

# ------------------------------------------- 3. measurement in users vs non-users
cat("\n=== 3. Concern measures: users vs everyone else ===\n")
d$grp <- ifelse(d$uses_service, "user", "other")
dd <- collapse_items(d, w_ord, min_n = 10)$data
cmod <- sprintf("COLL =~ coll1 + coll2 + coll3 + coll4
  W_ID =~ %s
  W_LH =~ %s
  W_PE =~ %s
  W_SO =~ %s
  WORRY =~ W_ID + W_LH + W_PE + W_SO", w("w_", "id"), w("w_", "lh"), w("w_", "pe"), w("w_", "so"))
inv <- try({
  conf <- cfa(cmod, data = dd, ordered = w_ord, group = "grp", estimator = "WLSMV",
              parameterization = "theta")
  thr  <- cfa(cmod, data = dd, ordered = w_ord, group = "grp", estimator = "WLSMV",
              parameterization = "theta", group.equal = "thresholds")
  scal <- cfa(cmod, data = dd, ordered = w_ord, group = "grp", estimator = "WLSMV",
              parameterization = "theta", group.equal = c("thresholds", "loadings"))
  print(lavTestLRT(conf, thr, scal))
  tab <- rbind(configural = fitMeasures(conf, fm), thresholds = fitMeasures(thr, fm),
               thresholds_loadings = fitMeasures(scal, fm))
  print(round(tab[, c("chisq.scaled", "df.scaled", "cfi.scaled", "rmsea.scaled", "cfi.robust", "rmsea.robust")], 3))
  write.csv(round(tab, 3), "output/fix_invariance.csv")
  capture.output(print(lavTestLRT(conf, thr, scal)), file = "output/fix_invariance_lrt.txt")
})
cat("group sizes:", table(dd$grp), "\n")

# ------------------------------------- 4. equivalent model with the a arrow reversed
cat("\n=== 4. Reversed a arrow ===\n")
rev <- fitsem(paste(meas, pairs_dom, struct_rev), parameterization = "theta")
cat("chi-square main / reversed:", round(fitMeasures(main, "chisq.scaled"), 2), "/",
    round(fitMeasures(rev, "chisq.scaled"), 2), " df:", fitMeasures(main, "df"), "/", fitMeasures(rev, "df"), "\n")
sr <- subset(standardizedSolution(rev), op %in% c("~", ":="))[, c("lhs", "rhs", "label", "est.std", "ci.lower", "ci.upper", "pvalue")]
print(sr, digits = 3); write.csv(sr, "output/fix_reversed.csv", row.names = FALSE)

# -------------------------------------------- 5. second-order vs correlated groups
cat("\n=== 5. One overall factor vs four correlated groups ===\n")
first <- gsub("  WORRY =~ W_ID \\+ W_LH \\+ W_PE \\+ W_SO\n|  SHARE =~ S_ID \\+ S_LH \\+ S_PE \\+ S_SO\n", "", meas)
fo <- fitsem(paste(first, pairs_dom, "\n COLL ~ freq\n W_ID + W_LH + W_PE + W_SO + S_ID + S_LH + S_PE + S_SO ~ freq + COLL\n"),
             parameterization = "theta")
cat("first-order admissible:", okfit(fo), "\n")
print(lavTestLRT(fo, main))
capture.output(print(lavTestLRT(fo, main)), file = "output/fix_secondorder_lrt.txt")
# matched-group paths: sharing in each group on worry about the same group
dm <- fitsem(paste(first, pairs_dom, "
  COLL ~ freq
  W_ID + W_LH + W_PE + W_SO ~ COLL + freq
  S_ID ~ W_ID + COLL + freq
  S_LH ~ W_LH + COLL + freq
  S_PE ~ W_PE + COLL + freq
  S_SO ~ W_SO + COLL + freq
  W_ID ~~ W_LH + W_PE + W_SO
  W_LH ~~ W_PE + W_SO
  W_PE ~~ W_SO
  S_ID ~~ S_LH + S_PE + S_SO
  S_LH ~~ S_PE + S_SO
  S_PE ~~ S_SO
"), parameterization = "theta")
cat("domain model admissible:", okfit(dm), "\n")
dp <- subset(standardizedSolution(dm), op == "~" & grepl("^S_", lhs) & grepl("^W_", rhs))[, c("lhs", "rhs", "est.std", "ci.lower", "ci.upper", "pvalue")]
dp$p_holm <- p.adjust(dp$pvalue, "holm"); print(dp, digits = 3)
write.csv(dp, "output/fix_domain_paths.csv", row.names = FALSE)

# ------------------------------------------------------------- 6. sensitivity table
cat("\n=== 6. Sensitivity models (same 260 people) ===\n")
pairs_eq <- paste0("  ", w_items, " ~~ r*", sub("^w_", "s_", w_items), collapse = "\n")
mlr_main <- sem(paste(meas, pairs_dom, struct_new), data = u_raw, estimator = "MLR", std.lv = TRUE)
mlr_fm <- fitMeasures(mlr_main, c("cfi.robust", "rmsea.robust", "srmr"))
sens <- rbind(
  fitrow("Revised main model", main),
  fitrow("Original categories", fitsem(paste(meas, pairs_dom, struct_new), data = u_raw, parameterization = "theta")),
  fitrow("One shared pair correlation", fitsem(paste(meas, pairs_eq, struct_new), parameterization = "theta")),
  fitrow("Each pair free", fitsem(paste(meas, pairs, struct_new), parameterization = "theta")),
  fitrow("Old links instead of pairs", fitsem(paste(meas, errcov, struct_new), parameterization = "theta")),
  fitrow("No usage frequency", fitsem(paste(meas, pairs_dom, gsub(" \\+ freq|  COLL  ~ freq\n", "", struct_new)), parameterization = "theta")),
  fitrow("Old model (first version)", fitsem(paste(meas, errcov, struct_old))),
  fitrow("Numeric answers, MLR", mlr_main, "fit on a different scale; not comparable")
)
sens$cfi_robust[nrow(sens)] <- mlr_fm["cfi.robust"]; sens$rmsea_robust[nrow(sens)] <- mlr_fm["rmsea.robust"]
sens$cfi_scaled[nrow(sens)] <- NA; sens$rmsea_scaled[nrow(sens)] <- NA
print(sens, digits = 3)
write.csv(sens, "output/fix_sensitivity.csv", row.names = FALSE)

# ------------------------------------------------------------- 7. descriptives
cat("\n=== 7. Descriptives, all on the 260 users ===\n")
grpn <- c(id = "Identifiers", lh = "Health / lifestyle", pe = "Personal traits", so = "Living circumstances")
desc <- do.call(rbind, lapply(names(grpn), function(k) data.frame(group = grpn[k],
  mean_worry_users = round(mean(rowMeans(u_raw[, paste0("w_", k, 1:5)])), 2),
  mean_worry_all422 = round(mean(rowMeans(d[, paste0("w_", k, 1:5)])), 2),
  ever_shared_users = round(mean(unlist(u_raw[, paste0("s_", k, 1:5)]) >= 2), 3))))
print(desc, row.names = FALSE); write.csv(desc, "output/fix_descriptives.csv", row.names = FALSE)
cat("credentials: worry (users)", round(mean(u_raw$w_id2), 2), " ever shared", round(mean(u_raw$s_id2 >= 2), 2),
    "; job/education ever shared", round(mean(u_raw$s_so3 >= 2), 2), "\n")
cat("usage frequency vs collection concern (Spearman):",
    round(cor(u_raw$freq, rowMeans(u_raw[, c_items]), method = "spearman"), 3), "\n")
sink()
