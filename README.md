# Data Analyst Job Market Analysis

## Introduction
📊 I am looking for my first data role, so I used SQL to find out what the market asks for. This project looks at 💰 the top paying data analyst jobs, 🌍 where the jobs are in the EU, 🔥 the most requested skills and 📈 which skills are worth learning.

🔍 SQL queries: [project_sql folder](/project_sql/)

## Background
I hold a Master's degree in Information Management from the University of Economics in Bratislava and I am targeting junior data analyst positions, mainly in Prague. I wanted to base my learning plan and job search on data instead of guessing.

This project is based on [Luke Barousse's SQL Course](https://lukebarousse.com/sql), which also provides the dataset. I adapted the analysis to my own questions, including a look at the EU job market.

### Questions I wanted to answer
1. What are the top paying data analyst jobs?
2. Which EU countries have the most data analyst job postings?
3. Which skills are most in demand for data analysts?
4. Which skills do the top 100 paying jobs require?
5. Which skills are the most optimal to learn?

## Tools I Used
- **SQL:** querying and analysing the data.
- **PostgreSQL:** database for the job posting data.
- **Visual Studio Code:** writing and running the queries.
- **Git & GitHub:** version control and sharing the project.
- **Claude (AI):** help with preparing the charts from my query results and drafting this README.

## The Analysis

### 1. Top Paying Data Analyst Jobs
I filtered data analyst postings with a stated yearly salary and sorted them from the highest.

```sql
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
```

| Job title | Company | Country | Yearly salary ($) |
|-----------|---------|---------|------------------:|
| Data Analyst | Mantys | India | 650,000 |
| Data base administrator | ЛАНИТ | Belarus | 400,000 |
| Director of Safety Data Analysis | Torc Robotics | United States | 375,000 |
| HC Data Analyst, Senior | Illuminate Mission Solutions | United States | 375,000 |
| Sr Data Analyst | Illuminate Mission Solutions | United States | 375,000 |
| Head of Infrastructure Management & Data Analytics | Citigroup, Inc | United States | 375,000 |
| Head of Data Analytics | Care.com | United States | 350,000 |
| Data Analyst | Anthropic | United States | 350,000 |
| Director of Analytics | Meta | United States | 336,500 |
| Research Scientist | OpenAI | United States | 285,000 |

**Findings:**
- Salaries in the top 10 range from $285,000 to $650,000.
- 8 of the 10 postings are from the United States.
- Many are senior or leadership roles, and some titles (database administrator, research scientist) are not typical analyst jobs. These are not realistic expectations for a junior.

### 2. Where Are the Jobs in the EU?
I counted data analyst postings in EU countries and kept the top 15.

```sql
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
```

![Data analyst job postings by EU country](assets/1_jobs_by_country.png)
*Bar graph showing the top 15 EU countries by number of data analyst job postings; Claude generated this graph from my SQL query results*

**Findings:**
- **France** leads with 13,855 postings, about 25% of the top 15 total, followed by **Germany** (7,141) and **Spain** (5,182).
- **Czechia**, my main target, has 988 postings and ranks 12th.
- **Austria** (2,196) and **Poland** (3,179) are larger markets close to home.
- **Slovakia** did not make the top 15.

### 3. Most In-Demand Skills
This query counts how many data analyst postings mention each skill.

```sql
SELECT
    skills,
    COUNT(skills_job_dim.job_id) AS demand_count
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
GROUP BY skills
ORDER BY demand_count DESC
LIMIT 5;
```

| Skill | Demand count |
|-------|-------------:|
| SQL | 92,628 |
| Excel | 67,031 |
| Python | 57,326 |
| Tableau | 46,554 |
| Power BI | 39,468 |

**Findings:**
- **SQL** is clearly the most requested skill.
- **Excel** is still second, so it remains a core tool.
- **Python** and a visualisation tool (**Tableau** or **Power BI**) complete the top 5.

### 4. Skills for Top Paying Jobs
I took the 100 top paying jobs with a CTE and joined them with their required skills.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        salary_year_avg,
        name AS company_name
    FROM job_postings_fact
    LEFT JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
    ORDER BY salary_year_avg DESC
    LIMIT 100
)

SELECT
    top_paying_jobs.*,
    skills
FROM top_paying_jobs
INNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY salary_year_avg DESC;
```

![Skills for the top paying data analyst jobs](assets/2_top_paying_job_skills.png)
*Bar graph showing the 10 most frequent skills in the top 100 paying data analyst jobs; Claude generated this graph from my SQL query results*
**Findings:**
- 82 of the top 100 postings list their skills.
- **Python** (65%) and **SQL** (60%) are the most requested skills in high paying jobs.
- **Tableau** (44%) and **R** (33%) follow. **Excel** appears in only 21% of them.
- The list includes senior roles and some research and engineering titles, so it shows where to grow later rather than what a junior needs on day one.
 

### 5. Most Optimal Skills to Learn
I combined demand with average salary for postings that state a salary. The result is sorted by demand first, so rare niche skills do not dominate the list.

```sql
WITH skills_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(skills_job_dim.job_id) AS demand_count,
        ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
    GROUP BY skills_dim.skill_id
)

SELECT
    skills,
    demand_count,
    avg_salary
FROM skills_demand
WHERE demand_count > 10
ORDER BY
    demand_count DESC,
    avg_salary DESC
LIMIT 25;
```

| Skill | Demand count | Average salary ($) |
|-------|-------------:|-------------------:|
| SQL | 3,083 | 96,435 |
| Excel | 2,143 | 86,419 |
| Python | 1,840 | 101,512 |
| Tableau | 1,659 | 97,978 |
| R | 1,073 | 98,708 |
| Power BI | 1,044 | 92,324 |
| Word | 527 | 82,941 |
| PowerPoint | 524 | 88,316 |
| SAS | 500 | 93,707 |
| SQL Server | 336 | 96,191 |

*Top 10 by demand. SAS is stored under two skill IDs in the dataset and is shown once here.*

**Findings:**
- **SQL** combines the highest demand with a solid average salary.
- **Python** pays more on average than SQL or Excel and is still in high demand.
- Cloud and big data skills such as **Spark** ($113,002), **Snowflake** ($111,578), **AWS** ($106,440) and **Azure** ($105,400) pay more but appear much less often.

## What I Learned
- **Joining tables:** connecting job postings, companies and skills with `LEFT JOIN` and `INNER JOIN`.
- **CTEs:** splitting a question into readable steps with `WITH`.
- **Aggregation:** using `COUNT`, `AVG` and `GROUP BY` to summarise data.
- **Reading results critically:** checking outliers and sample size before drawing conclusions.

## Conclusions
1. **SQL and Excel** are the foundation for a data analyst.
2. **Python** and a **BI tool** are the logical next skills.
3. In the EU, the biggest markets by number of postings are France, Germany and Spain. Czechia is smaller but still offers opportunities.
4. The highest salaries belong mostly to senior roles, so as a junior I focus on the most requested skills first.

**My next step:** get more confident in SQL and build my Power BI skills.

### Limitations
- The data is historical and does not describe today's market.
- Salaries are in USD, only some postings state them, and they should not be read as European or junior salaries.