/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): Aleeza Beg, Cassandra Fiaseu, Daniel Johnson*/
/* Group #: 9*/
/* GitHub URL: https://github.com/Aleezanb/HIM6464_Final_Project_Group9.git*/
/* Research Question: Among patients ages 40–74 in this health system, is annual wellness visit completion associated with being documented as up to date on breast cancer screening after accounting for age, insurance type, and rural or urban residence?*/

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "\\Client\C$\Users\bisze\Desktop\HIM6464\Final Project";

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/

ods html path="\\Client\C$\Users\bisze\Desktop\HIM6464\Final Project"
file="Final_Project.html"
style=htmlblue;

title;
footnote;

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Research Question}

Among patients ages 40–74 in this health system, is annual wellness visit completion associated with being documented as up to date on breast cancer screening after accounting for age, insurance type, and rural or urban residence?

Hypothesis:
Patients aged 40-74 who complete their annual wellness visit are more likely to be documented as up to date on breast cancer screening than patients who do not complete an annual wellness visit, after adjusting for age, insurance type, and rural or urban residence.
";

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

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
