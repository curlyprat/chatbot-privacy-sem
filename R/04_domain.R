# 04_domain.R  --  extra check for Part 2
# Does worry about ONE type of data predict sharing of that SAME type?
# One model, four pairs: S_ID ~ W_ID, S_LH ~ W_LH, S_PE ~ W_PE, S_SO ~ W_SO,
# each also controlling for general concern (COLL) and usage frequency.
# Sample: the 260 chatbot-service users.
# Run from the Project folder:  Rscript R/04_domain.R

library(lavaan)
d <- readRDS("output/clean.rds")
u <- subset(d, uses_service)
source("R/collapse.R")   # same category merge as 03_sem.R
u <- collapse_items(u, grep("^(s_|w_|coll)", names(u), value = TRUE), min_n = 10)$data
w <- function(p, g) paste0(p, g, 1:5, collapse = " + ")

model <- paste0("
  COLL =~ coll1 + coll2 + coll3 + coll4
  W_ID =~ ", w("w_", "id"), "\n  W_LH =~ ", w("w_", "lh"),
  "\n  W_PE =~ ", w("w_", "pe"), "\n  W_SO =~ ", w("w_", "so"),
  "\n  S_ID =~ ", w("s_", "id"), "\n  S_LH =~ ", w("s_", "lh"),
  "\n  S_PE =~ ", w("s_", "pe"), "\n  S_SO =~ ", w("s_", "so"), "
  w_id1 ~~ w_id2
  w_lh2 ~~ w_pe2
  s_lh2 ~~ s_pe2
  S_ID ~ W_ID + COLL + freq
  S_LH ~ W_LH + COLL + freq
  S_PE ~ W_PE + COLL + freq
  S_SO ~ W_SO + COLL + freq
")
ord <- grep("^(s_|w_|coll)", names(u), value = TRUE)
fit <- sem(model, data = u, ordered = ord, estimator = "WLSMV", std.lv = TRUE)
print(round(fitMeasures(fit, c("chisq.scaled", "df.scaled", "cfi.scaled", "tli.scaled",
                               "rmsea.scaled", "srmr")), 3))
std <- standardizedSolution(fit)
out <- subset(std, op == "~" & grepl("^W_", rhs))[, c("lhs", "rhs", "est.std", "se", "pvalue", "ci.lower", "ci.upper")]
print(out, digits = 3)
write.csv(out, "output/domain_paths.csv", row.names = FALSE)
