# Liver Transplant Outcomes: R Survival Analysis Workflow

## R and SAS Portfolio Analyses

| Analysis | What it demonstrates | Files |
|---|---|---|
| **Original R survival analysis** | Cohort development, data quality checks, descriptive statistics, Kaplan–Meier curves, and Cox proportional hazards regression. | [R code](R/liver_transplant_analysis.R) · [Kaplan–Meier figure](outputs/kaplan_meier_curve.png) |
| **SAS survival analysis** | Data import and validation, cohort construction, Kaplan–Meier curves with numbers at risk, a log-rank test, and unadjusted and adjusted Cox models. Results were exported to PDF using ODS. | [SAS code](SAS/liver_transplant_analysis.sas) · [SAS report](outputs/synthetic_transplant_results.pdf) |

## Overview

This project demonstrates an R-based workflow for preparing liver transplant data and conducting survival analysis.

The project is based on a clinical outcomes research workflow involving national liver transplant registry data. The analysis includes building an analytic cohort, creating derived variables, performing data quality checks, generating descriptive statistics, and conducting survival analyses.

This public portfolio version uses synthetic data so the analytical workflow can be demonstrated without sharing restricted clinical data.

## Research Question

The original research examined whether autoimmune liver disease was associated with long-term graft outcomes following liver retransplantation and whether outcomes differed across autoimmune disease subtypes.

The synthetic R and SAS analyses in this repository examine late graft loss after a first liver transplant.

## Data

This repository contains a fully synthetic dataset with 250 fictional patient records created solely for portfolio demonstration.

The synthetic dataset includes variables representing:

- Patient demographics
- Transplant dates
- Autoimmune disease groups
- BMI
- Diabetes
- Dialysis
- Simultaneous liver-kidney transplant status
- Follow-up time
- Late graft loss

No real patient-level or restricted clinical data are included in this repository.

## Analytical Workflow

1. Import and prepare the data.
2. Build the analytic cohort using inclusion and exclusion criteria.
3. Create derived variables.
4. Perform data quality checks.
5. Generate descriptive statistics.
6. Conduct Kaplan–Meier survival analysis.
7. Perform Cox proportional hazards regression.
8. Present the results.

## Statistical Methods

- Descriptive statistics
- Kaplan–Meier survival analysis
- Log-rank test
- Cox proportional hazards regression

## Example Output From R

The Kaplan–Meier analysis below demonstrates the cumulative probability of late graft loss among adult patients in the synthetic dataset, stratified by autoimmune status.

![Kaplan-Meier Survival Curve](outputs/kaplan_meier_curve.png)

> **Note:** This visualization is based entirely on synthetic data created for portfolio demonstration purposes and does not represent actual patient outcomes.

## Programming & Packages

- R
- `dplyr`
- `survival`
- `survminer`
- `gtsummary`

## Skills Demonstrated

- Healthcare data preparation
- Analytic cohort development
- Inclusion and exclusion criteria
- Data cleaning and validation
- Derived variable creation
- Descriptive statistics
- Survival analysis
- Statistical modeling
- Data visualization
- Reproducible analytical workflows

## How to Run the Original R Analysis

1. Download or clone this repository.
2. Open the project folder in RStudio.
3. Make sure the `data` folder is located in the project directory.
4. Open `R/liver_transplant_analysis.R`.
5. Run the script from beginning to end.

The script uses the synthetic dataset included in the `data` folder.

## SAS Analysis and Validation in R

I built a SAS analysis of late graft loss using 201 adults from the same synthetic dataset. There were 38 graft loss events. I used `PROC LIFETEST` to create Kaplan–Meier curves with numbers at risk and run a log-rank test. I used `PROC PHREG` to estimate the autoimmune hazard ratio before and after adjusting for age and BMI.

| Cox model | Adults used | Hazard ratio for autoimmune vs. non-autoimmune | 95% confidence interval |
|---|---:|---:|---:|
| Unadjusted | 201 | 1.010 | 0.531–1.921 |
| Adjusted for age and BMI | 201 | 1.067 | 0.557–2.046 |

The log-rank p-value was 0.9755. I refit both SAS Cox models in a separate R script using the same cohort and the same method for handling tied event times. SAS and R used the same number of adults and returned the same autoimmune hazard ratios to three decimal places.

- [SAS program](SAS/liver_transplant_analysis.sas)
- [SAS results and figure](outputs/synthetic_transplant_results.pdf)
- [R validation script](R/validate_sas_models.R)
- [SAS and R comparison](outputs/sas_model_validation.csv)

### How to Run the SAS Analysis

1. In SAS Studio, create a `transplant_sas` folder under **Files (Home)**.
2. Upload `data/synthetic_liver_transplant_data.csv` to that folder.
3. Open and run `SAS/liver_transplant_analysis.sas` in SAS Studio.
4. Open `synthetic_transplant_results.pdf` in the `transplant_sas` folder.

If you use a different folder, update `project_dir` at the top of the SAS program.

## Project Notes

The original research project used restricted clinical registry data. The original dataset and patient-level information are not included in this repository.

The synthetic dataset included here was created specifically to demonstrate the general data preparation and statistical analysis workflow used in the project.
