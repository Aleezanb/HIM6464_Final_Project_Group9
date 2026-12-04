/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): Aleeza Beg, Cassandra Fiaseu, Daniel Johnson*/
/* Group #: 9*/
/* GitHub URL: https://github.com/Aleezanb/HIM6464_Final_Project_Group9.git*/
/* Research Question: Among patients ages 40â€“74 in this health system, is annual wellness visit completion associated with being documented as up to date on breast cancer screening after accounting for age, insurance type, and rural or urban residence?*/

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "\\Client\C$\Users\bisze\Desktop\HIM6464\Final Project";

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/
ods graphics on;

ods html path="\\Client\C$\Users\bisze\Desktop\HIM6464\Final Project"
file="Final_Project.html"
style=htmlblue;

title;
footnote;
ods text = "Group 9 GitHub repository: https://github.com/Aleezanb/HIM6464_Final_Project_Group9";

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/
ods escapechar='^';

ods text = "
^{style [font_weight=bold font_size=14pt] Research Question}
^{newline}
Among patients ages 40-74 in this health system, is annual wellness visit completion associated with being documented as up to date on breast cancer screening after accounting for age, insurance type, and rural or urban residence?
^{newline}
Hypothesis:
Patients aged 40-74 who complete their annual wellness visit are more likely to be documented as up to date on breast cancer screening than patients who do not complete an annual wellness visit, after adjusting for age, insurance type, and rural or urban residence.
";

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}
^{newline}
Data Preparation and Formats";

proc format;

value yesnofmt
	0='No'
	1='Yes';
	
run;

data final.bc;
	set final.bc;
	
	if 40 <= Age <= 49 then Age_Group='40-49';
    else if 50 <= Age <= 59 then Age_Group='50-59';
    else if 60 <= Age <= 69 then Age_Group='60-69';
    else if 70 <= Age <= 74 then Age_Group='70-74';
    
    label
    Screening_UTD = "Up-to-Date Breast Cancer Screening"
    AWV = "Annual Wellness Visit Completed"
    Age = "Patient Age"
    Age_Group = "Age Group"
    Insurance = "Insurance Type"
    Rural_Urban = "Residence Location";
    
    format Screening_UTD yesnofmt.
    	     AWV yesnofmt.;
run;


/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc freq data=final.bc;
    tables Age_Group
           Insurance
           Rural_Urban
           Annual_Wellness_Visit
           Up_To_Date_Screening
           / nocum;
run;

title1 "Table 2. Annual Wellness Visit by Breast Cancer Screening Status";

proc freq data=final.bc;
	tables Annual_Wellness_Visit*Up_to_Date_Screening
	/ nocol norow;
run;

/*************************************************************************/
/* GRAPH 1                                                              */
/*************************************************************************/

title1 "Figure 1. Breast Cancer Screening Status by AWV Completion";

proc sgplot data=final.bc;
	vbar Annual_Wellness_Visit /
		group=Up_To_Date_Screening
		groupdisplay=cluster
		stat=percent
		datalabel;
	
	xaxis label="Annual Wellness Visit";
	yaxis label="Percent";
run;

/*************************************************************************/
/* GRAPH 2                                                              */
/*************************************************************************/

title1 "Figure 2. Up_To_Date Screening by Insurance Type";

proc sgplot data=final.bc;
	vbar Insurance / 
		group=Up_To_Date_Screening
		groupdisplay=cluster
		stat=percent
		datalabel;
		
	xaxis label="Insurance Type";
	yaxis label="Percent";
run;

/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=final.bc descending;

	class Annual_Wellness_Visit(ref='No') / param=ref;
	
	model Up_To_Date_Screening = 
		  Annual_Wellness_Visit;
		  
	oddsratio Annual_Wellness_Visit;
		  
run;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=final.bc descending;
	
	class Annual_Wellness_Visit(ref='No')
		  Insurance(ref='Commercial')
		  Rural_Urban(ref='Urban')
		  / param = ref;
		  
	model Up_To_Date_Screening =
		  Annual_Wellness_Visit
		  Age
		  Insurance
		  Rural_Urban;
		  
	oddsratio Annual_Wellness_Visit;
	oddsratio Insurance;
	oddsratio Rural_Urban;
run;

/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}
^{newline}
Age and wellness visits that have been completed in the health system are 
more likely to be captured on a consistent basis because the system
records that information during patient registration and patient encounters.
Screening and follow-up can be harder to verify when patients get their care
outside of the health system. In our analysis, 78.8% of patients who completed
a wellness visit were documented as upto date on screening, compared to 71.2%
of those who did not. A wellness visit also gives the care team an opportunity
to ask the patient if they've had a recent mammogram and update their chart.
Some of the observed difference could therefore reflect more complete
documentation. Also, if outside mammograms are missing more often for rural
patients, the EHR could overstate the rural screening gap. The dataset 
includes indicators for outside imaging and follow-up completion, but it lacks
the dates and original imaging reports needed to independently verify whether
screening and follow-up occurred on time.
^{newline}
Missing images from prior mammograms can also affect what happens at the next 
mammogram. Without previous images for comparison, a radiologist might call a 
patient back to evaluate a finding that has been stable for years. That can
mean additional testing, expense, travel, and anxiety for the patient. The 
assigned Harvard case showed a more serious safety issue. The patient
completed her mammogram, but the radiologist's recommendation for further
testing remained in a draft; meanwhile, an automated letter told the patient 
and her provider that the result was normal. Her breast cancer diagnosis was 
delayed by 18 months. For leadership, the screening rates are useful for 
identifying groups that warrant closer review. Checking outside imaging
records and verifying follow-up after abnormal results would help determine
where patients are missing care and where the organization is missing
documentation.


";

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}
^{newline}
Summary of Findings:
^{newline}
Breast cancer remains a significant public health concern, and routine mammography screening is one of the most effective strategies for early detection and improved patient outcomes. Organizational quality reports indicate that breast cancer screening rates within the health system remain below desired performance targets and may vary across patient populations and geographic regions. Because of this, our consulting team was tasked with evaluating breast cancer screening performance, identifying potential disparities, assessing the quality and completeness of available electronic health record (EHR) data, and developing evidence based recommendations to improve screening outcomes.
The article by Sprague et al. (2021) highlights several barriers that contribute to lower breast cancer screening rates among rural populations, including transportation challenges, limited access to specialty care, workforce shortages, and fragmented healthcare delivery. Similarly, the Harvard EHR case study demonstrated how failures in EHR communication and follow up processes can contribute to delayed cancer diagnoses and potential patient harm. Together, these findings underline the importance of improving access to preventive screening services while also ensuring the accuracy, completeness, and reliability of EHR quality measures. Such efforts are essential for supporting informed organizational decision making, improving patient outcomes, and advancing quality improvement initiatives.
The primary research question guiding this analysis was: Among patients aged 40â€“74 in this health system, is annual wellness visit completion associated with being documented as up to date on breast cancer screening after accounting for age, insurance type, and rural versus urban residence?
This analysis examined the relationship between annual wellness visit participation and breast cancer screening status among 500 patients between the ages of 40 and 74 years. Overall, 76.4% of patients were documented as current with recommended breast cancer screening, while 68.8% had completed an annual wellness visit. Patients who attended a wellness visit demonstrated higher screening adherence, with 78.8% documented as up to date compared with 71.2% among those who did not attend a wellness visit. Logistics further indicated that completion of an annual wellness visit was associated with greater odds of being current with breast cancer screening recommendations. Although the unadjusted association did not reach statistical significance. After acounting for age, insurance type, and rural or urban residence, patients who completed the annual wellness vist were 1.55 times more likely to be documented as up to date on breast cancer screening, as compared to those who did not (p=0.0498).
Several limitations of the available EHR-derived data should be considered when interpreting these results. Mammography services completed outside of the health system may not have been fully documented within this system's EHR, potentially leading to patients being misclassified as overdue for their screening. Also the dataset lacks information on factors that may influence screening participation, including family history of breast cancer, access to transportation, and socioeconomic conditions. These factors may affect both wellness visit attendance and screening completion rates, creating the potential for unmeasured confounding.
^{newline}
Recommended Interventions:
^{newline}
	Intervention 1 - Screening Reminder System
	Research demonstrates that automated reminders delivered through patient portals, text messages, and phone calls increase preventive screening completion rates by improving patient awareness. The expected benefit is improved breast cancer screening rates, and increased patient engagement with preventive care.
^{newline}
	Intervention 2 - Mobile Mammography and Patient Outreach Program
	The Harvard research article outlined how rural populations have lower breast cancer screening rates due to travel distances, and shortages of providers in rural areas. Expanding to mobile mammography services can provide rural popualtions access to care. The expected benefit is improved access to mammography services, resulting in increased screening participation among rural patients.
^{newline}
	Intervention 3 - Health Information Exchange Implementation
	Interoperable health information systems allow providers to view a patient's entire record of screenings even if mammography was completed outside of the current healthcare system.The expected benefit of this would be more improved data quality, accurate reporting, and improved preventive care outcomes.
^{newline}
Data Infrastructure Recommendations
^{newline}
Create a standard place in the EHR to record the date of an outside mammogram, the imaging facility, whether the final report was received, and any recommended follow-up. When a patient reports having a mammogram elsewhere, the care team should check the HIE or request the report directly from the imaging center. Assign each pending request to a team member and keep it on a shared worklist until the report is reviewed and the record is updated. If the report recommends additional testing, assign a provider to track that follow-up through completion.
^{newline}
Metrics to Monitor
^{newline}
Review three measures monthly. First, calculate the percentage of eligible patients ages 40â€“74 who are documented as up to date on screening. Report this separately for rural and urban patients so leadership can see whether the gap changes over time. Second, among outside mammograms reported by patients, track the percentage with a final report on file within 30 days of notification. Third, among patients whose imaging follow-up was due that month, track the percentage who completed it by the recommended date. Record the mammogram date separately from the date the report was received so leadership can distinguish newly completed screenings from earlier screenings that were recently documented.
^{newline}
Final Recommendation
^{newline}
Prioritize a pilot to obtain outside mammogram reports and track recommended follow-up to completion. In our sample, 76.4% of patients were documented as up to date. For a patient who appears overdue, the next step depends on whether a screening is due or an outside report is missing. A reliable way to identify those patients will help staff direct reminders and rural outreach where they are needed. After three months, leadership should review the pilot measures and use the remaining rural and urban screening gaps to guide further investment.
^{newline2}
Appendix A: AI Prompt
^{newline}
Prompt Submitted to ChatGPT
^{newline}
Draft an executive recommendation for a Chief Quality Officer regarding breast cancer screening performance in a regional healthcare system. Include a summary of findings, limitations of EHR data, recommendations for evidence-based interventions, data infrastructure improvements, metrics for measuring success and a final recommendation regarding organizational investment. Use a professional healthcare quality improvement tone.
^{newline}
Appendix B: Original AI-Generated Output
^{newline}
Output generated by ChatGPT
^{newline}
Breast cancer screening remains an important quality improvement priority for the organization. Current performance reports indicate that screening rates vary across patient populations and geographic regions, particularly among rural residents. In addition, leadership has expressed concerns regarding the accuracy and completeness of EHR-derived quality measures following review of a recent case involving delayed breast cancer diagnosis caused by failures in communication and follow-up tracking.
The purpose of this assessment was to evaluate whether annual wellness visits are associated with documented breast cancer screening completion among women aged 40â€“74 years. Analysis of 500 eligible patients found that 76.4% were documented as up to date on breast cancer screening and 68.8% had completed an annual wellness visit. Patients who completed an annual wellness visit were more likely to be documented as up to date on screening compared with patients who did not complete a wellness visit. Logistic regression analysis demonstrated higher odds of screening completion among patients who completed annual wellness visits.
While these findings suggest that preventive care encounters may improve screening performance, interpretation should be made cautiously. Mammograms performed outside the health system may not be documented within the EHR. Missing external imaging records, incomplete follow-up information, and documentation inconsistencies may contribute to inaccurate quality measures and create patient safety concerns.
^{newline}
Summary of Findings
^{newline}
Statement of the Problem
^{newline}
Breast cancer screening is a key preventive service that supports early identification of disease and improves treatment outcomes. Despite national screening recommendations, performance within this healthcare system has not consistently met organizational goals. Leadership expressed concerns regarding variations in screening rates across demographic and geographic populations, particularly among patients residing in rural communities. Because of this, our analytics team was asked to assess breast cancer screening performance, explore factors associated with screening completion, identify potential disparities, and evaluate the reliability of the available EHR data used for quality reporting.
This assessment was informed by both the scientific literature and real world challenges associated with health information management. Sprague et al. (2021) identified several obstacles that negatively affect breast cancer screening in rural populations, including reduced access to healthcare services, transportation limitations, and challenges related to care coordination. In addition, the Harvard EHR case study illustrated how incomplete clinical information and breakdowns in follow up communication can contribute to delayed diagnoses and adverse patient outcomes. Together, these sources emphasize the importance of improving access to screening while ensuring that data used for quality measurement accurately reflects patient care.
^{newline}
Primary Research Question
^{newline}
Among patients aged 40 to 74 years within this healthcare system, is completion of an annual wellness visit associated with documented breast cancer screening status after controlling for age, insurance coverage, and place of residence?
^{newline}
Major Findings
^{newline}
A total of 500 patients were included in the analysis. Most patients were documented as current with breast cancer screening recommendations (76.4%), while 68.8% had completed an annual wellness visit. The study population consisted primarily of urban residents (66.0%), with rural patients accounting for 34.0% of the sample. Commercial insurance was the most common payer type, representing 49.2% of patients.
Analysis revealed a positive relationship between annual wellness visit attendance and breast cancer screening status. Among patients who completed an annual wellness visit, 78.8% were documented as up to date on screening, compared with 71.2% of patients who had not completed a wellness visit. Logistics further demonstrated that patients who attended an annual wellness visit had approximately 1.5 times greater odds of being documented as current with breast cancer screening recommendations compared with those who did not attend a wellness visit. The results suggest that wellness visits may serve as an important mechanism for promoting preventive care and identifying patients who require cancer screening services.
Overall, the findings support the value of annual wellness visits as a potential point of intervention for increasing breast cancer screening participation and improving preventive care delivery across the organization.
^{newline}
Major Limitations of EHR-Derived Data
^{newline}
Several limitations should be considered when interpreting these results. Screening examinations completed outside the healthcare system may not be captured within the organization's EHR, potentially resulting in patients being incorrectly classified as overdue for screening. Similarly, follow up imaging, diagnostic services, and specialist consultations obtained through external providers may not be reflected in the available dataset.
The dataset also lacks information on several factors that may influence screening participation, including family history of breast cancer, access to transportation, socioeconomic conditions, education level, provider recommendations, and patient preferences. These factors may affect both wellness visit attendance and screening utilization, creating the potential for unmeasured confounding.
Additionally, inaccuracies related to documentation practices, delayed record entry, and limited exchange of information between healthcare organizations may compromise the completeness of EHR based quality measures. As demonstrated in the Harvard case study, gaps in clinical documentation and communication can affect both organizational reporting and patient safety. Therefore, while the results offer valuable insight into breast cancer screening performance, they should be interpreted within the context of these inherent limitations.
^{newline}
Recommended Interventions
^{newline}
Intervention 1: Enhanced Patient Reminder and Recall Program
^{newline}
Evidence from preventive care research demonstrates that automated reminders delivered through patient portals, text messaging, telephone calls, and mailed notifications improve compliance with recommended cancer screenings.
^{newline}
Expected Benefits:
^{newline}
Increased breast cancer screening rates
^{newline}
Improved preventive care engagement
^{newline}
Earlier detection of breast cancer
^{newline}
Better organizational quality performance
^{newline}
Intervention 2. Mobile Mammography and Rural Outreach Services
^{newline}
The literature on rural breast cancer control identifies transportation barriers, travel distance, workforce shortages, and limited healthcare access as major contributors to lower screening participation among rural populations. Expanding mobile mammography services and rural outreach clinics can improve access to care.
^{newline}
Expected Benefits:
^{newline}
Improved screening participation among rural residents
^{newline}
Reduced geographic disparities
^{newline}
Increased early detection opportunities
^{newline}
Improved equity in healthcare delivery
^{newline}
Intervention 3. Health Information Exchange Integration and Follow-Up Monitoring
^{newline}
Strengthening interoperability between healthcare organizations would improve capture of mammography studies performed outside the health system. Automated follow-up monitoring systems can also help ensure timely management of bugs or incidents.
^{newline}
Expected Benefits:
^{newline}
Improved data quality and reporting accuracy
^{newline}
Reduced duplicate imaging procedures
^{newline}
Better continuity of care
^{newline}
Enhanced patient safety and reduced risk of delayed diagnosis
^{newline}
Data Infrastructure Recommendations
^{newline}
To improve organizational decision making, the following health informatics initiatives should be implemented:
1.	Expand Health Information Exchange Participation
^{newline}
Establish electronic connectivity with regional imaging centers and partner organizations.
^{newline}
Automate importation of external mammography results into the EHR
^{newline}
2.	Implement Automated Preventive Care Dashboards
^{newline}
Develop real time quality dashboards that identify patients overdue for screening.
^{newline}
Create automated alerts for abnormal mammography findings requiring follow-up.
^{newline}
These improvements will support more accurate reporting, stronger population health management, and improved quality improvement initiatives.

";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] AI Evaluation}
^{newline}
For this project, ChatGPT was selected as the primary generative AI platform because it is particularly effective at generating organized, professional reports for leadership audiences. Compared with Microsoft Copilot and Claude, ChatGPT produced a structured executive summary that closely matched the format required for this assignment. The platform was useful for translating statistics and research evidence into language that would be understandable to the Chief Quality Officer and the Quality Improvement Committee. Because this project required both data interpretation and strategic recommendations, ChatGPT provided a strong starting point for drafting the executive recommendation. The AI-generated output performed well in organizing information into logical sections, summarizing the key findings, and proposing evidence based interventions. The recommendations regarding patient reminders, rural outreach programs, and health information exchange improvements aligned with the literature and quality improvement principles discussed throughout the course. 
The output was also written in a professional tone appropriate for healthcare leadership. However, several important limitations were identified. The AI did not have direct access to the dataset and therefore could not independently verify descriptive statistics, logistics, odds ratios or confidence intervals. All findings required verification against the SAS output before being included in the final report. Additionally, the AI did not automatically account for all EHR related limitations discussed in the Harvard case study and occasionally provided generalized recommendations that required modification to better reflect the organization's specific findings. Human review was necessary to ensure accuracy and appropriate interpretation of the results. Potential inaccuracies could arise if AI-generated content is accepted without validation, particularly when discussing statistical significance or drawing conclusions from incomplete data. Overall, the AI-generated output was appropriate for the intended executive audience because it provided a clear, concise summary and actionable recommendations. However, it functioned best as a drafting tool rather than a replacement for professional judgment, verification, and evaluation of the evidence.

";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;

