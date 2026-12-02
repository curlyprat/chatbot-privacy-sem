# 03_sem.R  --  Part 2 (Open Problem 10.2, the privacy paradox)
# Question: among people who use chatbot services, does privacy concern
# predict how much personal data they actually share with chatbots?
# Sample: chatbot-service users only (non-users never saw the sharing questions).
# Run from the Project folder:  Rscript R/03_sem.R

library(lavaan)
d <- readRDS("output/clean.rds")
u <- subset(d, uses_service)
cat("Users:", nrow(u), "\n")
set.seed(588)

s_items <- grep("^s_", names(u), value = TRUE)
w_items <- grep("^w_", names(u), value = TRUE)
c_items <- c("coll1", "coll2", "coll3", "coll4")

cat("Missing sharing answers per item:\n"); print(colSums(is.na(u[, s_items])))
cat("\nSharing answer counts (1 = never ... 5 = usually):\n")
print(sapply(u[, s_items], function(x) table(factor(x, levels = 1:5))))

# merge answer categories chosen by fewer than 10 users (see R/collapse.R for why)
source("R/collapse.R")
cl <- collapse_items(u, c(s_items, w_items, c_items), min_n = 10)
u <- cl$data
cat("\nItems with merged categories (number of categories before -> after):\n")
print(cl$report, row.names = FALSE)
write.csv(cl$report, "output/collapsed_items.csv", row.names = FALSE)

# usage frequency as a control (more use -> more chances to share).
# Coded 1 = a few times a year ... 5 = multiple times a day (see 01_clean.R).
# It is an observed exogenous variable, treated as numeric.
print(table(u$freq, useNA = "ifany"))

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
  # error covariances carried over from Part 1 (same content reasons)
  w_id1 ~~ w_id2
  w_lh2 ~~ w_pe2
  # same mental-health pair for the sharing items
  s_lh2 ~~ s_pe2
", w("w_", "id"), w("w_", "lh"), w("w_", "pe"), w("w_", "so"),
   w("s_", "id"), w("s_", "lh"), w("s_", "pe"), w("s_", "so"))

struct <- "
  WORRY ~ a*COLL
  SHARE ~ b*WORRY + c*COLL + freq
  indirect := a*b
  total    := c + a*b
"
model <- paste(meas, struct)

ord <- c(s_items, w_items, c_items)
fit <- sem(model, data = u, ordered = ord, estimator = "WLSMV", std.lv = TRUE)

fm <- c("chisq.scaled", "df.scaled", "pvalue.scaled", "cfi.scaled", "tli.scaled",
        "rmsea.scaled", "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled", "srmr")
print(round(fitMeasures(fit, fm), 3))
write.csv(t(round(fitMeasures(fit, fm), 3)), "output/sem_fit.csv", row.names = FALSE)
cat("n used:", lavInspect(fit, "nobs"), "\n")

std <- standardizedSolution(fit)
paths <- subset(std, op %in% c("~", ":="))[, c("lhs", "op", "rhs", "label", "est.std", "se", "pvalue", "ci.lower", "ci.upper")]
print(paths, digits = 3)
write.csv(paths, "output/sem_paths_std.csv", row.names = FALSE)
write.csv(subset(std, op == "=~"), "output/sem_loadings.csv", row.names = FALSE)
r2 <- lavInspect(fit, "r2")[c("WORRY", "SHARE")]
print(round(r2, 3)); write.csv(t(round(r2, 3)), "output/sem_r2.csv", row.names = FALSE)

mi <- modindices(fit, sort. = TRUE, maximum.number = 15)
print(mi[, c("lhs", "op", "rhs", "mi", "sepc.all")])
write.csv(mi, "output/sem_modindices.csv", row.names = FALSE)

saveRDS(fit, "output/sem_fit.rds")

# ---- percentile bootstrap for the indirect effect (Lecture 10) ----
B <- as.integer(Sys.getenv("BOOT", "500"))
cat("\nBootstrapping", B, "draws...\n")
t0 <- Sys.time()
# lavaan needs estimator = "DWLS" for bootstrap. WLSMV = DWLS estimates + a robust
# test, so the estimates are identical; only the standard errors come from resampling.
fb <- sem(model, data = u, ordered = ord, estimator = "DWLS", std.lv = TRUE,
          se = "bootstrap", bootstrap = B, parallel = "multicore", ncpus = 4)
print(Sys.time() - t0)
pe <- parameterEstimates(fb, boot.ci.type = "perc", standardized = TRUE)
boot <- subset(pe, label %in% c("a", "b", "c", "indirect", "total"))[,
          c("label", "est", "ci.lower", "ci.upper", "std.all")]
print(boot, digits = 3)
write.csv(boot, "output/sem_bootstrap.csv", row.names = FALSE)
bt <- lavInspect(fb, "boot")
n_fail <- B - sum(complete.cases(bt))   # failed runs are stored as NA rows
cat("Bootstrap draws that worked:", B - n_fail, "of", B, "\n")
writeLines(paste("bootstrap draws that worked:", B - n_fail, "of", B), "output/sem_bootstrap_count.txt")

# ---- second check: Monte Carlo interval for a*b (Preacher & Selig 2012) ----
# draw a and b many times from their estimated joint normal distribution
# (WLSMV fit), multiply, and take the 2.5% and 97.5% points.
set.seed(588)
V  <- vcov(fit)[c("a", "b"), c("a", "b")]
ab <- MASS::mvrnorm(20000, mu = coef(fit)[c("a", "b")], Sigma = V)
mc <- quantile(ab[, 1] * ab[, 2], c(.025, .975))
cat("Monte Carlo 95% CI for indirect (unstandardized):", round(mc, 3),
    " estimate:", round(prod(coef(fit)[c("a", "b")]), 3), "\n")
write.csv(data.frame(est = prod(coef(fit)[c("a", "b")]), lower = mc[1], upper = mc[2]),
          "output/sem_montecarlo.csv", row.names = FALSE)
