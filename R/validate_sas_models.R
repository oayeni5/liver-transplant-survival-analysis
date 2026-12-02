# Rebuild the adult cohort used in SAS.
tx <- read.csv("data/synthetic_liver_transplant_data.csv")
tx$TX_DATE <- as.Date(tx$TX_DATE)
tx$FOLLOWUP_DATE <- as.Date(tx$FOLLOWUP_DATE)

tx <- subset(tx, !is.na(TX_DATE))
tx <- tx[order(tx$PATIENT_ID, tx$TX_DATE), ]
tx <- tx[!duplicated(tx$PATIENT_ID), ]
adults <- subset(tx, PREVIOUS_TRANSPLANT == 0 & AGE >= 18 &
                   TX_DATE >= as.Date("2002-03-01") &
                   TX_DATE <= as.Date("2021-12-31"))

adults$autoimmune <- as.integer(adults$DISEASE_GROUP %in% c("AIH", "PBC", "PSC"))
adults$followup_years <- as.numeric(adults$FOLLOWUP_DATE - adults$TX_DATE) / 365.25

# Fit the same models with the same handling of tied event times.
unadjusted <- survival::coxph(
  survival::Surv(followup_years, LATE_GRAFT_LOSS) ~ autoimmune,
  data = adults, ties = "efron"
)
adjusted <- survival::coxph(
  survival::Surv(followup_years, LATE_GRAFT_LOSS) ~ autoimmune + AGE + BMI,
  data = adults, ties = "efron"
)

# Compare R with the values reported by SAS.
comparison <- data.frame(
  model = c("Unadjusted", "Adjusted for age and BMI"),
  sas_n = c(201L, 201L),
  r_n = c(unadjusted$n, adjusted$n),
  sas_hr = c(1.010, 1.067),
  r_hr = round(exp(c(coef(unadjusted)[["autoimmune"]],
                     coef(adjusted)[["autoimmune"]])), 3)
)

stopifnot(all(comparison$sas_n == comparison$r_n),
          all(comparison$sas_hr == comparison$r_hr))

write.csv(comparison, "outputs/sas_model_validation.csv", row.names = FALSE)
print(comparison)

