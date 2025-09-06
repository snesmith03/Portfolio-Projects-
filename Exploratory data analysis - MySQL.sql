-- Exploratory Data Analysis (Guided Project)
SELECT * 
FROM layoffs_duplicate2;

-- Analyzes the companies from top to bottom based on maximum layoff
SELECT MAX(total_laid_off), company
FROM layoffs_duplicate2
GROUP BY company
ORDER BY MAX(total_laid_off) DESC;

-- For this any company that didn't layoff anyone returns null
SELECT company, SUM(total_laid_off)
FROM layoffs_duplicate2
GROUP BY company
ORDER BY SUM(total_laid_off) DESC;
-- ORDER BY 2 DESC; -- 2 refers to the SUM(total_laid_off) & 1 refers to the company (another way to do it)

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_duplicate2;

SELECT industry, MAX(total_laid_off)
FROM layoffs_duplicate2
group by industry
order by 2 desc;
-- Looks at which year has the most people laid off (high but covid years)
SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_duplicate2
GROUP BY YEAR(`date`)
ORDER BY 2 desc;

SELECT DISTINCT industry, percentage_laid_off
FROM layoffs_duplicate2
ORDER BY percentage_laid_off DESC;


-- Creates a substring for the month and finds the sum of the total laid off individuals for the month for all years
SELECT SUBSTRING(`date`, 6, 2) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_duplicate2
WHERE SUBSTRING(`date`, 6, 2) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 2 DESC;

-- Rolling total of layoffs 
WITH Rolling_Total AS
(
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_duplicate2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 2 DESC
)
SELECT `MONTH`, total_off, SUM(total_off) OVER(ORDER BY `MONTH`) AS rolling_total 
FROM Rolling_Total; -- when you make a cte make sure to reference the CTE name at the end 
