-- Select the data that I want to use

Select Location, date, total_cases, new_cases, total_deaths, population From CovidDeaths
order by 1,2

-- Compare the total Cases and total Death in USA (Show chances of getting killed by Covid in USA)

Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS percentage_of_total_death
From CovidDeaths
Where location like '%states%'
order by 1,2

