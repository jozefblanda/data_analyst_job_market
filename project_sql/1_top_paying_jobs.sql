/*
Question: What are the top paying data analyst jobs?
- Keeps only Data Analyst postings with a stated yearly salary
- LEFT JOIN adds the company name and keeps jobs even without a matching company
- Sorts by salary and returns the top 10
*/

SELECT
    job_id,
    job_title,
    job_country,
    salary_year_avg,
    name AS company_name
FROM job_postings_fact
LEFT JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
