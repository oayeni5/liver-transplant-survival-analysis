/* Set the folder that holds the input and report. */
%let project_dir = %sysget(HOME)/transplant_sas;

/* Import the synthetic transplant data. */
proc import datafile="&project_dir./synthetic_liver_transplant_data.csv"
    out=work.transplant_raw
    dbms=csv
    replace;
    getnames=yes;
    guessingrows=max;
run;

/* Check what SAS imported. */
proc contents data=work.transplant_raw varnum;
run;

/* Check patient IDs and follow-up dates. */
proc sql;
    select count(*) as total_rows,
           count(distinct patient_id) as unique_patients,
           sum(case
                 when missing(tx_date) or missing(followup_date)
                 then 1 else 0
               end) as missing_dates,
           sum(case
                 when not missing(tx_date)
                  and not missing(followup_date)
                  and followup_date < tx_date
                 then 1 else 0
               end) as followup_before_transplant
    from work.transplant_raw;
quit;

/* Check how transplant history, disease, and graft loss are coded. */
proc freq data=work.transplant_raw;
    tables previous_transplant disease_group late_graft_loss / missing;
run;

/* Sort by patient and transplant date. */
proc sort data=work.transplant_raw(where=(not missing(tx_date)))
          out=work.transplant_sorted;
    by patient_id tx_date;
run;

/* Apply the same cohort rules as the R analysis. */
data work.transplant_adults;
    set work.transplant_sorted;
    by patient_id;

    if not first.patient_id then delete;
    if previous_transplant ne 0 then delete;
    if tx_date < '01MAR2002'd or tx_date > '31DEC2021'd then delete;
    if missing(age) or age < 18 then delete;

    if disease_group in ('AIH', 'PBC', 'PSC') then autoimmune = 1;
    else if disease_group = 'Other' then autoimmune = 0;

    followup_years = (followup_date - tx_date) / 365.25;
run;

/* Count graft loss events by disease group. */
proc freq data=work.transplant_adults;
    tables autoimmune * late_graft_loss / missing nopercent norow nocol;
run;

/* Label the disease groups. */
proc format;
    value autogrp
        0 = 'Non-autoimmune'
        1 = 'Autoimmune';
run;

/* Plot graft loss and compare the groups. */
ods graphics on;

/* Save the survival analysis results. */
ods pdf file="&project_dir./synthetic_transplant_results.pdf"
    style=journal;
title "Synthetic Liver Transplant Analysis";

proc lifetest data=work.transplant_adults
              plots=survival(failure atrisk=0 1 3 5 10 test);
    time followup_years * late_graft_loss(0);
    strata autoimmune / test=logrank;
    format autoimmune autogrp.;
    label followup_years = 'Years since transplant';
run;

/* Estimate the unadjusted hazard ratio. */
proc phreg data=work.transplant_adults;
    class autoimmune(ref='Non-autoimmune') / param=ref;
    model followup_years * late_graft_loss(0) = autoimmune
        / ties=efron risklimits;
    format autoimmune autogrp.;
run;

/* Adjust the hazard ratio for age and BMI. */
proc phreg data=work.transplant_adults;
    class autoimmune(ref='Non-autoimmune') / param=ref;
    model followup_years * late_graft_loss(0) = autoimmune age bmi
        / ties=efron risklimits;
    format autoimmune autogrp.;
run;
ods pdf close;
title;

