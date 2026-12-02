# collapse.R
# Merge answer categories that very few people chose.
# Why: with 260 users, some categories have only 1-5 people (e.g. 1% "usually share"
# account credentials). In bootstrap resamples these categories often come out empty,
# and then the thresholds cannot be estimated, so the run fails. Merging a rare
# category into its neighbour keeps the order of the answers and fixes this.
# Rule: any category with fewer than `min_n` people is merged into the next category
# toward the middle of the scale. Repeat until every category has at least `min_n`.

collapse_rare <- function(x, min_n = 10) {
  repeat {
    tab <- table(x)
    if (length(tab) <= 2 || all(tab >= min_n)) break
    lv <- as.numeric(names(tab))
    k <- which.min(tab)                       # rarest category
    mid <- median(lv)
    target <- if (lv[k] < mid) lv[k + 1] else lv[k - 1]
    x[x == lv[k]] <- target
  }
  as.integer(factor(x))                       # recode to 1..K again
}

collapse_items <- function(df, items, min_n = 10) {
  report <- data.frame(item = items, before = NA, after = NA)
  for (i in seq_along(items)) {
    v <- items[i]
    report$before[i] <- length(unique(na.omit(df[[v]])))
    df[[v]] <- collapse_rare(df[[v]], min_n)
    report$after[i] <- length(unique(na.omit(df[[v]])))
  }
  list(data = df, report = report[report$before != report$after, ])
}
