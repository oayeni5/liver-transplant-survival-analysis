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

/* Save the Kaplan-Meier graph as a PNG. */
ods listing gpath="&project_dir.";
ods graphics on / reset=index width=760px height=520px
    imagename="sas_kaplan_meier" outputfmt=png;
proc lifetest data=work.transplant_adults
              plots=survival(failure atrisk=0 1 3 5 10 test);
    time followup_years * late_graft_loss(0);
    strata autoimmune / test=logrank;
    format autoimmune autogrp.;
    label followup_years = 'Years since transplant';
run;
ods listing close;

/* Estimate the unadjusted hazard ratio. */
ods output ParameterEstimates=work.cox_unadjusted;
proc phreg data=work.transplant_adults;
    class autoimmune(ref='Non-autoimmune') / param=ref;
    model followup_years * late_graft_loss(0) = autoimmune
        / ties=efron risklimits;
    format autoimmune autogrp.;
run;

/* Adjust the hazard ratio for age and BMI. */
ods output ParameterEstimates=work.cox_adjusted;
proc phreg data=work.transplant_adults;
    class autoimmune(ref='Non-autoimmune') / param=ref;
    model followup_years * late_graft_loss(0) = autoimmune age bmi
        / ties=efron risklimits;
    format autoimmune autogrp.;
run;
ods pdf close;
title;

/* Keep the autoimmune result from each model. */
data work.cox_plot;
    length model $30;
    set work.cox_unadjusted(in=unadjusted) work.cox_adjusted;
    where upcase(Parameter) = "AUTOIMMUNE";

    if unadjusted then model = "Unadjusted";
    else model = "Adjusted";

    keep model HazardRatio HRLowerCL HRUpperCL;
run;

proc print data=work.cox_plot noobs;
    format HazardRatio HRLowerCL HRUpperCL 6.3;
run;

/* Plot the hazard ratios and confidence intervals. */
ods listing gpath="&project_dir.";
ods graphics on / reset=index width=760px height=330px
    imagename="sas_hazard_ratio_plot" outputfmt=png;

title "Late Graft Loss by Autoimmune Status";
footnote "Autoimmune versus non-autoimmune | Synthetic data";
footnote2 "Adjusted model includes age and body mass index (BMI).";

proc sgplot data=work.cox_plot;
    scatter x=HazardRatio y=model /
        xerrorlower=HRLowerCL
        xerrorupper=HRUpperCL
        markerattrs=(symbol=circlefilled color=CX176B87 size=10)
        errorbarattrs=(color=CX176B87 thickness=2);

    refline 1 / axis=x lineattrs=(color=gray pattern=shortdash);

    xaxis label="Hazard ratio (95% confidence interval)";
    yaxis discreteorder=data reverse display=(nolabel)
       	offsetmin=0.20 offsetmax=0.20;
run;
ods listing close;

title;
footnote;

/* Label the two follow-up outcomes. */
proc format;
    value graftstatus
        0 = "Censored"
        1 = "Late graft loss";
run;

/* Count patients by autoimmune group and follow-up outcome. */
ods listing gpath="&project_dir.";
ods graphics on / reset=index width=760px height=400px
    imagename="sas_graft_loss_counts" outputfmt=png;

title "Late Graft Loss and Censored Follow-up";
footnote "Synthetic adult cohort";

proc sgplot data=work.transplant_adults;
    format autoimmune autogrp. late_graft_loss graftstatus.;
    vbar autoimmune / group=late_graft_loss groupdisplay=cluster datalabel;
    xaxis label="Autoimmune status";
    yaxis label="Number of patients" grid;
    keylegend / title="Follow-up outcome";
run;

ods listing close;
title;
footnote;

/* Put age and BMI into one column for the two panels. */
data work.patient_characteristics;
    set work.transplant_adults;
    length measure $20;

    measure = "Age (years)";
    value = age;
    output;

    measure = "BMI (kg/m2)";
    value = bmi;
    output;

    keep autoimmune measure value;
run;

/* Save the two box plots as one image. */
ods listing gpath="&project_dir.";
ods graphics on / reset=index width=760px height=550px
    imagename="sas_patient_characteristics" outputfmt=png;

title "Age and BMI by Autoimmune Status";
footnote "Synthetic adult cohort";

proc sgpanel data=work.patient_characteristics;
    format autoimmune autogrp.;
    panelby measure / columns=1 uniscale=column novarname;
    vbox value / category=autoimmune fillattrs=(color=CX176B87);
    colaxis label="Autoimmune status";
    rowaxis display=(nolabel) grid;
run;

ods listing close;
title;
footnote;