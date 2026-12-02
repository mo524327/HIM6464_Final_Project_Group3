/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): Monir Moghaddas*/
/* Group #: 3*/
/* GitHub URL: */
/* Research Question: Among patients aged 40-74, how is a history of missed appointments associated with the likelihood of being up-to-date on breast cancer screening after adjusting for age, insurance type, rural versus urban residence, and primary care provider assignment? */

/*************************************************************************/
/* LIBNAME STATEMENT */
/*************************************************************************/

libname final "\\net.ucf.edu\Users\KnightsDrive\mo524327\Final Project";

proc contents data=final.bc;
run;

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/

ods html path="\\net.ucf.edu\Users\KnightsDrive\mo524327\Final Project"
file="Final_Project.html"
style=htmlblue;

ods graphics on;
ods escapechar='^';

title;
footnote;

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Research Question}

Among patients aged 40-74, how is a history of missed
appointments associated with the likelihood of being
up-to-date on breast cancer screening after adjusting
for age, insurance type, rural versus urban residence,
and primary care provider assignment?

Hypothesis:
Patients with a history of missed appointments are
less likely to be up-to-date on breast cancer screening.

";

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/
ods escapechar='^';

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

Data Preparation and Formats";

proc format;
    value noshowfmt
        0 = '0 Missed Appointments'
        1 = '1 Missed Appointment'
        2 = '2 Missed Appointments';
run;

data final.bc_data;
    set final.bc;

    if Up_To_Date_Screening = 'Yes' then Screening = 1;
    else if Up_To_Date_Screening = 'No' then Screening = 0;

    label
        Age = 'Patient Age'
        Race_Ethnicity = 'Race and Ethnicity'
        Insurance = 'Insurance Type'
        Rural_Urban = 'Patient Residence'
        No_Show_History = 'Missed Appointment History'
        PCP_Assigned = 'Primary Care Provider Assigned'
        Up_To_Date_Screening = 'Breast Cancer Screening Status'
        Screening = 'Screening Completion';

    format No_Show_History noshowfmt.;
run;

/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc means data=final.bc_data n mean std min max maxdec=2;
    var Age;
run;

proc freq data=final.bc_data;
    tables Race_Ethnicity
           Insurance
           Rural_Urban
           No_Show_History
           PCP_Assigned
           Up_To_Date_Screening / missing;
run;

title;

/*************************************************************************/
/* TABLE 2: RESEARCH QUESTION ANALYSIS                                    */
/*************************************************************************/

title1 "Table 2. Breast Cancer Screening by Missed Appointment History";

proc freq data=final.bc_data;
    tables No_Show_History*Up_To_Date_Screening
           / chisq nocol nopercent;
run;

title;


/*************************************************************************/
/* GRAPH 1                                                              */
/*************************************************************************/

title1 "Figure 1. Breast Cancer Screening by Missed Appointment History";

proc sgplot data=final.bc_data;
    vbar No_Show_History / response=Screening
                           stat=mean
                           datalabel;
    format Screening percent8.1;

    xaxis label="Missed Appointment History";
    yaxis label="Screening Completion Rate"
          values=(0 to 1 by 0.2)
          grid;
run;

title;


/*************************************************************************/
/* GRAPH 2                                                              */
/*************************************************************************/

title1 "Figure 2. Breast Cancer Screening by Patient Residence";

proc sgplot data=final.bc_data;
    vbar Rural_Urban / response=Screening
                       stat=mean
                       datalabel;
    format Screening percent8.1;

    xaxis label="Patient Residence";
    yaxis label="Screening Completion Rate"
          values=(0 to 1 by 0.2)
          grid;
run;

title;

/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression: Missed Appointments and Screening";

proc logistic data=final.bc_data;
    class No_Show_History (ref='0 Missed Appointments') / param=ref;
    model Screening(event='1') = No_Show_History;
run;

title;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression: Missed Appointments and Screening";

proc logistic data=final.bc_data;
    class No_Show_History (ref='0 Missed Appointments')
          Insurance (ref='Commercial')
          Rural_Urban (ref='Urban')
          PCP_Assigned (ref='Yes') / param=ref;

    model Screening(event='1') = No_Show_History
                                Age
                                Insurance
                                Rural_Urban
                                PCP_Assigned;
run;

title;

/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}

Write here
";

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Include:

* Summary of findings
* Recommended interventions
* Data infrastructure recommendations
* Metrics to monitor
* Final recommendation
";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Discuss the following 1-2 paragraphs:
•	Why that AI platform was selected instead of the others
•	What the AI did well
•	What information was missing
•	What information required verification
•	Any potential inaccuracies
•	Whether the output was appropriate for the audience

";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
