# Are Survey Expectations Theory-Consistent? The Role of Central Bank Communication and News
*(Replication and Extension Project)*

**Author:** Le Dang Trung Duc (21523002)  
**Lecturer:** Dr. Giang Nghiem  
**Institution:** Vietnamese-German University / Goethe Business School  
**Course:** Econometrics and Data Science: Macroeconomics with Micro Data  

---

## 📖 Project Overview
This repository contains the replication and extension of the foundational study by Prof. Lena Dräger, Michael J. Lamla, and Damjan Pfajfar (2016). The primary focus of this project is to investigate whether U.S. households form macroeconomic expectations that are consistent with core economic theories: The Fisher Equation, The Phillips Curve, and The Taylor Rule.

Building upon the original framework, this analysis extends the timeframe of the U.S. consumer micro-data to cover 1986–2025, capturing critical economic periods including the COVID-19 pandemic. While the core analysis heavily centers on the general public, it incorporates Survey of Professional Forecasters (SPF) data to serve as a benchmark, contrasting household expectations against professional estimates. Furthermore, the paper evaluates how central bank communication strategies (the sender channel) and media news (the receiver channel) uniquely impact the theoretical consistency of U.S. households' economic expectations.
## 📂 Repository Structure
This repository includes the cleaned datasets and Stata scripts required to reproduce the analysis. It is structured into two main components: the general household analysis and the Survey of Professional Forecasters (SPF) extension.

*   `TermPaper_Ledangtrungduc.dta`: The processed dataset containing micro-data for the general household analysis.
*   `TermPaper_Ledangtrungduc.do`: The primary Stata script for analyzing the household dataset, generating consistency dummies, and executing Probit regression models.
*   `Term_paper_SPF.dta`: The processed dataset for the Survey of Professional Forecasters (SPF).
*   `Termpaper_SPF_Ledangtrungduc.do`: The Stata script specifically dedicated to processing, merging, and analyzing the SPF data.
*   `Termpaper_Ledangtrungduc_21523002.docx`: The comprehensive academic paper detailing the theoretical background, methodology, empirical results, and discussion.
*   `README.md`: This documentation file.

## 📊 Data Sources
The cleaned `.dta` files provided in this repository were compiled using raw datasets from the following public and institutional sources:

*   **Michigan Survey of Consumers:** Micro-data covering the monthly expectations of U.S. households regarding inflation, unemployment, and interest rates.
*   **Survey of Professional Forecasters (SPF):** Maintained by the Federal Reserve Bank of Philadelphia, utilized for the GDP Fisher Equation extension.
*   **FRED Database (St. Louis Fed):** Macroeconomic time-series variables including the CPI, 3-Month Treasury Bill (TB3MS), Unemployment Rate, and Oil Price Growth.

## ⚙️ Replication Instructions
To replicate the results, you can directly use the datasets provided in this repository:

1.  Clone or download this repository to your local machine.
2.  Ensure both `.dta` files and `.do` files are placed within your designated local working directory.
3.  **For Household Analysis:** Open `TermPaper_Ledangtrungduc.do` using Stata. Modify the working directory path (`cd`) at the very beginning of the script to match your local environment, then run the script.
4.  **For SPF Analysis:** Open `Termpaper_SPF_Ledangtrungduc.do` using Stata. Modify the working directory path (`cd`) accordingly, and execute the script.

## 🚀 Methodology Highlights
*   **Consistency Definitions:** Extraction of qualitative and quantitative survey responses to construct binary dummy variables representing alignment with the Fisher Equation, Phillips Curve, and Taylor Rule.
*   **Communication Dummies:** Tracking of major Federal Reserve milestones, including the 1994 Federal Funds target announcement, the 2012 Explicit 2% Target, and the 2020 COVID-19 emergency financing interventions.
*   **Estimation Strategy:** Application of Probit regression models, controlling for household socio-demographic characteristics (gender, age, income, education) to estimate Average Marginal Effects (AMEs).

## 💡 Key Findings
*   **Theory Alignment:** U.S. households demonstrate the highest consistency with the Fisher Equation (approx. 45.4%), followed by the Phillips Curve (24.2%) and the Taylor Rule (12.76%). 
*   **Professional Divergence:** As anticipated, professional forecasters exhibit a substantially higher and more stable degree of theoretical alignment over time compared to the general public.
*   **The Sender Channel:** Specific Fed communication milestones, notably the introduction of the explicit 2% inflation target in 2012 and the COVID-19 announcements, significantly enhanced public consistency with the Fisher Equation and Phillips Curve.
*   **The Receiver Channel:** The impact of media news is highly asymmetric. Exposure to negative economic news (e.g., surging inflation, rising unemployment) strongly disrupts consumers' theoretical consistency, whereas positive economic news generally reinforces it.
