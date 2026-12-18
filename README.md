# Maruti Suzuki India Ltd. – Foreign Exchange Exposure Analysis

## Project Overview

This project examines the relationship between foreign exchange movements and the stock returns of Maruti Suzuki India Limited (NSE: MARUTI).

The analysis investigates whether movements in the USD/INR, JPY/INR and EUR/INR exchange rates have a measurable relationship with Maruti Suzuki's stock returns after controlling for broader market movements.

The research uses daily financial data covering January 2020 to December 2025 and applies econometric techniques in R to examine currency exposure and the statistical reliability of the estimated relationships.

## Research Objectives

- Examine the relationship between exchange rate movements and Maruti Suzuki's stock returns.
- Assess the individual contribution of USD/INR, JPY/INR and EUR/INR movements.
- Control for broader market movements using the Nifty 50.
- Test the statistical significance of individual currency coefficients.
- Examine whether foreign exchange variables are jointly significant.
- Evaluate model reliability through diagnostic and stability tests.

## Research Methodology

**Model:** Ordinary Least Squares (OLS) Multiple Regression

The empirical model is:

STOCKRF = β₁ + β₂(MKRF) + β₃(USD/INR) + β₄(JPY/INR) + β₅(EUR/INR) + ε

Where:

- STOCKRF – Maruti Suzuki's excess stock returns.
- MKRF – Nifty 50 excess market returns.
- USD/INR – US dollar exchange rate returns.
- JPY/INR – Japanese yen exchange rate returns.
- EUR/INR – Euro exchange rate returns.
- ε – Regression error term.

Daily log returns are calculated from price and exchange rate observations. The RBI 91-day Treasury Bill rate is used as the risk-free rate, converted to a daily rate using 252 trading days.

## Hypotheses Tested

| Currency | Expected relationship | Alternative hypothesis |
|---|---|---|
| USD/INR | Two-tailed | β₃ ≠ 0 |
| JPY/INR | Negative | β₄ < 0 |
| EUR/INR | Positive | β₅ > 0 |

The hypotheses reflect the proposed currency cost and revenue channels considered in the original research.

## Statistical Analysis

The project uses the following techniques:

- OLS multiple regression.
- Individual coefficient hypothesis testing.
- Joint F-test for foreign exchange coefficients.
- Variance Inflation Factor (VIF).
- Correlation analysis.
- Breusch–Pagan heteroskedasticity test.
- Durbin–Watson test.
- Breusch–Godfrey serial correlation test.
- CUSUM test for parameter stability.
- Newey–West HAC robust standard errors.

These tests are used to assess the estimated relationships and identify potential issues affecting the reliability of the regression model.

## Tools and Technologies

- **R Programming:** Data processing, econometric modelling and statistical testing.
- **Microsoft Excel / CSV:** Financial data organisation.
- **Yahoo Finance:** Maruti Suzuki and Nifty 50 historical market data.
- **RBI DBIE:** Risk-free rate reference.
- **Investing.com:** Historical foreign exchange data.

## Project Files

This repository contains the research materials and supporting files:

- Final research report – professionally presented version of the original academic research.
- Raw datasets – financial and foreign exchange data used in the analysis.
- R scripts – data preparation, return calculations, regression and diagnostic testing.
- Hypothesis-testing presentation – supporting explanation of the research hypotheses and statistical tests.

Original supporting materials are retained separately from the final report transformation.

## Research Scope and Limitations

This analysis focuses on historical statistical relationships between exchange rate movements and stock returns.

The estimated coefficients should not automatically be interpreted as direct measures of the company's total foreign exchange exposure or actual hedging effectiveness.

The results are also subject to the limitations of the selected sample period, model specification, available data and underlying econometric assumptions.

## Author

**Janvi Solanki**

MSc Financial Analytics  
Queen's University Belfast – GIFT City

ACCA Skill Level

[LinkedIn Profile](https://www.linkedin.com/in/janvi-solanki-45a505242/)

## Disclaimer

This research was originally undertaken as an academic project and is presented here as part of my financial analytics portfolio.

It is an independent analysis based on historical data and should not be interpreted as an official report from Maruti Suzuki India Limited or as investment advice.
