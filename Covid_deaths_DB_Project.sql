Use [Portfolio Project 1];
select location, [Date ], population, New_cases, total_deaths, total_cases
From CovidDeaths;

-- Getting Total Cases Vs total Deaths 
-- shows the likelihood of dying in different countries 

select location, [Date ], total_cases, total_deaths, (total_deaths/total_cases)*100 as Deathpercentage
From CovidDeaths
where location like '%state%' 
order by 1,2

-- Total cases vs population
-- shows what percentage of population got covid in Africa

Select location,[Date ],total_cases, population, (total_cases/population)*100 as PopulationPercentage
from CovidDeaths
where location like '%Africa%'
order by 1, 2;


-- Countries With highest infection rate compared to population

Select location, population, Max(total_cases) as Highestinfectioncoun, Max(total_cases/population)*100 as PercentPopulationinfected
from CovidDeaths
where location like '%Africa%'
Group By location, population
order by 1, 2;

-- Countries with Highest reported death rate

Select location, population, Max(CAST(total_deaths  as int)) as TotalDeathCount
from CovidDeaths
where continent is not null
group by population,location 
order by TotalDeathCount Desc;

--  Continent with the highest reported death rate


Select continent, Max(CAST(total_deaths as int)) as TotalDeathcount
from CovidDeaths
where location is not null
group by continent
order by TotalDeathcount Desc;

-- Continent with the highest death count

select continent, Max(total_cases) as highestinfectioncount, Max(total_cases/population)*100 as PopulationPercenatge
from CovidDeaths
where continent IS NOT NULL
group by continent
order by PopulationPercenatge desc;

SELECT 
    continent,
    MAX(total_cases) AS TotalCases,
    MAX(total_deaths) AS TotalDeaths,
    (MAX(total_deaths) / MAX(total_cases)) * 100 AS DeathRatePercentage
FROM CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY DeathRatePercentage DESC;


-- Global numbers

Select 
[Date ],
Sum(new_cases) as TotalNewCases,
Sum(Cast(New_deaths as int)) as TotalNewDeath,
sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
From CovidDeaths
where continent is not null
group by [Date ]
order by 1, 2;

Select 
Sum(new_cases) as TotalNewCases,
Sum(Cast(New_deaths as int)) as TotalNewDeath,
sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
From CovidDeaths
where continent is not null
order by 1, 2;


--Toatal populations vs vaccination 
insert into percentpopulationvacinated
Select 
dea.continent,
dea.location, 
dea.[Date ], 
dea.population, 
vac.new_vaccinations,
Sum(convert(int,vac.new_vaccinations))
Over (partition by dea.location order by dea.location, dea.[Date ]) as RollingPeopleVaccinated
From CovidDeaths dea
join CovidVaccinations Vac
    on dea.location = vac.location
    and dea.[Date ] = vac.date 
where dea.continent is not null
select *, (RollingPeopleVaccinated/population)*100
from percentpopulationvacinated;

---Creating View to store data for later visualisation

Create view DeathPercentage AS
SELECT 
    SUM(new_cases) AS TotalNewCases,
    SUM(CAST(new_deaths AS int)) AS TotalNewDeaths,
    (SUM(CAST(new_deaths AS int)) * 100.0 / SUM(new_cases)) AS DeathPercentage
FROM CovidDeaths
WHERE continent IS NOT NULL;

