---Among 389 industries, to retrieve top 10 industries and their share of jobs:
WITH total_jobs AS (
    SELECT COUNT(job_id) AS total 
    FROM job_industries
)
SELECT
    i.industry_name,
    COUNT(ji.job_id) * 100.0 / tj.total AS market_share_percentage
FROM job_industries ji
JOIN industries i ON ji.industry_id = i.industry_id
CROSS JOIN total_jobs tj
GROUP BY 
    i.industry_name, 
    tj.total
ORDER BY market_share_percentage DESC
LIMIT 10;

---
---What about top skills? Among top 35 skills (each job can have several skills), retrieve top 10 skills
---and their distribution:
WITH skill_rows AS (
    SELECT COUNT(job_id) AS total 
    FROM job_skills
)
SELECT
    s.skill_name,
    COUNT(js.job_id) * 100.0 / sr.total AS skill_percentage
FROM job_skills js
JOIN skills s ON js.skill_abr = s.skill_abr
CROSS JOIN skill_rows sr
GROUP BY 
    s.skill_name, 
    sr.total
ORDER BY skill_percentage DESC
LIMIT 10;
