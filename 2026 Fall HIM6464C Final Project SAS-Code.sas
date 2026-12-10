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

ods text = "^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}";

ods text = 'Age, sex, date of birth, appointments, labs, medical record number or Social Security number, and insurance number are among the variables most likely to be captured correctly in the EHR. Mammograms, Breast Imaging Reporting and Data System (BI-RADS) reports, treatment plans, and results for specimens sent to a specialty lab are more likely to be incomplete and inconsistent. In the Harvard case study, the EHR defaulted to draft and saved the record even though it was unfinished. In addition to being marked draft, the patient''s record was marked normal.';

ods text = 'Missing external healthcare encounters can place patients in the wrong categories. For example, if a provider does not have a patient''s previous records, a patient who was seen at another facility and had tests run there may appear to be a new patient who has never been evaluated for the current condition.';

ods text = 'Patients often seek second opinions because clinicians can reasonably disagree about diagnoses and treatment, especially in complex cases (Bitterman, 2025). When a patient seeks another professional''s opinion after an abnormal result or a result they disagree with, loss to follow-up bias can occur. The patient appears to have stopped receiving care, when in reality they went to another doctor and followed that doctor''s treatment plan. Without documentation of this follow-up, the patient''s record shows a gap.';

ods text = 'Missing outside mammograms also affect results. If a patient gets a mammogram somewhere other than their primary care provider and the results are never sent to be uploaded to their chart, the patient appears overdue for screening. Without the results of the last mammogram, a doctor may have to repeat the test, because mammograms are usually read by comparison with earlier images. The doctor looks for changes over time, however significant or insignificant they may be. Without prior images or an up-to-date medical record, tests, biopsies, and screenings may be duplicated. Doctors also like to review results themselves, regardless of whether another professional has given an opinion on the diagnosis, so pivotal images or results can be missed or misinterpreted.';

ods text = 'Repeating tests and imaging lowers the overall quality of care and slows it down. The patient must wait for results, a physician must review them, and some lab tests must be sent to other facilities. These delays increase the chances of medical errors, misdiagnosis, and delayed diagnosis, and they threaten patient safety. Patients who must repeat past tests, such as biopsies and x-rays, may experience anxiety, stress, unease, and a loss of confidence in their care. Repetition is also a financial burden. Some insurers cover certain labs or tests only once a year, so patients may have to pay out of pocket for repeats. Delayed treatment is usually more expensive as well; for example, removing a small mole for testing costs far less than months of chemotherapy.';

ods text = 'In the Harvard case file, the patient waited 18 months, during which her health declined and she progressed to stage II breast cancer. It is possible that an earlier diagnosis would have kept her illness from progressing to stage II.';

ods text = 'Bitterman, A. D. (2025, April 28). Second opinions are a good idea--but there are caveats. American Medical Association. https://www.ama-assn.org/public-health/prevention-wellness/second-opinions-are-good-idea-there-are-caveats';

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "^{style [fontweight=bold fontsize=12pt] Executive Recommendation}";

ods text = "Prepared for the Chief Quality Officer and Quality Improvement
Committee by the Group 3 health informatics consulting team.";

ods text = "^{style [fontweight=bold fontsize=12pt] Summary of Findings}";

ods text = "Our consulting team was commissioned to evaluate breast cancer
screening performance, identify populations at increased risk
of overdue screening, and assess the reliability of electronic
health record (EHR) data used in organizational quality reporting.

Sprague et al. (2021) identified geographic distance, limited
healthcare resources, and access to specialized services as
important barriers to breast cancer control in rural communities.
The assigned Harvard-affiliated CRICO case study illustrates how
an automated EHR reporting error can lead to incorrect patient
communication and delayed diagnosis. Together, these sources
demonstrate that screening improvement requires both operational
and technological interventions.

Our primary research question examined whether missed appointment
history was associated with being up-to-date on breast cancer
screening among patients aged 40-74 after adjusting for age,
insurance type, rural versus urban residence, and primary care
provider assignment.

Preliminary analysis of 500 patient records identified an overall
documented screening completion rate of 76.4 percent. Screening
completion was 78.9 percent among patients with no missed
appointments, 76.2 percent among patients with one missed
appointment, and 66.2 percent among patients with two missed
appointments. These findings suggest that repeated missed
appointments may help identify patients who would benefit from
targeted outreach.

Rural patients also demonstrated lower documented screening
completion than urban patients, at 70.6 percent and 79.4 percent,
respectively. Final regression estimates and statistical
interpretations should be reconciled with the completed SAS
output before submission.

As discussed in our EHR validity assessment, missing external
imaging and follow-up documentation may incorrectly classify
patients as overdue or lost to follow-up. Incomplete records
may also contribute to duplicate imaging, unnecessary costs,
patient anxiety, and delayed diagnosis. Therefore, documented
screening completion should not be interpreted as a perfect
measure of actual screening performance. The observational
analysis also cannot establish causation.";

ods text = "^{style [fontweight=bold fontsize=12pt] Recommended Intervention 1: Targeted Patient Navigation}";

ods text = "Leadership should implement a patient navigation program that
prioritizes patients with repeated missed appointments and
overdue breast cancer screening. Navigators should identify
individual barriers, facilitate rescheduling, coordinate
transportation assistance, and communicate through patient
preferred contact methods.

The Community Preventive Services Task Force supports patient
navigation as an evidence-based approach to increasing breast
cancer screening. This intervention directly addresses our
primary research question by treating missed appointments as
potential indicators of access barriers rather than patient
noncompliance.

Expected benefits include improved appointment attendance,
increased screening completion, and more equitable access to
preventive services.";

ods text = "^{style [fontweight=bold fontsize=12pt] Recommended Intervention 2: Improve Rural Access}";

ods text = "The organization should pilot partnerships with community
clinics and mobile mammography providers to reduce travel
requirements for rural patients. Extended appointment hours,
coordinated visits, and transportation assistance should also
be evaluated.

Sprague et al. (2021) identified geographic barriers and
limited access to specialized services as important challenges
in rural breast cancer control. Reducing structural barriers
is also consistent with evidence-based cancer screening
recommendations from the Community Preventive Services
Task Force.

Expected benefits include improved rural screening
participation and reduced travel burdens. Partnerships
should include reliable access to diagnostic imaging and
biopsy services when abnormal findings require follow-up.";

ods text = "^{style [fontweight=bold fontsize=12pt] Recommended Intervention 3: Closed-Loop EHR Follow-Up}";

ods text = "The organization should establish an EHR-based workflow that
tracks imaging orders, finalized results, provider acknowledgment,
patient notification, and completion of recommended diagnostic
follow-up.

Automated safeguards should prevent incomplete or unsigned
reports from generating final patient communications.
Unresolved abnormal findings should appear on an exception
dashboard with designated clinical ownership and escalation
procedures.

The assigned CRICO case study demonstrates the potential
patient safety consequences of inappropriate automation
and incomplete reporting.

Expected benefits include fewer unresolved diagnostic
recommendations, improved patient safety, and greater
accountability throughout the breast imaging process.";

ods text = "^{style [fontweight=bold fontsize=12pt] Data Infrastructure Recommendations}";

ods text = "First, the organization should strengthen interoperability
with external imaging facilities through health information
exchange, standardized clinical data exchange, and reliable
patient matching. External imaging reports and prior images
should be reconciled before patients are classified as
overdue whenever possible.

Second, leadership should establish formal data governance
for breast cancer screening measures. This should include
standardized measure definitions, routine validation against
source records, documentation completeness audits, and clear
ownership of quality reporting.

A centralized dashboard should distinguish confirmed overdue
screenings from cases with incomplete external documentation.
EHR templates and automated notification processes should
also undergo periodic testing with frontline clinicians.
These improvements would strengthen organizational decision
making and support appropriate allocation of resources.";

ods text = "^{style [fontweight=bold fontsize=12pt] Measuring Success}";

ods text = "Leadership should monitor three performance indicators over
the next 12 months.

1. Validated breast cancer screening completion rate:
Increase from the preliminary baseline of 76.4 percent to
at least 85 percent. This measures overall preventive care
performance.

2. Screening completion among patients with two missed
appointments: Increase from 66.2 percent to at least
80 percent. This evaluates improvement within the primary
population identified through our analysis.

3. Timely documented follow-up of actionable abnormal
imaging findings: Achieve at least 95 percent within
clinically appropriate timeframes. This measures diagnostic
safety and care coordination.

These proposed targets are planning goals rather than
established organizational benchmarks. Performance should
be stratified by rural versus urban residence, insurance
type, and clinic location. Leadership should review results
quarterly and refine interventions as needed.";

ods text = "^{style [fontweight=bold fontsize=12pt] Final Recommendation}";

ods text = "We recommend that organizational leadership invest in a
phased breast cancer screening quality improvement initiative
combining patient navigation, rural healthcare access,
and EHR-enabled patient safety improvements.

Our preliminary findings identify repeated missed appointments
and rural residence as potential indicators of lower documented
screening completion. However, incomplete clinical records
demonstrate the need for simultaneous investment in data
reliability.

Leadership should begin with a 90-day implementation pilot,
validate baseline measures, assign operational and technical
accountability, and evaluate outcomes quarterly before
expanding the initiative.

Improving screening performance should not be viewed solely
as increasing the number of mammograms performed. The broader
objective is to ensure equitable access, trustworthy clinical
information, timely diagnostic follow-up, and safer patient
care.";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "^{style [fontweight=bold fontsize=14pt] AI Evaluation}";

ods text = "
I selected ChatGPT instead of Microsoft Copilot or Claude
because its ability to synthesize statistical findings,
scientific literature, and health informatics concepts was
particularly useful for developing an executive recommendation.
The intended audience was healthcare leadership, requiring
a professional, concise, and actionable narrative rather
than a highly technical statistical report. ChatGPT effectively
organized the preliminary findings into meaningful recommendations,
connected the proposed interventions to the research question,
and suggested measurable performance indicators. It also helped
distinguish operational barriers associated with missed appointments
from technological challenges associated with incomplete EHR
documentation.
";

ods text = "
Despite these strengths, the AI-generated content required
critical evaluation and independent verification. The original
repository did not contain completed SAS output, so preliminary
statistical calculations require comparison with the final
SAS results. Scientific references, odds ratio interpretations,
and claims regarding intervention effectiveness also require
verification. A potential limitation is that the AI may present
observational associations as stronger evidence than warranted.
Additionally, the proposed performance targets are recommendations
rather than established organizational benchmarks. The AI output
was generally appropriate for the Chief Quality Officer and
Quality Improvement Committee, but human review remains necessary
to ensure statistical accuracy, appropriate interpretation,
and organizational feasibility. This experience demonstrates
that generative AI can support healthcare communication and
decision-making but should not replace independent analysis,
source verification, or professional accountability.
";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
