-- SQL Data Modeling
-- This query processes raw laboratory test data to calculate Turnaround Time (TAT),
-- SLA compliance status, and delay hours.

WITH CalculatedTAT AS (
    SELECT 
        Test_ID,
        Region,
        Test_Type,
        Received_Time,
        Completed_Time,
        SLA_Target_Hours,
        -- Calculate Turnaround Time (TAT) in hours
        DATEDIFF(hour, Received_Time, Completed_Time) AS Actual_TAT_Hours
    FROM LabData
)
SELECT 
    *,
    -- Flag whether the SLA was breached or met
    CASE 
        WHEN Actual_TAT_Hours > SLA_Target_Hours THEN 'Breached'
        ELSE 'Met'
    END AS SLA_Status,
    -- Calculate delay hours if the SLA was breached
    CASE 
        WHEN Actual_TAT_Hours > SLA_Target_Hours THEN (Actual_TAT_Hours - SLA_Target_Hours)
        ELSE 0 
    END AS Delay_Hours
FROM CalculatedTAT;
