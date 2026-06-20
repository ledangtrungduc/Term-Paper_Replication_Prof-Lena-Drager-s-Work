

********************************This file is extended version for Professional Forcaster**************************
*Le Dang Trung Duc - 21523002

cd "D:\VGU\GFE\ATMD_Econometrics and Data Science_Macroeconomics with Micro Data_WS2024\Term Paper"

import excel "Individual_NGDP.xlsx", sheet("NGDP") firstrow clear
save nominal_gdp.dta, replace

import excel "Individual_PGDP.xlsx", sheet("PGDP") firstrow clear
save gdp_price_index.dta, replace

*Now, we have to merge the dataset:

use nominal_gdp.dta, clear
merge 1:1 YEAR ID QUARTER using gdp_price_index.dta
drop _merge  // Remove merge indicator after checking

* Create a new column for year and column:

gen year_quarter = string(YEAR) + "q" + string(QUARTER)

gen tq_date = yq(YEAR, QUARTER)
format tq_date %tq  // Displays as 1987q4

*drop all the year befor 1987 q4 in the data:
drop if tq_date < yq(1987, 4)
* calculate the implied real GDP:
drop if missing(NGDPA) | missing(PGDPA)
drop if NGDPA == "#N/A" | PGDPA == "#N/A"
destring NGDPA, replace
destring PGDPA, replace
*calculate GDP Current year:
gen real_gdp_current = (NGDPA / PGDPA) * 100
*Calculate GDP one-year-ahead:
drop if NGDPB == "#N/A" | PGDPB == "#N/A"
destring NGDPB, replace
destring PGDPB, replace
gen real_gdp_one_year_ahead = (NGDPB / PGDPB) * 100

save "Term_paper_SPF.dta", replace

* Now i want to merge with the data frame:
import excel "Individual_RGDP.xlsx", clear firstrow

merge 1:1 YEAR ID QUARTER using "Term_paper_SPF.dta"

keep YEAR ID tq_date RGDPA QUARTER RGDPB real_gdp_current real_gdp_one_year_ahead

drop if tq_date < yq(1987, 4)
drop if missing(YEAR) | missing(ID) | missing(real_gdp_current) | missing(tq_date) | missing(RGDPA)

*Calculating exactly as the instruction from the original paper of Professor Lena 

list RGDPA if regexm(RGDPA, "[^0-9.]")

drop if RGDPA == "#N/A" 
destring RGDPA, replace

drop if RGDPB == "#N/A" 
destring RGDPB, replace

gen diff_percent = abs(real_gdp_current - RGDPA) / RGDPA * 100
gen consistent_theory_Fisher = (diff_percent <= 0.1)

gen diff_percent_1 = abs(real_gdp_one_year_ahead - RGDPB) / RGDPB * 100
gen consistent_theory_Fisher2 = (diff_percent_1 <= 0.1)

*Now, i want to draw a graph:

* Step 1: Calculate the total number of consistent people (1s) for each year
bysort YEAR: egen yearly_sum_consistency = total(consistent_theory_Fisher2 == 1)

* Step 2: Calculate the total number of observations for each year
bysort YEAR: egen total_observations = total(!missing(consistent_theory_Fisher2))

* Step 3: Calculate the share of consistency for each year
gen share_consistency = yearly_sum_consistency / total_observations

* Step 4: Create a line plot for the share of consistency over the years
twoway (line share_consistency YEAR, sort lwidth(medium) lcolor(blue)) /// 
       (lowess share_consistency YEAR, lcolor(green) lwidth(medium)), /// 
    title("Consistent Expectations with Fisher Equation Over Time") /// 
    xtitle("Time") ytitle("Share of Consistent Expectations") /// 
    yscale(r(0 1)) legend(label(1 "Raw Consistency") label(2 "Smoothed Consistency")) 
    


/* THis part was excluded from the term paper!!

    Variable |        Obs        Mean    Std. dev.       Min        Max
-------------+---------------------------------------------------------
consistent~y |      5,096    .8402669    .3663943          0          1

* Now we will consider the calculation for the consistence with the Philip Curve:

save "Term_paper_SPF.dta", replace
*merge this dataset with the macroeconomics to run regression:

* Step 1: Load the data
use "cpi_inflation - Copy.dta", clear

* Step 2: Convert the observation_date to Stata's date format if needed
gen date = date(observation_date, "YMD")
format date %td

* Step 3: Declare the time series structure using tsset
tsset date

* Step 4: Calculate the 12-month rolling average
tssmooth ma corestickm159sfrbat1_12m = corestickm159sfrbatl, window(12)

* Step 5: Save the result to a new file (optional)
save "cpi_with_12_month_avg.dta", replace



import excel using "Individual_CPI.xlsx", sheet("CPI") firstrow clear
save "Individual_CPI.dta", replace
* Load UNEMP data
import excel using "Individual_UNEMP.xlsx", sheet("UNEMP") firstrow clear
save "Individual_UNEMP.dta", replace
* Load master data
use "Term_paper_SPF.dta", clear
* Merge CPI data
merge 1:1 YEAR ID QUARTER using "Individual_CPI.dta"
drop _merge
* Merge UNEMP data
merge 1:1 YEAR ID QUARTER using "Individual_UNEMP.dta"
drop if missing(YEAR) | missing(ID) | missing(real_gdp_current) | missing(tq_date) | missing(RGDPA)
save "Term_paper_SPF.dta", replace

*calculate the average inflation (CPI) in the last 12 months:

use cpi_inflation.dta, clear

gen date_stata = date(observation_date, "YMD")  

format date_stata %td  

* Extract the year from the date
gen year = year(date_stata)

* Calculate the average CPI for each year
collapse (mean) corestickm159sfrbatl, by(year)

* Display the results
list year corestickm159sfrbatl
save yearly_avg_cpi.dta, replace

sort year

tsset year

gen lag_corestick = L.corestickm159sfrb
rename lag_corestick CPI_data
save yearly_avg_cpi.dta, replace

*Now we do the same thing with the unemployment rate (calculate the average 12 months)
use unemp_gap.dta, clear
gen date_stata = date(observation_date, "YMD")  
format date_stata %td  
gen year = year(date_stata)
collapse (mean) unrate, by(year)
sort year
tsset year
gen unemployment_data = L.unrate
save yearly_avg_unemployment.dta, replace

*Now, we are going to merge two data files for our master data file:
* Load the master dataset
use Term_paper_SPF.dta, clear
drop _merge
rename YEAR year
merge m:1 year using yearly_avg_cpi.dta
tab _merge
drop _merge  // Drop merge indicator if not needed
merge m:1 year using yearly_avg_unemployment.dta
tab _merge
drop _merge  // Drop merge indicator if not needed

drop if year <= 1985
rename corestickm159sfrbatl CPI_Inflation
save "Term_paper_SPF.dta", replace

import excel "Individual_TBILL.xlsx", sheet("TBILL") firstrow clear
save Individual_TBILL.dta, replace

use Term_paper_SPF.dta, clear
rename year YEAR
merge 1:1 ID YEAR QUARTER using Individual_TBILL.dta, keepusing(TBILLA TBILLB)
tab _merge
drop _merge
sort YEAR ID
drop if missing(ID) | missing(YEAR) | missing(unrate) | missing(TBILLA) | missing(TBILLB)

save "Term_paper_SPF.dta", replace
* process the interest rate from FRED:

import excel "TB3MS.xlsx", sheet("Monthly") firstrow clear
gen year = year(observation_date)
collapse (mean) TB3MS, by(year)
rename year YEAR
sort YEAR
tsset YEAR
gen Tbill_data = L.TB3MS
save TB3MS_Yearly_Avg.dta, replace

*Merge interest rate with my master data:
use Term_paper_SPF.dta, clear
merge m:1 YEAR using TB3MS_Yearly_Avg.dta
save "Term_paper_SPF.dta", replace



*CONSISTENT WITH THE PHILLIP-CURVE:

* Drop rows where CPIB is "#N/A"
drop if CPIB == "#N/A"

* Drop rows where UNEMPB is "#N/A"
drop if UNEMPB == "#N/A"

destring CPIB, replace force
destring UNEMPB, replace force

gen consistent_Phillip_Curve = (UNEMPB > unemployment_data) & (CPIB < CPI_data)

save "Term_paper_SPF.dta", replace

sort tq_date

* Create a time series plot showing the consistency over time
bysort YEAR: egen yearly_sum_consistency_Phillip = total(consistent_Phillip_Curve == 1)

* Step 2: Calculate the total number of observations for each year
bysort YEAR: egen total_observations_Phillip = total(!missing(consistent_Phillip_Curve))

* Step 3: Calculate the share of consistency for each year
gen share_consistency_Phillip = yearly_sum_consistency_Phillip / total_observations_Phillip

* Step 4: Create a line plot for the share of consistency over the years
twoway (line share_consistency_Phillip YEAR, sort lwidth(medium) lcolor(blue)) /// 
       (lowess share_consistency_Phillip YEAR, lcolor(green) lwidth(medium)), /// 
    title("Share of Consistent Expectations with Phillip Curve Over Time") /// 
    xtitle("Time") ytitle("Share of Consistent Expectations") /// 
    yscale(r(0 1)) legend(label(1 "Raw Consistency") label(2 "Smoothed Consistency")) /// 

	
twoway (line share_consistency_Phillip YEAR, sort lwidth(medium) lcolor(blue)) ///
       (lowess share_consistency_Phillip YEAR, lcolor(green) lwidth(medium)), ///
    title("Share of Consistent Expectations with Phillip Curve Over Time") ///
    xtitle("Time") ytitle("Share of Consistent Expectations") ///
    yscale(r(0 1)) legend(label(1 "Raw Consistency") label(2 "Smoothed Consistency"))
	
