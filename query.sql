DECLARE @PeopleID int, @CompaniesID int, @EstCreatedDateBetween date, @And date;
 
 
SET @PeopleID =28511; 

SET @CompaniesID =1393;

SET @EstCreatedDateBetween ='2024-01-01';

SET @And = '2025-12-31';

-- Drop temp tables if they exist

IF OBJECT_ID('tempdb..#Temp_UsersBrokers') IS NOT NULL DROP TABLE #Temp_UsersBrokers;
 
 
-- Identify brokers the user has access to

SELECT c2.CompaniesID 

INTO #Temp_UsersBrokers

FROM Rpt_CompaniesPeople cp1

INNER JOIN Rpt_Companies c1 ON c1.CompaniesID = cp1.CompaniesID 

INNER JOIN Rpt_CompaniesHierarchy ch ON ch.ParentCompaniesID = c1.CompaniesID

INNER JOIN Rpt_Companies c2 ON ch.ChildCompaniesID = c2.CompaniesID

WHERE cp1.PeopleID = @PeopleID 

  AND c1.IsBroker = 1 

  AND c2.IsBroker = 1;
 
 
 
SELECT * FROM

(

SELECT DISTINCT

c.ParentCompaniesID,

ParentCompany,

TopLevelCompaniesID,

TopLevelCompany,

InvoiceDate,

ec.EstimatesID,

etc.Quantity,

ec.CostDescription,

ec.Cost
 
FROM Rpt_EstimatesCosts ec

INNER JOIN Rpt_Estimates est ON est.EstimatesID = ec.EstimatesID

LEFT JOIN Rpt_EstimateTotalCosts etc ON etc.EstimatesID = ec.EstimatesID AND etc.Quantity = ec.EstimateQuantity

LEFT JOIN Rpt_SalesWithAssociatedPurchasesAndEstimateCostsWithBenchMark swap ON swap.EstimatesID = ec.EstimatesID

LEFT JOIN Rpt_Companies c ON c.CompaniesID = swap.CustomersCompaniesID

INNER JOIN Rpt_CompaniesHierarchy ch WITH(NOLOCK) ON ch.ChildCompaniesID = est.CompaniesID

INNER JOIN Rpt_CompaniesHierarchy chb WITH(NOLOCK) ON chb.ChildCompaniesID = est.BrokersCompaniesID

INNER JOIN #Temp_UsersBrokers UsersBrokers WITH(NOLOCK) ON UsersBrokers.CompaniesID = est.BrokersCompaniesID

WHERE (ch.ParentCompaniesID = CASE WHEN @CompaniesID = 2 THEN ch.ParentCompaniesID ELSE @CompaniesID END

   OR chb.ParentCompaniesID = CASE WHEN @CompaniesID = 2 THEN chb.ParentCompaniesID ELSE @CompaniesID END)

AND est.CreatedOn BETWEEN @EstCreatedDateBetween AND @AND 

--AND SalesInvoiceReference != ' ' 
AND etc.Quantity IS NOT NULL 

) a

PIVOT(

MIN(Cost)

FOR CostDescription IN (

"Product",

"Broker Fee",
"Withholding tax",

"Customer Share of Savings Tier 1",

"Customer Share of Savings Tier 2",

"Customer Share of Savings Tier 3",

"Customer Share of Savings Tier 4",

"Customer Guaranteed Savings From Benchmark",

"Unit Price Rounding",

"Broker Share of Savings Tier 1",

"Broker Share of Savings Tier 2",

"Broker Share of Savings Tier 3",

"Broker Share of Savings Tier 4")
 
) AS pivot_table
