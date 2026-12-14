SELECT
    job_country,
    COUNT(*) AS job_count,
    SUM(CASE WHEN job_work_from_home = TRUE THEN 1 ELSE 0 END) AS remote_count,
    ROUND(100.0 * SUM(CASE WHEN job_work_from_home = TRUE THEN 1 ELSE 0 END) / COUNT(*), 1) AS remote_pct
FROM job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND job_country IN (
        'Austria', 'Belgium', 'Bulgaria', 'Croatia', 'Cyprus', 'Czechia', 'Denmark',
        'Estonia', 'Finland', 'France', 'Germany', 'Greece', 'Hungary', 'Ireland',
        'Italy', 'Latvia', 'Lithuania', 'Luxembourg', 'Malta', 'Netherlands', 'Norway',
        'Poland', 'Portugal', 'Romania', 'Slovakia', 'Slovenia', 'Spain', 'Sweden',
        'Switzerland', 'United Kingdom'
    )
GROUP BY
    job_country
ORDER BY
    job_count DESC;

SELECT
    job_country,
    job_id,
    job_title,
    job_title_short,
    salary_year_avg,
    salary_hour_avg
FROM job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND job_country IN (
        'Austria', 'Belgium', 'Bulgaria', 'Croatia', 'Cyprus', 'Czechia', 'Denmark',
        'Estonia', 'Finland', 'France', 'Germany', 'Greece', 'Hungary', 'Ireland',
        'Italy', 'Latvia', 'Lithuania', 'Luxembourg', 'Malta', 'Netherlands', 'Norway',
        'Poland', 'Portugal', 'Romania', 'Slovakia', 'Slovenia', 'Spain', 'Sweden',
        'Switzerland', 'United Kingdom'
    ) 
    SELECT
    skills,
    COUNT(DISTINCT job_postings_fact.job_id) AS demand_count,
    ROUND(AVG(salary_year_avg) / 1.08, 0) AS avg_salary_eur
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_country IN (
        'Austria', 'Belgium', 'Bulgaria', 'Croatia', 'Cyprus', 'Czechia', 'Denmark',
        'Estonia', 'Finland', 'France', 'Germany', 'Greece', 'Hungary', 'Ireland',
        'Italy', 'Latvia', 'Lithuania', 'Luxembourg', 'Malta', 'Netherlands', 'Norway',
        'Poland', 'Portugal', 'Romania', 'Slovakia', 'Slovenia', 'Spain', 'Sweden',
        'Switzerland', 'United Kingdom'
    )
GROUP BY
    skills
HAVING
    COUNT(DISTINCT job_postings_fact.job_id) >= 10
ORDER BY
    demand_count DESC,
    avg_salary_eur DESC
LIMIT 15;