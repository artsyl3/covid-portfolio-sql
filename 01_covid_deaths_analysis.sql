
-- Select the data that I want to use

Select Location, date, total_cases, new_cases, total_deaths, population From CovidDeaths
order by 1,2

-- Compare the total Cases and total Death in USA (Show chances of getting killed by Covid in USA)

Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS percentage_of_total_death
From CovidDeaths
Where location like '%states%'
order by 1,2

-- Compare total cases vs population
-- Shows what percentage of population got covid in Germany

Select date, total_cases, population, (total_cases/population)*100 as Percentage_of_death
From CovidDeaths
Where location = 'germany'
order by 1,2

-- Looking at countries with highest infection rate compare to population

Select location, Max(total_cases) as InfectionCount, population, Max((total_cases/population))*100 as PercentageOfPopulationInfected
From CovidDeaths
Group by Location, population
order by 4 Desc

-- Searching for countries with highest Death count per population

Select location, Max(cast(total_deaths as int)) as DeathCount, Max((total_deaths/population))*100 as PercentageOfPopulationDeaths
From CovidDeaths
Where continent is not null
Group by Location
order by 2 Desc

-- Searching for continent with highest death count per population

Select continent, Max(cast(total_deaths as int)) as DeathCount, Max((total_deaths/population))*100 as PercentageOfPopulationDeaths
From CovidDeaths
Where continent is not null
Group by continent
order by 2 Desc

-- Global Numbers

Select date, Sum(new_cases) as Total_new_cases, Sum(cast(new_deaths as int)) as Total_new_deaths,
Sum(cast(new_deaths as int))/Sum(new_cases)*100 as DeathPercentage
From CovidDeaths
Where continent is not null
group by date
order by 1,2

-- Join to tables (deaths and vacination)

-- Searching for total populations vs vacinations
Select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
Sum(cast(vac.new_vaccinations as int)) OVER (partition by dea.location order by dea.date) as rolling_people_vaccinated  From CovidDeaths dea
join CovidVacination vac 
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null
order by 2,3



-- use CTE

With PopvsVac (continent, location, date, population, new_vaccinations, rolling_people_vaccinated)
as 
(Select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
Sum(cast(vac.new_vaccinations as int)) OVER (partition by dea.location order by dea.date) as rolling_people_vaccinated  From CovidDeaths dea
join CovidVacination vac 
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null
)

Select *,(rolling_people_vaccinated/population)*100
from PopvsVac

-- Temp Table

Drop  table if exists #PercentPopulationVaccinated
create Table #PercentPopulationVaccinated(
continent nvarchar(250), location nvarchar(250), date datetime, population numeric, 
new_vaccinations numeric, rolling_people_vaccinated numeric)

insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
Sum(cast(vac.new_vaccinations as int)) OVER (partition by dea.location order by dea.date) as rolling_people_vaccinated  From CovidDeaths dea
join CovidVacination vac 
on dea.location = vac.location and dea.date = vac.date
--where dea.continent is not null


Select *,(rolling_people_vaccinated/population)*100
from #PercentPopulationVaccinated
order by 1,2


-- creating view to store for later visualizations

Create view PercentPopulationVaccinated as 
Select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
Sum(cast(vac.new_vaccinations as int)) OVER (partition by dea.location order by dea.date) as rolling_people_vaccinated  From CovidDeaths dea
join CovidVacination vac 
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null
--order by 2,3

Select * From PercentPopulationVaccinated
