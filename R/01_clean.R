# 01_clean.R
# Reads the raw OSF survey file and turns the text answers into numbers.
# Data: Zufferey et al. (2025), "AI is from the devil", OSF project mqwjr.
# Run from the Project folder:  Rscript R/01_clean.R

raw <- read.csv("data/answers.csv", check.names = FALSE, stringsAsFactors = FALSE,
                na.strings = c("", "NA"))
cat("Rows:", nrow(raw), " Columns:", ncol(raw), "\n")
stopifnot(ncol(raw) == 116)

# ---- helper: map text answers to numbers, stop if a label is unknown ----
recode <- function(x, levels) {
  out <- match(trimws(tolower(x)), tolower(levels))
  bad <- unique(x[!is.na(x) & is.na(out)])
  if (length(bad)) stop("Unknown answer label(s): ", paste(bad, collapse = " | "))
  out
}

# order taken from Survey.pdf (page 10): never < rarely < sometimes < often < usually
share_lv <- c("I never shared", "I rarely share", "I sometimes share",
              "I often share", "I usually share")
worry_lv <- c("Not at all worried", "Slightly worried", "Moderately worried",
              "Very worried", "Extremely worried")
agree_lv <- c("Strongly disagree", "Disagree", "Moderately disagree",
              "Neither agree nor disagree", "Moderately agree", "Agree",
              "Strongly agree")

# ---- column positions (checked against the question text below) ----
col_share <- 18:37            # how often you share 20 data types (users only)
col_worry <- c(39:51, 53:59)  # worry if a chatbot had 20 data types (all); 52 = attention check
col_iuipc <- c(108:111, 113:116)  # IUIPC-8; 112 = attention check

# print question text so we can check the positions by eye
show <- function(cols) for (i in cols) cat(sprintf("%3d  %s\n", i, substr(names(raw)[i], 1, 160)))
cat("\n--- sharing items ---\n"); show(col_share)
cat("\n--- worry items ---\n");   show(col_worry)
cat("\n--- IUIPC items ---\n");   show(col_iuipc)
cat("\n--- attention checks ---\n"); show(c(52, 112))
print(table(raw[[52]], useNA = "ifany")); print(table(raw[[112]], useNA = "ifany"))

# ---- short variable names ----
# data-type groups used by the survey: identifiers (ID), lifestyle & health (LH),
# personal characteristics & emotions (PE), standard of living & opinions (SO)
grp <- c(rep("id", 5), rep("lh", 5), rep("pe", 5), rep("so", 5))
num <- rep(1:5, 4)

# Who counts as a chatbot-service user (same groups as the paper):
#  - said Yes to "have you ever used chatbot services", AND
#  - does not use ONLY a local model (those 41 people never got the usage questions), AND
#  - did not answer "I don't usually use chatbots" (17 people; the paper counts them as non-users)
# This gives 138 service-only users + 122 partly-local users = 260.
freq_lv <- c("A few times a year", "A few times a month", "A few times a week",
             "Once a day", "Multiple times a day")
d <- data.frame(
  age    = raw[[1]],
  region = raw[[2]],
  local  = raw[[5]],
  freq   = match(raw[[12]], freq_lv)
)
d$uses_service <- !is.na(d$freq)
d$group <- ifelse(d$uses_service & d$local %in% "No", "service only",
           ifelse(d$uses_service, "service + local",
           ifelse(raw[[5]] %in% "Yes, exclusively", "local only", "non-user")))
print(table(d$group))
for (k in seq_along(col_share)) d[[sprintf("s_%s%d", grp[k], num[k])]] <- recode(raw[[col_share[k]]], share_lv)
for (k in seq_along(col_worry)) d[[sprintf("w_%s%d", grp[k], num[k])]] <- recode(raw[[col_worry[k]]], worry_lv)
iu_names <- c("coll1", "coll2", "coll3", "coll4", "ctrl1", "ctrl2", "awa1", "awa2")
for (k in seq_along(col_iuipc)) d[[iu_names[k]]] <- recode(raw[[col_iuipc[k]]], agree_lv)

# keep the item wording for the notes (the data type sits after the "..." in the header)
lab <- function(cols) trimws(gsub("[[:space:]]+", " ", sub("^.*(\\.\\.\\.|statements\\. -)", "", names(raw)[cols])))
items <- data.frame(var = c(sprintf("s_%s%d", grp, num), sprintf("w_%s%d", grp, num), iu_names),
                    item = c(lab(col_share), lab(col_worry), lab(col_iuipc)))
print(items, right = FALSE)
write.csv(items, "output/item_key.csv", row.names = FALSE)

cat("\nUsers of chatbot services:", sum(d$uses_service), " Non-users:", sum(!d$uses_service), "\n")
cat("Sharing items answered (complete rows):",
    sum(complete.cases(d[, grep("^s_", names(d))])), "\n")
print(table(d$freq, useNA = "ifany"))
cat("Sharing answered by non-users? ", sum(complete.cases(d[!d$uses_service, grep("^s_", names(d))])), "\n")

saveRDS(d, "output/clean.rds")
cat("Saved output/clean.rds\n")
