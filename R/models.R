# models.R  --  shared model pieces for the revised analysis (sourced by 07 and 08)
# Revised after the methods review of 2 December 2026 (second review).

library(lavaan)
d <- readRDS("output/clean.rds")
u_raw <- subset(d, uses_service)
source("R/collapse.R")
s_items <- grep("^s_", names(u_raw), value = TRUE)
w_items <- grep("^w_", names(u_raw), value = TRUE)
c_items <- c("coll1", "coll2", "coll3", "coll4")
ord <- c(s_items, w_items, c_items)
u <- collapse_items(u_raw, ord, min_n = 10)$data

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

# same-content pairs inside one scale (kept from the first version)
errcov <- "
  w_id1 ~~ w_id2
  w_lh2 ~~ w_pe2
  s_lh2 ~~ s_pe2
"
# FIX 2: the same 20 data types appear in the worry and the sharing questions.
# Each worry item gets a residual covariance with its matching sharing item.
pairs <- paste0("  ", w_items, " ~~ ", sub("^w_", "s_", w_items), collapse = "\n")

# old structural part: usage frequency only predicts sharing, and lavaan fixes
# its covariance with COLL to zero (observed exogenous x vs latent exogenous)
struct_old <- "
  WORRY ~ a*COLL
  SHARE ~ b*WORRY + c*COLL + freq
  indirect := a*b
  total    := c + a*b
"
# FIX 1: usage frequency predicts every concept, so a, b and c are all adjusted
# for it. (COLL ~ freq lets COLL and freq correlate; the structure is saturated.)
struct_new <- "
  COLL  ~ freq
  WORRY ~ a*COLL + freq
  SHARE ~ b*WORRY + c*COLL + freq
  indirect := a*b
  total    := c + a*b
"
# equivalent model with the a arrow reversed (worry -> collection concern)
struct_rev <- "
  WORRY ~ freq
  COLL  ~ a2*WORRY + freq
  SHARE ~ b*WORRY + c*COLL + freq
  indirect_rev := a2*c
  total_worry  := b + a2*c
"
model_main <- paste(meas, errcov, pairs, struct_new)

fitsem <- function(model, data = u, ordered = ord, ...) {
  sem(model, data = data, ordered = ordered, estimator = "WLSMV", std.lv = TRUE, ...)
}
fm <- c("chisq.scaled", "df.scaled", "pvalue.scaled", "cfi.scaled", "tli.scaled",
        "rmsea.scaled", "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled",
        "cfi.robust", "tli.robust", "rmsea.robust", "rmsea.ci.lower.robust",
        "rmsea.ci.upper.robust", "srmr")
