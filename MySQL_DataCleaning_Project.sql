-- Create a duplicate table 
SELECT * 
FROM layoffs;

CREATE TABLE layoffs_duplicate
LIKE layoffs;

SELECT * 
FROM layoffs_duplicate;

INSERT layoffs_duplicate
SELECT * 
FROM layoffs; 

-- Identify duplicate data 
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, `date`) AS num_rows
FROM layoffs_duplicate;

WITH double_CTE AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) AS num_rows
FROM layoffs_duplicate
)
SELECT *
FROM double_CTE
WHERE num_rows > 1;

-- Checking the duplicate to check if it is ACTUALLY a duplicate 
SELECT *
FROM layoffs_duplicate
WHERE company = 'Casper';

-- CREATE a NEW TABLE to delete the duplicates 
CREATE TABLE `layoffs_duplicate2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_duplicate2;

INSERT INTO layoffs_duplicate2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off
, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_duplicate;

-- Deletes the duplicate rows from the table (Task 1 complete)
DELETE 
FROM layoffs_duplicate2
WHERE row_num > 1;

SELECT * 
FROM layoffs_duplicate2;

-- Standardizing data (finding any small errors in format)
SELECT company, TRIM(company) 
FROM layoffs_duplicate2;
-- a. updates the company format to trim any whitespace 
UPDATE layoffs_duplicate2
SET company = TRIM(company);
-- b. review the industry names (crypto is repeated and there are NULL values)
SELECT DISTINCT industry
FROM layoffs_duplicate2
ORDER BY industry ASC;

SELECT * 
FROM layoffs_duplicate2
WHERE industry LIKE 'Crypto%';

UPDATE layoffs_duplicate2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT * 
FROM layoffs_duplicate2
WHERE industry = '' OR industry IS NULL;
-- c. review the country names to ensure format is good 
SELECT DISTINCT country
FROM layoffs_duplicate2;

UPDATE layoffs_duplicate2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';
-- d. change date from text to a date column 
SELECT `date`,
STR_TO_DATE(`date`,'%m/%d/%Y')
FROM layoffs_duplicate2;

UPDATE layoffs_duplicate2
SET `date` = STR_TO_DATE(`date`,'%m/%d/%Y');

SELECT `date`
FROM layoffs_duplicate2;

ALTER TABLE layoffs_duplicate2
MODIFY COLUMN `date` DATE; -- changing the data type for date in the table

-- 3. Working with NULL and Blank Values 
SELECT * 
FROM layoffs_duplicate2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;
-- check for population of these null values elsewhere 
SELECT *
FROM layoffs_duplicate2
WHERE company = 'Airbnb';

SELECT *
FROM layoffs_duplicate2 AS t1
JOIN layoffs_duplicate2 AS t2
	ON t1.company = t2.company
    AND t1.location = t2.location
WHERE t1.industry IS NULL OR t1.industry = '' 
AND t2.industry IS NOT NULL;

-- You have to assign the empty columns to NULL before upating 
UPDATE layoffs_duplicate2
SET industry = NULL
WHERE industry = '';


UPDATE layoffs_duplicate2 AS t1
JOIN layoffs_duplicate2 AS t2
	ON t1.company = t2.company
SET t1.industry = t2.industry 
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;


SELECT *
FROM layoffs_duplicate2
WHERE company like 'Bally%';

-- 4. Remove unnecessary rows (remove anything with NULL in total & percentage laid off)
SELECT *
FROM layoffs_duplicate2
WHERE total_laid_off IS NULL and percentage_laid_off IS NULL;

DELETE 
FROM layoffs_duplicate2
WHERE total_laid_off IS NULL and percentage_laid_off IS NULL;

SELECT *
FROM layoffs_duplicate2;

-- Finalized cleaned table 
ALTER TABLE layoffs_duplicate2
DROP COLUMN row_num;

