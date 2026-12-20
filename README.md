# IBKR Tax Manager — v1.0

## Overview

IBKR Tax Manager is a MATLAB-based tool designed to process Interactive Brokers (IBKR) trading data, identify closed CFD trades, calculate realized profits and losses, and estimate the corresponding tax liability in euros (EUR).

The tool organizes trading activity by currency and financial instrument, providing detailed summaries of closed positions and an estimated tax calculation based on the Spanish Personal Income Tax (IRPF) framework.

## 1. Input

The application requires a CSV file containing trading activity exported from Interactive Brokers.

- **Input format:** Interactive Brokers Activity Statement / trade data in the supported IBKR CSV structure.
- **Example file:** `v1.0/example_list.csv`, included in this repository. It contains sample data based on the author's own trading records.

The input file must follow the expected IBKR data structure and column format.

For information on downloading Activity Statements, see the [IBKR documentation](https://www.interactivebrokers.com/support/faq/content/export-activity-statements-71863275).

## 2. Output

The application generates three main views of the trading activity:

### 2.1. All Closed Operations

A consolidated table containing all closed operations, including trades denominated in different currencies.

### 2.2. Closed Operations by Currency

Separate tables grouping closed operations according to their trading currency. These tables also provide information about the individual closed lots associated with each trade.

### 2.3. Closed Operations by Financial Instrument

Individual summaries of closed operations for each financial instrument, allowing the user to analyze the realized performance of each instrument independently.

## 3. Scope and Limitations

The current version (v1.0) has the following limitations:

- **Supported instruments:** The application is designed exclusively for CFD (Contract for Difference) contracts, including both buy and sell positions. The underlying instrument can be a company, stock index, or another supported asset.
- **Input format:** Only the specific IBKR CSV structure expected by the application is supported. Other broker formats or customized CSV structures may require modifications.
- **Closed positions:** The analysis focuses on realized results from closed operations. Open positions are not included in the realized tax calculation.
- **Currency conversion:** All tax calculations are expressed in EUR. Operations denominated in other currencies are converted using exchange-rate coefficients defined in the application. These coefficients must be reviewed and updated when necessary.

## 4. Currency Conversion

Trading results denominated in currencies other than EUR must be converted into euros before calculating the estimated tax liability.

The application uses predefined exchange-rate coefficients. Users are responsible for checking and updating these values to ensure that the conversion data is appropriate for the relevant tax year and transactions.

For reference, the European Central Bank (ECB) publishes historical and daily euro foreign exchange reference rates:

- [ECB — Euro foreign exchange reference rates](https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/index.en.html)

**Important:** The ECB reference rates are provided for information purposes. Their suitability for a particular Spanish tax calculation must be assessed against the applicable tax rules.

## 5. Tax Estimation — Spain

The application includes an estimated tax calculation based on the Spanish Personal Income Tax (IRPF) framework, assuming that the taxpayer is a Spanish tax resident.

The calculation applies a progressive tax model to the relevant taxable gains expressed in EUR.

For further information about the applicable tax rules and rates, consult:

- [Spanish Tax Agency — Practical Income Tax Guide (IRPF)](https://sede.agenciatributaria.gob.es/Sede/en_gb/ayuda/manuales-videos-folletos/manuales-practicos/irpf-2025.html)
- [Spanish Personal Income Tax Law — Law 35/2006](https://www.boe.es/buscar/act.php?id=BOE-A-2006-20764)

**Disclaimer:** The tax calculation is an estimation tool for informational purposes only. It does not constitute tax, legal, or financial advice. Actual tax treatment may depend on the taxpayer's individual circumstances, the nature of the financial instruments, applicable legislation, and the relevant tax year. The results should be independently verified before being used in a tax return.

## 6. References

1. Interactive Brokers, *Export Activity Statements*.  
   https://www.interactivebrokers.com/support/faq/content/export-activity-statements-71863275

2. Interactive Brokers, *Trades — Default Activity Statement*.  
   https://www.ibkrguides.com/reportingreference/reportguide/trades_default.htm

3. European Central Bank, *Euro Foreign Exchange Reference Rates*.  
   https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/index.en.html

4. Spanish Tax Agency, *Practical Income Tax Guide (IRPF)*.  
   https://sede.agenciatributaria.gob.es/Sede/en_gb/ayuda/manuales-videos-folletos/manuales-practicos/irpf-2025.html

5. Spanish Government, *Law 35/2006 on Personal Income Tax*.  
   https://www.boe.es/buscar/act.php?id=BOE-A-2006-20764
