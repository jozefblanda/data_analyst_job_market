/*
Question: Which EU countries have the most data analyst job postings?
- Keeps only Data Analyst postings from EU countries
- Counts the postings in each country
- Returns the 15 countries with the most postings
*/

SELECT
    job_country,
    COUNT(*) AS job_count
FROM job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND job_country IN (
        'Austria', 'Belgium', 'Bulgaria', 'Croatia', 'Cyprus', 'Czechia', 'Denmark',
        'Estonia', 'Finland', 'France', 'Germany', 'Greece', 'Hungary', 'Ireland',
        'Italy', 'Latvia', 'Lithuania', 'Luxembourg', 'Malta', 'Netherlands', 'Poland',
        'Portugal', 'Romania', 'Slovakia', 'Slovenia', 'Spain', 'Sweden'
    )
GROUP BY job_country
ORDER BY job_count DESC
LIMIT 15;
