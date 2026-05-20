Instructions:
1. Job Market Insights Dashboard

    (Optional) Web Scraping: Scrape job listings (title, location, salary, requirements) from sites like LinkedIn or Indeed. You can find a tutorial to help you with the Linkedin API below:



If you decide to skip the webscrapping part, you can directly download this dataset here.

    Excel:
        Load CSV into Excel and create a Pivot Table to analyze job demand by industry, location, and experience level or any other feature you are interested in.
        Use COUNTIF to count occurrences of keywords in job descriptions (e.g., “Python”, “SQL”).
        Use AVERAGE and MEDIAN to compute salary distributions.

These are just examples, the goal is for you to use Excel to find interesting insights!

    Machine Learning :
        Use linear regression (via sklearn) to predict salary based on job title and location.
        Train the model using the scraped dataset and visualize salary trends.

You can also choose another model for another purpose, this is just an example.
~~~~~~~~~
Log of what I did:
    "Excel:
        Load CSV into Excel and create a Pivot Table to analyze job demand by industry, location, and experience level or any other feature you are interested in."
Loaded and looked at CSV files
Postings is the main file with all the info, and the rest have data organized as a database with linked tables.
So PivotTable and other Excel calculations can be done in Postings.
Saved a copy of Postings as an Excel file, postings.xlsx

Noticed datetime columns (listed_time, original_listed_time) are in the Unix format, so I created new columns with appropriate excel format using PowerQuery: Selected Load Data 
Selected Create Custom Column, created custom column by this formula:
#datetime(1970, 1, 1, 0, 0, 0) + #duration(0, 0, 0, [old_column]/1000)
New columns: listed_time_formatted, original_listed_columns_formatted
Scratch that, that was too slow. Creating these new columns directly in Excel home screen.
Formula: =([@[original_listed_time]]/86400000)+25569
Formula edited for column with many nulls: =IF([@[closed_time]]>0,([@[closed_time]]/86400000)+25569,"")
New columns:
original_listed_time_fixed	expiry_fixed	listed_time_fixed	closed_time_fixed
Then formatted:
Right-click the column $\rightarrow$ Format Cells.Select Date or Time from the category list, or choose Custom and type yyyy-mm-dd hh:mm:ss.

Created PivotTable
Suggested categories for PivotTable, and insights:
Location -- too many to handle
Skills description -- too many and messy to handle.
formatted_experience_level -- some blanks but a normal level of categories, keeping to show breakdown of job demand by experience level.
Showing a PivotTable of Job Demand (count of rows) and salaries by experience level: Avg Min Salary, Avg Max Salary, Avg Median Salary.
(Tried with Avg Normalized Salary but this showed illogical results, where entry level and internship earned more money than director and executive; internship earned $997,000!! So removing Avg Normalized Salary column.)
General Insights about data: Dataset is messy. Rows with pay_period blank have all salary columns blank as well; this indicates that many rows simply don't contain any salary data.
When payment_type is hourly, the salary numbers are in fact appropriate to an hourly wage. Same for monthly and other payment types. So the salary pivot table should be corrected.
Examining the data to understand the normalized salary column and why it is so high for entry-level and interns: The normalized salary column multiplies salaries that are not yearly by the appropriate amount to reach the calculated annual salary. However, some cells mistakenly show the salary as hourly but show what is clearly an annual salary. And thus the normalized salary becomes very high.
In terms of currency type: only 15 cells have non-USD currency, so they can simply be deleted or filtered out to handle this.
But are they converted to USD?
Figuring out two things about normalized salary:
Is the either median or min/max salary the same in the base table?
Is normalized salary the same as median salary when exists or avg(min/max salary) when it doesn't?
Is normalized salary currency converted?
Created med/avg_salary column that is either the med_salary or the avg of the max and min salaries. When salary is yearly and currency is USD, this appears to be the same as normalized salary (other than maybe some weird outliers).
For the cells with salary in currency other than USD, normalized salary is the same as med/avg salary, so normalized salary currency is not converted into USD. Another reason that calculations should filter currency to USD.

This means that at this point the data in this file seems to be of limited value as is and needs some cleaning. Certainly the PivotTable made with the salaries by experience level as they are can't be used with all salaries aggregated because they include salaries for different time periods (comparing apples and orangers). For precise salary examinations, it is probably best to use the normalized salary after cleanup of outliers. So I will do those types of calculations in Python along with the machine learning.
However, PivotTables with the full dataset as is can remain useful for parameters other than salary. And I can still do a tentative PivotTable on Salary, filtered for yearly pay periods (full time only)?



Industry
skills_desc column is a huge mess -- not great for analysis.
Lots of missing values in many categories, so PivotTable won't carry all info.

So the postings.xlsx file has the folllowing PivotTables:
Experience Level vs. Average Salary (Normalized, Median, Max, Min) for Yearly pay entries and USD.
Experience Level distribution
Pay Period distribution
Work Type distribtion
Remote Allowed distribution


        "Use COUNTIF to count occurrences of keywords in job descriptions (e.g., “Python”, “SQL”).
        Use AVERAGE and MEDIAN to compute salary distributions.
These are just examples, the goal is for you to use Excel to find interesting insights!"

Using COUNTIF:
Actually more relevant to the skills_desc column.

Using AVERAGE and MEDIAN to compute salary distributions: As mentioned above, this is complicated by outliers and errors with normalized salary and the different salary forms. I have calculated the most basic accurate average salary information, in general and by experience level, in the PivotTables already.

So now on to SQL calculations of the various database tables.

For now I am trying to look at tables within a Google Colab file using SQLite. If needed I can look at them all in a PGAdmin database.
What variables are interesting to look at?
Industry:
Job info by Industry (create by doing a JOIN with company_industry
OR by doing a JOIN with job_industry on job_industry.job_id, job_industry.industry_id, and industries.industry_id, industries.industry_name.)

skill:
job info by skill (by a JOIN with job_skills js on js.job_id, js.skill_abr and a JOIN with skills s ON s.skill_abr, s.skill_name)

Specialty:
Job info by Specialty (create by doing a JOIN with company_specialties)

Salary info: using salaries table (which has job_id, salary_id, max_salary, med_salary, min_salary, pay_period, currency, compensation_type); table is messy: no matter which pay period, each row contains a MAX and MIN but no MED salary, or a MED salary but no MAX or MIN salary. Each row has a job_id. So, again, salary calculations should really be performed on normalized salaries after handling outliers. Otherwise, basic queries can be performed on salaries as is, say looking only at yearly salaries in USD, using a syntax such as:
WHEN med_salary IS NULL THEN AVG(max_salary, min_salary)
ELSE med_salary
WHERE pay_period = yearly AND compensation_type = USD. But that is a mess so better to deal with salary outliers first, and then do other salary calculations.

(maybe, not so interesting:
employee_count (for company):
employee_count as a piece of info to calculate for company by category;
by doing a JOIN with employee_counts
benefits for each job:
by doing a JOIN with the benefits table on job_id
)


    "Machine Learning :
        Use linear regression (via sklearn) to predict salary based on job title and location.
        Train the model using the scraped dataset and visualize salary trends.

You can also choose another model for another purpose, this is just an example."

Location in this case would not be a useful parameter for predicting salary, because there are a huge amount of different locations and it is a categorical variable. We could instead use State or Zip Code but it would still be 50 different categorical variables that would be turned into dummy variables or the like.
What about job title?
There are way too many job titles for effective regression.
What variables are good:
Experience Level (only 6 variables)

Possibly:
Industry (among top ten industries)
Could be fine, though skill or title would really be a better predictor than industry. Industry is located in one of the CSV files.
Sorry we can't look at titles, or can we look at top ten titles? The title data is also messy as there are many similar titles worded slightly differently that would show up separately.

Skill? There are 35 skills, and each job can have multiple skills. Can limit to top ten skills possibly. Let's look at distribution of skills to decide.
Can be useful, as top ten skills go from 12 down to 3 percent. Skills are located in one of the CSV files. So this could be useful.

Salary CSV doesn't have all salary info (doesn't have normalized salary), but it is more usable in some ways than the big file bc already only shows jobs with salaries, can be filtered to only show jobs with yearly pay and pay in USD and then create column of med or avg salary. Or start with the bigger file and use normalized salary.

OK So what do I need??
Experience Level (only in big postings file)
Skill: (skills and job_skills tables)
Industry: (job_industries and industries tables)
Salary (in big postings file)
Do I need any of the edits I made in Excel --
Adjusting the time columns to be viewable? No bc won't be looking at time. All the data is from 2023-2024, just within two years, so I don't expect to see any interesting changes over time.
The med / avg column? It is identical to normalized salary for yearly paying jobs. So it's not necessary, fine to use normalized salary. But we can use normalized salary, filtered to only include jobs paying in USD and full time. Can filter to yearly pay? But pay period doesn't matter as long as salary is normalized.

So steps:
Import postings file (original .csv is fine). Keep only relevant columns: job_id, normalized_salary, formatted_work_type, formatted_experience_level, currency. Since this CSV is huge (500mg), can alternatively create a new .csv file with only those columns manually and then upload to python Colab.
-Done

Filter in only rows that have a normalized_salary, formatted_work_type, currency and formatted_experience_level. Keep only rows where currency is USD and where formatted_work_type is full-time.
That is easier to do in Python.
Remove outliers.
-Done

If using industry:
Import industry tables. First create the query that finds top ten industries. Turn top ten industries into a list.
Then join updated postings table with industry tables, and keep only jobs from top ten industries.

If using skills:
Import skills tables, create the query to find top ten skills. The eighth biggest skill is Other which is meaningless, so can use top seven skills. Turn top seven skills into a list.
Then join updated postings table with skills tables, using a CASE statement to denote the presence of each of the top seven skills. Then keep only jobs that have at least one of those top seven skills.
-Done. Chose to use skills, but still did the initial query to show top ten industries.
Then do ML pipeline: create dummy variables etc.

