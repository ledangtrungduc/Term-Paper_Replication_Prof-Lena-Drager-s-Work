# Are Survey Expectations Theory-Consistent? The Role of Central Bank Communication and News
*(Replication and Extension Project)*

**Author:** Le Dang Trung Duc (21523002)  
**Lecturer:** Dr. Giang Nghiem  
**Institution:** Vietnamese-German University / Goethe Business School  
**Course:** Econometrics and Data Science: Macroeconomics with Micro Data  

---

## 📖 Project Overview
This repository contains the replication and extension of the study by Prof. Lena Dräger, Michael J. Lamla, and Damjan Pfajfar (2016). The project investigates whether the general public and professional forecasters form macroeconomic expectations that are consistent with core economic theories:
1. **The Fisher Equation** (Income and GDP)
2. **The Phillips Curve**
3. **The Taylor Rule**

Building upon the original framework, this term paper **extends the analysis timeframe to cover 1986–2025** (including the COVID-19 pandemic period) and incorporates data from the **Survey of Professional Forecasters (SPF)** to contrast household expectations with professional estimates. It also evaluates how central bank communication strategies (sender channel) and media news (receiver channel) impact the theoretical consistency of these expectations.

## 📂 Repository Structure
Due to GitHub's file size limitations and data redistribution policies regarding large-scale micro-data, the raw `.dta` and `.xlsx` files are **not** included in this repository. 

* `Termpaper_SPF_Ledangtrungduc.do`: The comprehensive Stata do-file containing all steps for data cleaning, merging, variable construction (e.g., extracting 12-month rolling averages, identifying consistency dummy variables), and the Probit regression models.
* `Termpaper_Ledangtrungduc_21523002.docx`: The full academic term paper detailing the theoretical background, methodology, empirical results, and discussion.
* `README.md`: This documentation file.

## 📊 Data Availability & Replication Instructions
To fully replicate this study, you will need to gather data from the following public and institutional sources:

1. **Michigan Survey of Consumers:** Micro-data covering monthly expectations of U.S. households on inflation, unemployment, and interest rates.
2. **Survey of Professional Forecasters (SPF):** Maintained by the Federal Reserve Bank of Philadelphia (used for the GDP Fisher Equation extension).
3. **FRED Database (St. Louis Fed):** Macroeconomic time-series variables including CPI, 3-Month Treasury Bill (TB3MS), Unemployment Rate, and Oil Price Growth.

**Replication Steps:**
1. Download the raw datasets from the sources listed above.
2. Ensure the raw files are placed in your working directory.
3. Open `Termpaper_SPF_Ledangtrungduc.do` in Stata.
4. Modify the working directory (`cd`) at the beginning of the script to match your local folder path.
5. Run the script to execute the data merging process, generate consistency variables, and output the time-series plots and regression results.

## 🚀 Methodology Highlights
* **Consistency Definitions:** Extracted qualitative and quantitative responses to define binary dummy variables representing alignment with the Fisher Equation, Phillips Curve, and Taylor Rule.
* **Communication Dummies:** Tracked major Fed milestones (e.g., 1994 Federal Funds target announcement, 2012 Explicit 2% Target, and the 2020 COVID-19 new financing announcement).
* **Estimation:** Applied Probit regression models controlling for household socio-demographic characteristics (gender, age, income, education, etc.) to estimate Average Marginal Effects (AMEs).

## 💡 Key Findings
* **Theory Alignment:** U.S. households demonstrate the highest consistency with the Fisher Equation (approx. 45.4%), followed by the Phillips Curve (24.2%) and the Taylor Rule (12.76%). Professional forecasters exhibit substantially higher theoretical alignment over time.
* **Sender Channel (Fed Communication):** Specific communication milestones, such as the introduction of the explicit 2% inflation target in 2012 and emergency COVID-19 announcements, significantly improved consistency with the Fisher Equation and Phillips Curve.
* **Receiver Channel (News):** Asymmetric effects of news were observed. Exposure to negative economic news (high inflation, rising unemployment) strongly disrupted consumers' theoretical consistency, whereas positive news generally supported it.

## 📚 References
* Dräger, L., Lamla, M. J., & Pfajfar, D. (2016). *Are survey expectations theory-consistent? The role of central bank communication and news.* European Economic Review, 85, 84-111.
* For the full list of references, please consult the uploaded Term Paper document.
