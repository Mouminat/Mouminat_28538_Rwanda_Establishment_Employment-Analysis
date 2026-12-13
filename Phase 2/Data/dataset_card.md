# Dataset Card

## 1. Dataset Information

- **Dataset name:** Rwanda Establishment Census 2023
- **Publisher:** National Institute of Statistics of Rwanda (NISR)
- **Source:** [NISR Microdata Catalogue](https://microdata.statistics.gov.rw/index.php/catalog/112)
- **Reference ID:** rwa-nisr-rec-2023-V0.1
- **Data collection year:** 2023
- **Download date:** 28 November 2026
- **File name:** `data-rwa-nisr-ec-2023v2.dta`
- **File format:** Stata (.dta)
- **File size:** 47.31 MB
- **Records in downloaded file:** 269,326
- **Variables:** 68
- **Unit of analysis:** Institutions / establishments
- **Geographical coverage:** Rwanda

## 2. Purpose of the Dataset

The dataset contains information about establishments operating in Rwanda. It supports analysis of their geographical distribution, economic activities, characteristics, and employment.

It will be used for the academic project **Rwanda Establishment Distribution and Employment Analysis System**.

## 3. Intended Use

The dataset will be used to:

- Analyze establishment distribution across Rwanda.
- Examine establishments by district and economic activity.
- Compare establishments by size and formal/informal status.
- Analyze employment characteristics.
- Develop a normalized relational database using Oracle SQL and PL/SQL.
- Generate analytical reports and visual summaries.

## 4. Data Access and Licence

- **Access classification:** Listed in the NISR catalogue as public-use microdata.
- **Redistribution permission:** Not yet verified. Check NISR's Microdata Release Policy before publishing or sharing the original file.
- **Licence:** To be confirmed from the official access conditions.

## 5. Initial Data Quality Observations

The initial inspection of the downloaded file identified:

- 17,103 exact duplicate rows.
- 28,076 rows belonging to duplicate groups.
- 25 variables containing missing values.
- Five variables with more than 97% missing values.

These observations require further investigation. Missing values may be valid depending on questionnaire skip patterns. Duplicate records must also be examined before deciding whether they are errors.

**Important:** The original raw dataset will remain unchanged. Any cleaning will be performed on a separate working copy during the appropriate project phase.

## 6. Record Count Discrepancy

The downloaded file contains 269,326 records, while the NISR catalogue metadata reports 269,194 cases.

The difference is 132 records. This discrepancy will be investigated and documented before data cleaning.

## 7. Limitations

- The dataset represents the 2023 census period, not live establishment information.
- Missing values may affect some analyses.
- The difference between the catalogue case count and downloaded record count requires investigation.
- Data redistribution conditions must be verified before sharing the raw file.

## 8. Source Reference

National Institute of Statistics of Rwanda. Rwanda Establishment Census 2023.

https://microdata.statistics.gov.rw/index.php/catalog/112