# 02_cfa.R  --  Part 1 (Open Problem 9.1)
# Question: is worry about AI chatbots a separate thing from general online
# privacy concern, and does chatbot worry depend on the type of data?
# Sample: all 422 respondents (users and non-users answered these items).
# Run from the Project folder:  Rscript R/02_cfa.R

library(lavaan)
d <- readRDS("output/clean.rds")
set.seed(588)

w_items  <- grep("^w_", names(d), value = TRUE)
iu_items <- c("coll1", "coll2", "coll3", "coll4", "ctrl1", "ctrl2", "awa1", "awa2")
ord <- c(w_items, iu_items)

# items are ordered categories (5- and 7-point), so we use WLSMV with
# polychoric correlations. std.lv = TRUE sets each factor variance to 1.
fitit <- function(model, ...) cfa(model, data = d, ordered = ord,
                                  estimator = "WLSMV", std.lv = TRUE, ...)
fm <- c("chisq.scaled", "df.scaled", "pvalue.scaled", "cfi.scaled", "tli.scaled",
        "rmsea.scaled", "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled", "srmr")

iuipc <- "
  COLL =~ coll1 + coll2 + coll3 + coll4
  CTRL =~ ctrl1 + ctrl2
  AWA  =~ awa1 + awa2
"
w <- function(g) paste0("w_", g, 1:5, collapse = " + ")

# M1: one single privacy-concern factor for all 28 items
m1 <- paste("CONCERN =~", paste(ord, collapse = " + "))

# M2: IUIPC (3 factors) + chatbot worry as ONE factor
m2 <- paste(iuipc, "\n WORRY =~", paste(w_items, collapse = " + "))

# M3: IUIPC (3 factors) + chatbot worry split into 4 data-type factors
m3 <- paste(iuipc, sprintf("
  W_ID =~ %s
  W_LH =~ %s
  W_PE =~ %s
  W_SO =~ %s", w("id"), w("lh"), w("pe"), w("so")))

# M4: same as M3 but the 4 data-type factors load on one higher (second-order) WORRY factor
m4 <- paste(m3, "\n  WORRY =~ W_ID + W_LH + W_PE + W_SO")

# M4r: M4 with the correlation between COLL and WORRY fixed to 1
# (i.e. "chatbot worry is the same thing as general collection concern")
m4r <- paste(m4, "\n  COLL ~~ 1*WORRY")

# M5: M4 plus one error covariance between "personal identifiers" (w_id1) and
# "account credentials" (w_id2). Reason: both are about identity theft / account
# security more than privacy, and most people are "extremely worried" about both.
# It was also the largest item-level modification index, but we add it because of
# the content reason, not only because of the index.
# Second error covariance: "mental health" (w_lh2, in the lifestyle & health group)
# and "mental state and personality" (w_pe2, in the personal traits group).
# These two items ask about almost the same thing but the survey put them in
# different groups, so they share something the group factors do not explain.
# We stop at these two. Other large indices (e.g. credentials loading on IUIPC)
# have no clear content reason, so we report them as local misfit instead.
m5 <- paste(m4, "\n  w_id1 ~~ w_id2\n  w_lh2 ~~ w_pe2")

fits <- list(M1_one_factor = fitit(m1), M2_worry_one = fitit(m2),
             M3_worry_four = fitit(m3), M4_second_order = fitit(m4),
             M4r_r_equals_1 = fitit(m4r), M5_final = fitit(m5))

fit_table <- t(sapply(fits, function(f) round(fitMeasures(f, fm), 3)))
print(fit_table)
write.csv(fit_table, "output/cfa_fit_table.csv")

# chi-square difference tests (scaled, for WLSMV)
cat("\n--- M2 (one worry factor) vs M3 (four data-type factors) ---\n")
print(lavTestLRT(fits$M3_worry_four, fits$M2_worry_one))
cat("\n--- M1 (single concern factor) vs M2 ---\n")
print(lavTestLRT(fits$M2_worry_one, fits$M1_one_factor))
cat("\n--- M4 vs M4r (COLL-WORRY correlation = 1) ---\n")
print(lavTestLRT(fits$M4_second_order, fits$M4r_r_equals_1))
cat("\n--- M3 (four correlated worry factors) vs M4 (second-order) ---\n")
print(lavTestLRT(fits$M3_worry_four, fits$M4_second_order))
cat("\n--- M4 vs M5 (added two error covariances) ---\n")
print(lavTestLRT(fits$M5_final, fits$M4_second_order))
sink("output/cfa_lrt.txt")
print(lavTestLRT(fits$M3_worry_four, fits$M2_worry_one))
print(lavTestLRT(fits$M2_worry_one, fits$M1_one_factor))
print(lavTestLRT(fits$M4_second_order, fits$M4r_r_equals_1))
print(lavTestLRT(fits$M3_worry_four, fits$M4_second_order))
print(lavTestLRT(fits$M5_final, fits$M4_second_order))
sink()

# chosen model: M5 (second-order worry + one error covariance) -- see notes for why
f <- fits$M5_final
cat("\nError covariances (standardized):\n")
print(subset(standardizedSolution(f), op == "~~" & grepl("^w_", lhs) & lhs != rhs)[, c("est.std", "ci.lower", "ci.upper")])
cat("\nWarnings / convergence:", lavInspect(f, "converged"), "\n")
std <- standardizedSolution(f)
loads <- subset(std, op == "=~")[, c("lhs", "rhs", "est.std", "se", "pvalue", "ci.lower", "ci.upper")]
print(loads, digits = 3)
write.csv(loads, "output/cfa_loadings.csv", row.names = FALSE)

cors <- subset(std, op == "~~" & lhs != rhs)[, c("lhs", "rhs", "est.std", "ci.lower", "ci.upper", "pvalue")]
print(cors, digits = 3)
write.csv(cors, "output/cfa_factor_correlations.csv", row.names = FALSE)

# reliability: omega from standardized loadings (first-order factors)
omega <- function(l) sum(l)^2 / (sum(l)^2 + sum(1 - l^2))
rel <- aggregate(est.std ~ lhs, data = subset(loads, lhs != "WORRY"), FUN = omega)
names(rel)[2] <- "omega"
print(rel, digits = 3)
write.csv(rel, "output/cfa_omega.csv", row.names = FALSE)

# local misfit: largest modification indices and residual correlations
mi <- modindices(f, sort. = TRUE, maximum.number = 15)
print(mi[, c("lhs", "op", "rhs", "mi", "sepc.all")])
write.csv(mi, "output/cfa_modindices.csv", row.names = FALSE)
rc <- lavResiduals(f, type = "cor")$cov
big <- which(abs(rc) > 0.10 & upper.tri(rc), arr.ind = TRUE)
res_big <- data.frame(item1 = rownames(rc)[big[, 1]], item2 = colnames(rc)[big[, 2]],
                      resid_cor = round(rc[big], 3))
res_big <- res_big[order(-abs(res_big$resid_cor)), ]
cat("\nResidual correlations above .10:", nrow(res_big), "of", sum(upper.tri(rc)), "\n")
print(head(res_big, 15))
write.csv(res_big, "output/cfa_big_residuals.csv", row.names = FALSE)

saveRDS(fits, "output/cfa_fits.rds")
