
select * from [covid_db]..CovidDeaths$ 



Select location, date, total_cases,new_cases,total_deaths,population from covid_db..CovidDeaths$
order by 1,2

--Total cases vs Total Deaths
Select location, date, total_cases,total_deaths, cast((total_deaths/total_cases)*100 as decimal(10,2)) as death_percentage from covid_db..CovidDeaths$
where location like 'india'
order by 1,2

--Total cases vs Population
--Shows what percentage of population got covid

Select location, date, total_cases,population, (total_cases/population)*100 as total_case_percentage from covid_db..CovidDeaths$
where location like 'india'
order by 3

--Countries with highest infection rate compared to population

select location,population,max(total_cases) as Highest_infectioncount, max((total_cases/Nullif(population,0))*100) as PercentPopulationInfected from covid_db..CovidDeaths$
group by location,population
order by PercentPopulationInfected desc

select location,population,date,max(total_cases) as Highest_infectioncount, max((total_cases/Nullif(population,0))*100) as PercentPopulationInfected from covid_db..CovidDeaths$
group by location,population,date
order by PercentPopulationInfected desc

--Countries with highest death rate compared to population

select location,population,max(total_deaths) as Highest_deathcount from covid_db..CovidDeaths$
where continent != ''
group by location,population
order by Highest_deathcount desc

--Let's Break things by continent

select location,max(total_deaths) as total_deathcount from covid_db..CovidDeaths$
where continent is null and location not in ('World','International','European Union')
group by location
order by total_deathcount desc

--Global Numbers

Select sum(new_cases) as total_cases,sum(cast(new_deaths as int)) as total_deaths, (sum(cast(new_deaths as int))/Nullif(sum(new_cases),0))*100 as death_percentage from covid_db..CovidDeaths$
where continent is not null
order by death_percentage desc

--Joining two tables

select * from CovidDeaths dea
JOIN CovidVaccinations vac
on dea.location = vac.location
and dea.date = vac.date

--Total population vs Vaccinations using CTE

with popvsdea(continent,location,date,population,new_vaccinations,RollingPeopleVaccinated) as (
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from covid_db..CovidDeaths$ dea
Join covid_db..CovidVaccinations$ vac
    On dea.location=vac.location and
    dea.date=vac.date
where dea.continent is not null
--order by 2,3
)
select *,(RollingPeopleVaccinated/population) * 100 as percent_vaccinated from popvsdea
order by 2,3

--Total percentage vaccinated in countries

with popvsdea(continent,location,date,population,new_vaccinations,RollingPeopleVaccinated) as (
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from covid_db..CovidDeaths$ dea
Join covid_db..CovidVaccinations$ vac
    On dea.location=vac.location and
    dea.date=vac.date
where dea.continent is not null
--order by 2,3
)
select location,population,max((RollingPeopleVaccinated/population) * 100) as maxpercent_vaccinated from popvsdea
group by location,population 
order by 1

--Total population vs Vaccinations using TEMP table

Drop table if exists #temptable;
create table #temptable 
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)

insert into #temptable 
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from covid_db..CovidDeaths$ dea
Join covid_db..CovidVaccinations$ vac
    On dea.location=vac.location and
    dea.date=vac.date
where dea.continent is not null

select * from #temptable 
order by 2,3

--Create view to store data for future visualizations

Create view percentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from covid_db..CovidDeaths$ dea
Join covid_db..CovidVaccinations$ vac
    On dea.location=vac.location and
    dea.date=vac.date
where dea.continent is not null

--Display the column name and its datatype

SELECT 
    COLUMN_NAME, 
    DATA_TYPE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'CovidDeaths$';

    Alter table covid_db..CovidDeaths$
    Alter column total_deaths bigint;