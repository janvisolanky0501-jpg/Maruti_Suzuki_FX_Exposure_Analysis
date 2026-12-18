# =============================================================================
#  FING9008 – FX Exposure Analysis: Maruti Suzuki India Ltd.
#  Model: STOCKRF ~ MKRF + USD_INR + JPY_INR + EUR_INR
# =============================================================================

# -------------------------------
# 1. Load Required Packages
# -------------------------------
library(lmtest)       # for bptest, dwtest, bgtest, coeftest
library(car)          # for vif, linearHypothesis
library(sandwich)     # for NeweyWest (HAC standard errors)
library(strucchange)  # for CUSUM test (efp, sctest)

# -------------------------------
# 2. Read Data from CSV Files
# -------------------------------
# (Adjust paths if needed)

# ---- 2a. Maruti Suzuki (MS.csv) ----
maruti_raw <- read.csv("~/ms.csv", skip = 2, header = FALSE, stringsAsFactors = FALSE)
maruti <- data.frame(
  Date  = as.Date(maruti_raw$V1, format = "%d-%m-%Y"),
  Close = as.numeric(gsub(",", "", maruti_raw$V5))
)

# ---- 2b. Nifty 50 (nifty 50.csv) ----
nifty_raw <- read.csv("~/nifty 50.csv", skip = 2, header = FALSE, stringsAsFactors = FALSE)
nifty <- data.frame(
  Date  = as.Date(nifty_raw$V1, format = "%d-%m-%Y"),
  Close = as.numeric(gsub(",", "", nifty_raw$V5))
)

# ---- 2c. Risk‑Free Rate (rf.csv) ----
rf_raw <- read.csv("~/rf.csv", stringsAsFactors = FALSE)
# Keep only rows where DATE is a valid date (format dd-Mon-yyyy)
rf_raw <- rf_raw[grepl("^\\d{2}-[A-Za-z]{3}-\\d{4}$", rf_raw$DATE), ]
rf <- data.frame(
  Date = as.Date(rf_raw$DATE, format = "%d-%b-%Y"),
  Rate = as.numeric(rf_raw$RATE)
)
rf <- rf[!is.na(rf$Date), ]
rf <- rf[order(rf$Date), ]

# ---- 2d. Exchange Rates ----
usd_inr <- read.csv("~/QUB Assignment/FDA/USD_INR Historical Data.csv", stringsAsFactors = FALSE)
jpy_inr <- read.csv("~/QUB Assignment/FDA/JPY_INR Historical Data.csv", stringsAsFactors = FALSE)
eur_inr <- read.csv("~/QUB Assignment/FDA/EUR_INR Historical Data.csv", stringsAsFactors = FALSE)

usd_inr$Date <- as.Date(usd_inr$Date, format = "%d-%m-%Y")
jpy_inr$Date <- as.Date(jpy_inr$Date, format = "%d-%m-%Y")
eur_inr$Date <- as.Date(eur_inr$Date, format = "%d-%m-%Y")

usd_inr <- usd_inr[, c("Date", "Price")]
names(usd_inr)[2] <- "USD_INR"
jpy_inr <- jpy_inr[, c("Date", "Price")]
names(jpy_inr)[2] <- "JPY_INR"
eur_inr <- eur_inr[, c("Date", "Price")]
names(eur_inr)[2] <- "EUR_INR"

# -------------------------------
# 3. Merge All Data by Date
# -------------------------------
df <- merge(maruti, nifty, by = "Date", suffixes = c("_maruti", "_nifty"))
df <- merge(df, usd_inr, by = "Date", all.x = TRUE)
df <- merge(df, jpy_inr, by = "Date", all.x = TRUE)
df <- merge(df, eur_inr, by = "Date", all.x = TRUE)
df <- merge(df, rf, by = "Date", all.x = TRUE)

df <- df[order(df$Date), ]
# Carry forward the last known T‑bill rate to all days
df$Rate <- Reduce(function(x, y) if (is.na(y)) x else y, df$Rate, accumulate = TRUE)
# Remove rows with any remaining NAs (start of series)
df <- na.omit(df)

# -------------------------------
# 4. Compute Log Returns
# -------------------------------
df$r_maruti <- c(NA, diff(log(df$Close_maruti)))
df$r_nifty  <- c(NA, diff(log(df$Close_nifty)))
df$r_usd    <- c(NA, diff(log(df$USD_INR)))
df$r_jpy    <- c(NA, diff(log(df$JPY_INR)))
df$r_eur    <- c(NA, diff(log(df$EUR_INR)))

df <- df[-1, ]   # remove first row with NA returns

# -------------------------------
# 5. Compute Excess Returns
# -------------------------------
df$rf_daily <- df$Rate / (100 * 252)   # 252 trading days

df$STOCKRF <- df$r_maruti - df$rf_daily
df$MKRF    <- df$r_nifty  - df$rf_daily

df$USD_INR <- df$r_usd
df$JPY_INR <- df$r_jpy
df$EUR_INR <- df$r_eur

# -------------------------------
# 6. OLS Regression
# -------------------------------
model <- lm(STOCKRF ~ MKRF + USD_INR + JPY_INR + EUR_INR, data = df)
summary(model)

# -------------------------------
# 7. Hypothesis Tests (One‑Tailed)
# -------------------------------
coef_sum <- coef(summary(model))

jpy_coef <- coef_sum["JPY_INR", "Estimate"]
jpy_p2   <- coef_sum["JPY_INR", "Pr(>|t|)"]
jpy_p1   <- ifelse(jpy_coef < 0, jpy_p2 / 2, 1 - jpy_p2 / 2)

eur_coef <- coef_sum["EUR_INR", "Estimate"]
eur_p2   <- coef_sum["EUR_INR", "Pr(>|t|)"]
eur_p1   <- ifelse(eur_coef > 0, eur_p2 / 2, 1 - eur_p2 / 2)

cat("\n--- One‑Tailed p‑values ---\n")
cat("JPY/INR (expected -):", jpy_p1, "\n")
cat("EUR/INR (expected +):", eur_p1, "\n")
cat("USD/INR two‑tailed p‑value:", coef_sum["USD_INR", "Pr(>|t|)"], "\n")

# -------------------------------
# 7b. Joint F‑test: Are all FX coefficients jointly zero?
# -------------------------------
cat("\n--- Joint F‑test for all FX coefficients = 0 ---\n")
joint_fx_test <- linearHypothesis(model, c("USD_INR=0", "JPY_INR=0", "EUR_INR=0"))
print(joint_fx_test)

# -------------------------------
# 8. Diagnostic Tests
# -------------------------------

cat("\n--- Variance Inflation Factors (VIF) ---\n")
print(vif(model))

cat("\n--- Correlation Matrix of Independent Variables ---\n")
print(cor(df[, c("MKRF", "USD_INR", "JPY_INR", "EUR_INR")]))

cat("\n--- Breusch‑Pagan Test ---\n")
print(bptest(model))

cat("\n--- Durbin‑Watson Test ---\n")
print(dwtest(model))

cat("\n--- Breusch‑Godfrey Test (order 5) ---\n")
print(bgtest(model, order = 5))

cat("\n--- CUSUM Test (Structural Break) ---\n")
cusum_efp <- efp(STOCKRF ~ MKRF + USD_INR + JPY_INR + EUR_INR, data = df, type = "Rec-CUSUM")
print(sctest(cusum_efp))

# -------------------------------
# 8e. Newey‑West HAC Standard Errors (Robustness Check)
# -------------------------------
cat("\n--- Newey‑West HAC Standard Errors (Robustness Check) ---\n")
nw_se <- coeftest(model, vcov = NeweyWest(model, lag = 5, prewhite = FALSE))
print(nw_se)

# -------------------------------
# 9. Save Output to File
# -------------------------------
sink("maruti_fx_results.txt")
cat("FING9008 – Maruti Suzuki FX Exposure Results\n")
cat("=============================================\n\n")
print(summary(model))
cat("\nOne‑Tailed p‑values:\n")
cat("JPY/INR (expected -):", jpy_p1, "\n")
cat("EUR/INR (expected +):", eur_p1, "\n\n")
cat("Joint F‑test (all FX = 0):\n")
print(joint_fx_test)
cat("\nVIF:\n"); print(vif(model))
cat("\nCorrelation Matrix of Independent Variables:\n")
print(cor(df[, c("MKRF", "USD_INR", "JPY_INR", "EUR_INR")]))
cat("\nBreusch‑Pagan:\n"); print(bptest(model))
cat("\nDurbin‑Watson:\n"); print(dwtest(model))
cat("\nBreusch‑Godfrey (5):\n"); print(bgtest(model, order = 5))
cat("\nCUSUM:\n"); print(sctest(cusum_efp))
cat("\nNewey‑West HAC Standard Errors:\n"); print(nw_se)
sink()

cat("\nResults saved to 'maruti_fx_results.txt'\n")


# -------------------------------
# 10. Generate Diagnostic Plots (Brooks Guide Examples)
# -------------------------------

# ---- 10a. Time‑series plot of excess returns (Maruti vs Nifty) ----
par(cex.axis = 1.2, cex.lab = 1.2, lwd = 1.5)
plot(df$Date, df$STOCKRF, type = "l", col = "red", 
     xlab = "Date", ylab = "Excess Return",
     main = "Excess Returns: Maruti Suzuki vs Nifty 50")
lines(df$Date, df$MKRF, col = "black", lwd = 1)
legend("topright", c("Maruti (STOCKRF)", "Nifty 50 (MKRF)"), 
       col = c("red", "black"), lty = 1, cex = 1)

# ---- 10b. Scatter plot of STOCKRF vs MKRF ----
plot(df$MKRF, df$STOCKRF, pch = 19, col = rgb(0, 0, 0, 0.3),
     xlab = "Market Excess Return (MKRF)", 
     ylab = "Maruti Excess Return (STOCKRF)",
     main = "Scatter Plot: Maruti vs Market Returns")
abline(lm(STOCKRF ~ MKRF, data = df), col = "red", lwd = 2)

# ---- 10c. Residuals over time ----
plot(df$Date, resid(model), type = "l", col = "blue",
     xlab = "Date", ylab = "Residuals",
     main = "Residuals from FX Exposure Model")
abline(h = 0, lty = 2)

# ---- 10d. Histogram of residuals ----
hist(resid(model), breaks = 40, col = "lightblue", border = "black",
     xlab = "Residuals", main = "Histogram of Residuals")
box()

# ---- 10e. Residuals and fitted values over time ----
plot(df$Date, resid(model), type = "l", col = "red",
     xlab = "Date", ylab = "", 
     main = "Residuals and Fitted Values")
lines(df$Date, fitted(model), col = "black", lwd = 1.5)
legend("bottomright", c("Residuals", "Fitted Values"), 
       col = c("red", "black"), lty = 1, cex = 1)

# ---- 10f. CUSUM plot (structural stability) ----
plot(cusum_efp, main = "CUSUM Test for Parameter Stability")
