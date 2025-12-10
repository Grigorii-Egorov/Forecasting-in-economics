# Forecasting-in-economics
My coursework


This project analyzes the relationship between major macroeconomic indicators (inflation, GDP, household income, interest rates, salaries) and cryptocurrency prices (Bitcoin, Vertcoin, Augur).
The workflow includes full data cleaning, time-series preparation, merging of multiple economic datasets, regression modelling, structural break tests, diagnostics, and robustness checks.

The goal is to demonstrate a complete applied econometric pipeline in R.

⸻

Project Structure

1. Data Import and Preparation
	•	Importing multiple heterogeneous datasets (CSV, Excel).
	•	Converting strings to Date format.
	•	Ensuring chronological order using arrange(Date).
	•	Linear interpolation of missing observations using na.approx.
	•	Removing unnecessary or duplicated columns.

2. Dataset Integration
	•	Joining cryptocurrency price series (Bitcoin, Augur, Vertcoin) by Date.
	•	Joining macroeconomic indicators:
	•	inflation rate (including GDP and per-capita adjustments),
	•	Fed funds interest rate,
	•	median household income,
	•	monthly salary data.
	•	Building a consolidated dataset for modelling.

3. Exploration and Correlation
	•	Computing correlation matrices for crypto price co-movements.
	•	Displaying numeric correlation plots via corrplot.

4. Model Construction
	•	Building targeted linear regression models with selected predictors.
	•	Extended models using all available regressors.
	•	Log-linear formulations for improved specification.

5. Model Diagnostics
	•	Multicollinearity testing using VIF.
	•	Ramsey RESET test for model specification.
	•	Durbin–Watson test for autocorrelation.
	•	Breusch–Pagan test for heteroskedasticity.
	•	Standard diagnostic plots.
	•	Residual analysis over time.

6. Structural Breaks and Robustness
	•	Chow test for structural breaks at defined dates.
	•	HAC robust standard errors (Newey–West and HC3).
	•	Detection of influential observations via Cook’s distance.
	•	Weighted Least Squares estimation to address heteroskedasticity.

7. Model Refinement
	•	Cleaning the dataset from influential points.
	•	Building simplified specifications with stronger statistical properties.
	•	Comparison of alternative functional forms.

⸻

Techniques Demonstrated (General-Purpose R Methods)

The script includes a large set of methods that can be reused for other econometric or forecasting tasks. Below is a list of the most generally useful techniques.

Data Import and Cleaning
	•	Reading CSV and Excel files with explicit date type handling.
	•	Chronological sorting.
	•	Column cleanup with select() and rm().

Date and Time Handling
	•	Converting character strings to Date.
	•	Creating continuous time-trend variables.
	•	Aligning datasets with differing frequencies.

Missing Data Interpolation
	•	Linear interpolation of time series (na.approx).

Merging Multiple Time Series
	•	Sequential merges with inner_join.
	•	Harmonizing economic and financial datasets by date.

Correlation and Preliminary Analysis
	•	Selecting numeric columns.
	•	Computing and plotting correlation matrices.

Regression Modelling
	•	Linear models with targeted predictors.
	•	Full-model specifications using ..
	•	Log-transformed dependent variables.

Model Diagnostics
	•	VIF for multicollinearity.
	•	RESET test for functional form.
	•	DW test for autocorrelation.
	•	Breusch–Pagan test for heteroskedasticity.
	•	Standard diagnostic plot panels.

Structural Break Analysis
	•	Chow test for breakpoints using strucchange.

Robust Inference
	•	Newey–West HAC standard errors.
	•	HC3 robust standard errors.

Outlier Detection and Robust Estimation
	•	Identifying influential points via Cook’s distance.
	•	Re-estimating models with cleaned datasets.
	•	Weighted Least Squares with residual-based weights.
