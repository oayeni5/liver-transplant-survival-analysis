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

## R Analysis Figures

### Kaplan–Meier estimate of late graft loss

The original R graph shows the estimated probability of late graft loss over
time in the synthetic adult cohort. It includes confidence intervals and the
number of patients still at risk at each time point.

![Kaplan–Meier graph with confidence intervals and a numbers-at-risk table](outputs/kaplan_meier_curve.png)

### Cohort selection

The R workflow started with 250 synthetic records. After the cohort rules
were applied, 226 patients formed the starting cohort for the Cox models.
The Kaplan–Meier analysis used the 201 adults in that cohort.

![Flow diagram showing cohort selection for the R analyses](outputs/r_cohort_flow.png)

### Diagnosis groups in the adult cohort

AIH stands for autoimmune hepatitis, PBC for primary biliary cholangitis,
and PSC for primary sclerosing cholangitis.

![Patient counts by diagnosis group in the adult cohort](outputs/r_diagnosis_groups.png)

### Observed follow-up by autoimmune status

Each box shows the middle half of the observed follow-up times. The line
inside the box marks the median.

![Box plots comparing observed follow-up by autoimmune status](outputs/r_followup_by_group.png)
## SAS Analysis Figures

### Kaplan–Meier estimate of late graft loss

I used `PROC LIFETEST` to compare late graft loss over time in 108 autoimmune
and 93 non-autoimmune adults. The figure includes the numbers at risk and
the log-rank test result.

![SAS Kaplan–Meier failure curves with numbers at risk](outputs/sas_kaplan_meier.png)

### Unadjusted and adjusted hazard ratios

I used `PROC PHREG` to fit both Cox models. The unadjusted hazard ratio for
autoimmune versus non-autoimmune patients was 1.010. After adjustment for
age and body mass index, it was 1.067. Both 95% confidence intervals included 1.

![SAS hazard ratios and 95% confidence intervals for both Cox models](outputs/sas_hazard_ratio_plot.png)

### Graft loss events and censored follow-up

There were 21 recorded late graft loss events in the autoimmune group and
17 in the non-autoimmune group. The remaining patients were censored, meaning
their observed follow-up ended without a recorded graft loss.

![SAS bar chart of late graft loss and censored follow-up by autoimmune status](outputs/sas_graft_loss_counts.png)

### Age and body mass index by autoimmune status

The two panels show the distribution of age and body mass index (BMI)
in each group. The line inside each box shows the median.

![SAS box plots of age and BMI by autoimmune status](outputs/sas_patient_characteristics.png)

## Programming & Packages

- **R:** `dplyr` for data preparation, `survival` and `survminer` for survival
  analysis, `gtsummary` for regression tables, and `ggplot2` and base R graphics
  for figures.
- **SAS:** `PROC LIFETEST` for Kaplan–Meier analysis, `PROC PHREG` for Cox models,
  and `PROC SGPLOT` and `PROC SGPANEL` for figures. I used the Output Delivery
  System (ODS) to save model results and export the PDF and PNG files.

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
2. Upload `data/synthetic_liver_transplant_data.csv` and
   `SAS/liver_transplant_analysis.sas` to that folder.
3. Open `liver_transplant_analysis.sas` in SAS Studio and run the whole program.
4. Refresh the `transplant_sas` folder. It should contain the PDF report
   and four PNG figures.

| Output | Filename |
|---|---|
| SAS report | `synthetic_transplant_results.pdf` |
| Kaplan–Meier graph | `sas_kaplan_meier.png` |
| Hazard ratio plot | `sas_hazard_ratio_plot.png` |
| Graft loss and censoring chart | `sas_graft_loss_counts.png` |
| Age and BMI box plots | `sas_patient_characteristics.png` |

If you use a different folder, update `project_dir` at the top of the SAS
program. SAS reads the CSV and saves all five outputs in that folder.

## Project Notes

The original research project used restricted clinical registry data. The original dataset and patient-level information are not included in this repository.

The synthetic dataset included here was created specifically to demonstrate the general data preparation and statistical analysis workflow used in the project.
