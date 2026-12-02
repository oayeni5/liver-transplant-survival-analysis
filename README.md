## SAS analysis and R validation

I used SAS to analyze late graft loss in 201 adults after a first liver
transplant in the synthetic dataset. There were 38 graft loss events.
I used `PROC LIFETEST` to create Kaplan–Meier curves with numbers at risk
and run a log-rank test. I used `PROC PHREG` to fit two Cox models.

| Cox model | Adults used | Autoimmune vs. non-autoimmune hazard ratio | 95% CI |
|---|---:|---:|---:|
| Unadjusted | 201 | 1.010 | 0.531–1.921 |
| Adjusted for age and BMI | 201 | 1.067 | 0.557–2.046 |

The log-rank p-value was 0.9755. I refit both Cox models in R using the
same cohort and the Efron method for tied event times. The sample sizes
and autoimmune hazard ratios matched to the reported precision.

- [SAS program](SAS/liver_transplant_analysis.sas)
- [SAS results and figure](outputs/synthetic_transplant_results.pdf)
- [R validation script](R/validate_sas_models.R)
- [SAS and R comparison](outputs/sas_model_validation.csv)

To run the SAS program in SAS Studio, upload the synthetic CSV to a
`transplant_sas` folder under Files (Home). Open and run the SAS program.
It saves the PDF in that same folder. If you use a different location,
update `project_dir` at the top of the program.