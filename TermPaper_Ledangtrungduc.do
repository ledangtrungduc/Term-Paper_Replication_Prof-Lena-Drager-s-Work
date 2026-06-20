*Are survey expectations theory - consistent? The role of central bank communication and news:
/*Data: "This data included: DATE OF SURVEY
PERSONAL FINANCES
BUSINESS CONDITIONS
INFLATION EXPECTATIONS
DEMOGRAPHICS
GAS PRICE EXPECTATIONS"
INCOME DEMOGRAPHICS
*/
*Le Dang Trung Duc - 21523002
*  -------------------------------------------This is the Consumer/Household/Main part ------------------------------------
cd "D:\VGU\GFE\ATMD_Econometrics and Data Science_Macroeconomics with Micro Data_WS2024\Term Paper"

import delimited "D:\VGU\GFE\ATMD_Econometrics and Data Science_Macroeconomics with Micro Data_WS2024\Term Paper\AA8yW1Sk.csv", clear

*clean data:
gen date_str = string(yyyymm)
gen year = substr(date_str, 1, 4)
gen month = substr(date_str, 5, 2)
gen YYYYmQ = year + "m" + string(real(month))

drop yyyymm

*I want to truncate top 2% and bottom 2% of the data to exclude the outlier:

* For INEXQ2
summarize inexq2, detail
local lower_inexq2 = r(p2)    // 2nd percentile
local upper_inexq2 = r(p98)   // 98th percentile

* For PX1Q2
summarize px1q2, detail
local lower_px1q2 = r(p2)    // 2nd percentile
local upper_px1q2 = r(p98)   // 98th percentile

*Truncate between -5 and 30 to exclude extreme forecasts (Original Paper)
tabulate px1q2, missing
destring px1q2, replace
drop if missing(px1q2)
keep if px1q2 >= -5 & px1q2 <= 30 

destring inexq2, replace
drop if missing(inexq2)

drop if rinc == 8 | rinc == 9


**** Measure the consistency of macroeconomic expectations:

** Income Fisher Equation:
gen rince = inexq2 - px1q2

gen Fisher_consistency = .
replace Fisher_consistency = 1 if (rinc == 1 & rince > 0) | (rinc == 3 & rince == 0) | (rinc == 5 & rince < 0)
replace Fisher_consistency = 0 if Fisher_consistency == .

* Create categories for rinc values
gen category = .
replace category = 1 if rinc == 1
replace category = 3 if rinc == 3
replace category = 5 if rinc == 5

* Now calculate percentages of consistent vs inconsistent for each category

*label define ConsistencyLabel 1 "Consistent" 0 "Inconsistent"
label values Fisher_consistency ConsistencyLabel
tabulate category Fisher_consistency, summarize(rince)
tabulate category Fisher_consistency, row


** Phillip Curves:


/*Now we construct the new equations for philipcurve:
I use the question with the variable :"PX1q1" if people choose 
*/
*We are doing qualitative things:
replace px1q1 = 3 if px1q1 == 2

gen category_2 = .
replace category_2 = 1 if unemp == 1 // Unemployment increases
replace category_2 = 3 if unemp == 3 // Unemployment stays the same
replace category_2 = 5 if unemp == 5 // Unemployment decreases

gen Phillip_Consistency = .
replace Phillip_Consistency = 1 if unemp == 1 & px1q1 == 5 // UNEMP increases, px1q1 decreases
replace Phillip_Consistency = 1 if unemp == 5 & px1q1 == 1 // UNEMP decreases, px1q1 increases
replace Phillip_Consistency = 1 if unemp == 3 & px1q1 == 3 // Both stay the same
replace Phillip_Consistency = 0 if Phillip_Consistency == . // Any case not consistent is marked as inconsistent

label define ConsistencyLabel 1 "Consistent" 0 "Inconsistent"
label values Phillip_Consistency ConsistencyLabel
tabulate category_2 Phillip_Consistency, summarize(px1q1)
tabulate category_2 Phillip_Consistency, row

** Now we plot the consistency over time:
gen time = monthly(YYYYmQ, "YM") // Convert string "1987m1" to numeric monthly date
format time %tm                 // Apply Stata's monthly date format for readability

*Income Fisher Equation:



gen consistent_fisher = .
replace consistent_fisher = 1 if (rinc == 1 & rince > 0) | (rinc == 3 & rince == 0) | (rinc == 5 & rince < 0)
replace consistent_fisher = 0 if consistent_fisher == .

egen fisher_consistency = mean(consistent_fisher), by(YYYYmQ)
list YYYYmQ time if _n <= 10  // View the original string and the converted numeric variable

twoway (line fisher_consistency time, lcolor(blue) lwidth(medium)), ///
       title("Income Fisher Equation Consistency Over Time") ///
       xtitle("Time (YYYYmQ)") ytitle("Share Consistent") ///
       xlabel(, angle(45))
	 


*Phillip Curve
gen consistent_phillips = .
replace consistent_phillips = 1 if (unemp == 1 & px1q1 == 5) | (unemp == 5 & px1q1 == 1) | (unemp == 3 & px1q1 == 3)
replace consistent_phillips = 0 if consistent_phillips == .

egen phillips_consistency = mean(consistent_phillips), by(YYYYmQ)

twoway (line phillips_consistency time, lcolor(blue) lwidth(medium)), ///
       title("Phillip Curve Consistency Over Time") ///
       xtitle("Time (YYYYm)") ytitle("Proportion Consistent") ///
       xlabel(, angle(45))


*Taylor Rule:


* This will consider both unemployment and expected inflation in Taylor Rule!
gen TaylorConsistency = .
replace TaylorConsistency = 1 if ((ratex == 1 & unemp == 5) | (ratex == 5 & unemp == 1)) & (ratex == px1q1) // Consistent cases
replace TaylorConsistency = 1 if ratex == 3 & unemp == 3 & px1q1 == 3 // Stay the same for all
replace TaylorConsistency = 0 if TaylorConsistency == . // All other cases are inconsistent
label define ConsistencyLabel1 1 "Consistent" 0 "Inconsistent"
label values TaylorConsistency ConsistencyLabel1
tab TaylorConsistency

* Now, we consider it seperately for unemployment and inflation:

*For unemployment:

gen Unemp_Interest_Consistency = .
replace Unemp_Interest_Consistency = 1 if (ratex == 1 & unemp == 5) | (ratex == 5 & unemp == 1) // Opposite directions
replace Unemp_Interest_Consistency = 1 if ratex == 3 & unemp == 3 // Both stay the same
replace Unemp_Interest_Consistency = 0 if Unemp_Interest_Consistency == . // All other cases are inconsistent
label define UnempInterestLabel 1 "Consistent" 0 "Inconsistent"
label values Unemp_Interest_Consistency UnempInterestLabel
tab Unemp_Interest_Consistency

 * For Inflation:
 
gen Inflation_Interest_Consistency = .
replace Inflation_Interest_Consistency = 1 if ratex == px1q1 // Same direction
replace Inflation_Interest_Consistency = 0 if Inflation_Interest_Consistency == . // All other cases are inconsistent
label define InflationInterestLabel 1 "Consistent" 0 "Inconsistent"
label values Inflation_Interest_Consistency InflationInterestLabel
tab Inflation_Interest_Consistency

* Now, we consider it seperately:
* Ensure your time variable is in a proper date format

gen date_monthly = time
format date_monthly %tm

* Exclude ZLB period (January 2008 to December 2015)

* Count total and consistent observations by month for unemployment
egen total_unemp_per_month = count(Unemp_Interest_Consistency), by(date_monthly)
egen consistent_unemp_per_month = total(Unemp_Interest_Consistency == 1), by(date_monthly)

* Calculate percentage consistency for unemployment
gen consistency_percentage_unemp = (consistent_unemp_per_month / total_unemp_per_month) * 100

* Count total and consistent observations by month for inflation
egen total_inflation_per_month = count(Inflation_Interest_Consistency), by(date_monthly)
egen consistent_inflation_per_month = total(Inflation_Interest_Consistency == 1), by(date_monthly)

* Calculate percentage consistency for inflation
gen consistency_percentage_inflation = (consistent_inflation_per_month / total_inflation_per_month) * 100

replace consistency_percentage_unemp = . if date_monthly >= tm(2008m1) & date_monthly <= tm(2015m12)
replace consistency_percentage_inflation = . if date_monthly >= tm(2008m1) & date_monthly <= tm(2015m12)


twoway (line consistency_percentage_unemp date_monthly, lcolor(blue)), ///
       title("Consistency with Taylor Rule by Unemployment") ///
       xlabel(, angle(45)) ylabel(0(10)100, grid) ///
       ytitle("Percentage Consistent") xtitle("Time")
	   
twoway (line consistency_percentage_inflation date_monthly, lcolor(green)), ///
       title("Consistency with Taylor Rule by Expected Inflation") ///
       xlabel(, angle(45)) ylabel(0(10)100, grid) ///
       ytitle("Percentage Consistent") xtitle("Time")
*Calculate the conditional mean/ unconditional mean
summarize consistency_percentage_unemp
summarize consistency_percentage_inflation
summarize phillips_consistency
summarize fisher_consistency


*Calculate the unconditional mean:
list Inflation_Interest_Consistency if !missing(Inflation_Interest_Consistency)
tabulate Inflation_Interest_Consistency
gen binary = Inflation_Interest_Consistency // i just want to test the this is unconditonal group or conditional group
summarize binary

save "TermPaper.dta", replace

*Now, we do regression to figure out what component will affect the consistency of consumer expectations:

*Now merging with the CPI_Inflation data from FRED St Louis:

import delimited "CPI.csv", clear
gen date_monthly = mofd(date(observation_date, "YMD"))
format date_monthly %tm
save "CPI_fixed.dta", replace
use "TermPaper.dta", clear
merge m:1 date_monthly using "CPI_fixed.dta"
rename corestickm159sfrbatl CPI_Inflation
save "TermPaper.dta", replace

*Calculate the volatility of CPI inlfation:

use "TermPaper.dta", clear
duplicates drop date_monthly, force
sort date_monthly
gen CPI_inflation_lag = CPI_Inflation[_n-1]
gen inflation_change = CPI_Inflation - CPI_inflation_lag
gen squared_inflation_change = inflation_change^2
rangestat (sum) volatility = squared_inflation_change, interval(date_monthly -5 0)
list date_monthly CPI_inflation inflation_change squared_inflation_change volatility if !missing(volatility)
keep date_monthly volatility

save "CPI_volatility.dta", replace

use "TermPaper.dta", clear
drop _merge
merge m:1 date_monthly using "CPI_volatility.dta"
save "TermPaper.dta", replace

*calculate the unemployment gap:

import delimited "unemployment_rate.csv", clear
gen date_monthly = mofd(date(observation_date, "YMD"))
format date_monthly %tm
tsset date_monthly
tsfilter hp unemp_cyclical = unrate, smooth(14400)
gen unemp_trend = unrate - unemp_cyclical
gen unemp_gap = (unrate/unemp_trend-1)*100
tsline unemp_gap
save "unemp_gap.dta", replace
use "TermPaper.dta", clear
drop _merge
merge m:1 date_monthly using "unemp_gap.dta"
save "TermPaper.dta", replace

*calculate the year on year oil price growth (oil)

import delimited "oil_price.csv", clear
gen date_monthly = mofd(date(observation_date, "YMD"))
format date_monthly %tm
collapse (mean) avg_oil_price = dcoilwtico, by(date_monthly)
tsset date_monthly
gen oil_price_lag = L12.avg_oil_price
gen yoy_growth = ((avg_oil_price - oil_price_lag) / oil_price_lag) * 100
save "oil_price.dta", replace
use "TermPaper.dta", clear
drop _merge
merge m:1 date_monthly using "oil_price.dta"
keep if date_monthly >= tm(1987m1) & date_monthly <= tm(2025m1)

** Create the annoncement dummy for each announcement

gen FFTarget94t = 0
replace FFTarget94t = 1 if date_monthly >= tm(1994m2)

gen BalanceofRisk00t = 0
replace BalanceofRisk00t = 1 if date_monthly >= tm(2000m1)

gen Votes02t = 0
replace Votes02t = 1 if date_monthly >= tm(2002m3)

gen ForwardGuidance03t = 0
replace ForwardGuidance03t = 1 if date_monthly >= tm(2003m8)

gen PressConference11t = 0
replace PressConference11t = 1 if date_monthly >= tm(2011m4)

gen ExplicitTarget12t = 0
replace ExplicitTarget12t = 1 if date_monthly >= tm(2012m1)

gen Covid20 = 0
replace Covid20 = 1 if date_monthly >= tm(2020m4)

encode marry, gen(marry_numeric)
encode sex, gen(sex_numeric)
encode educ, gen(edu_numeric)

drop if missing(marry_numeric) | missing(sex_numeric) | missing(edu_numeric)

* Merging with income_demograhic
save "TermPaper.dta", replace
use "TermPaper.dta", clear
import delimited "income_demographic.csv", clear
save "income_demographic.dta", replace
use "TermPaper.dta", clear
drop _merge
merge 1:1 caseid using "income_demographic.dta"
encode ytl50, gen(income_numeric)
rename volatility CPI_volatility


*Run Probit Regression: 

* Income Fisher Equation:
probit consistent_fisher yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20
* Phillip Equation:
probit consistent_phillips yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20
	   
replace TaylorConsistency = . if yyyy >= 2008 & yyyy <= 2015

* Taylor Consistentcy:
probit TaylorConsistency yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20
	   
gen all_relation = (consistent_fisher == 1 & consistent_phillips == 1 & TaylorConsistency == 1)
replace all_relation = . if yyyy >= 2008 & yyyy <= 2015
* All relation:
probit all_relation yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20
save "TermPaper.dta", replace



* Now we gonna merge the data with the price gap as the proxy for the policy:

use "gasoline-price-data.dta", clear
/*keep if country == "United States"
gen monthly_date = ym(year, month)
format monthly_date %tm
rename monthly_date date_monthly
keep date_monthly bmgap2015adj
duplicates drop date_monthly, force
*/
save "gasoline-price-data.dta", replace

use "TermPaper.dta", clear
keep if yyyy >= 1987 & yyyy <= 2024
drop _merge
save "TermPaper.dta", replace
use "gasoline-price-data.dta", clear
merge 1:m date_monthly using "TermPaper.dta"
save "TermPaper_2.dta", replace

use "TermPaper_2.dta", clear
*just for Taylor RUle
*drop if date_monthly >= tm(2008m1) & date_monthly <= tm(2015m12)

* Step 1: Load the master dataset
use "TermPaper_2.dta", clear  // Replace with your actual master dataset path
drop _merge
save "TermPaper_2.dta", replace

* Step 2: Import the "Newsheard.csv" file
import delimited "Newsheard.csv", clear  // Replace with your actual CSV file path

* Step 3: Merge the datasets on the CASEID variable

merge 1:1 caseid using "TermPaper_2.dta"

* Step 4: Check the result of the merge
tab _merge  // This will show how many matches were found and how many were unmatched

* Optionally, clean up by dropping the merge indicator variable (_merge)
drop _merge

* Drop all rows with any missing values in any variable
*drop if missing(all_relation) 

* Create the dummy variables based on the values in the "news" column

* If the person reports 73, create credit_tight with value 1 and 0 for others
gen news_credit_tight = (news1 == "73")

* If the person reports 33, create credit_easy with value 1 and 0 for others
gen news_credit_easy = (news1 == "33")

* If the person reports 23, create news_u_low with value 1 and 0 for others
gen news_u_low = (news1 == "23")

* If the person reports 63, create news_u_high with value 1 and 0 for others
gen news_u_high = (news1 == "63")

* If the person reports 71, create new_price_low with value 1 and 0 for others
gen news_price_low = (news1 == "71")

* If the person reports 72, create price_high_high with value 1 and 0 for others
gen news_price_high = (news1 == "72")


probit consistent_fisher yoy_growth CPI_volatility CPI_Inflation unemp_gap /// 
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric /// 
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 /// 
       news_credit_tight news_credit_easy news_u_low news_u_high news_price_low news_price_high
	   
probit consistent_phillips yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 ///
	   news_credit_tight news_credit_easy news_u_low news_u_high news_price_low news_price_high
	   
probit TaylorConsistency yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 ///
	   news_credit_tight news_credit_easy news_u_low news_u_high news_price_low news_price_high	   

probit all_relation yoy_growth CPI_volatility CPI_Inflation unemp_gap ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 ///
	   news_credit_tight news_credit_easy news_u_low news_u_high news_price_low news_price_high	  
	   
save "TermPaper_2.dta", replace

*Run regression for oil price gap (exclude out of my term paper)
/*probit all_relation yoy_growth CPI_volatility CPI_Inflation unemp_gap bmgap2015adj ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 

probit consistent_phillips yoy_growth CPI_volatility CPI_Inflation unemp_gap bmgap2015adj ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 

probit consistent_fisher yoy_growth CPI_volatility CPI_Inflation unemp_gap bmgap2015adj ///
       i.marry_numeric i.sex_numeric i.region i.edu_numeric i.income_numeric ///
       FFTarget94t BalanceofRisk00t Votes02t ///
       ForwardGuidance03t PressConference11t ExplicitTarget12t Covid20 
*/

