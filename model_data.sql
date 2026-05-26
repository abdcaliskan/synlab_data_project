-- SQL ile Veri Modelleme
-- Bu sorgu, ham laboratuvar verilerini işleyerek SLA (Service Level Agreement) durumlarını 
-- ve gecikme sürelerini hesaplar.

WITH CalculatedTAT AS (
    SELECT 
        Test_ID,
        Region,
        Test_Type,
        Received_Time,
        Completed_Time,
        SLA_Target_Hours,
        -- Tamamlanma süresini saat cinsinden hesapla (Turnaround Time)
        DATEDIFF(hour, Received_Time, Completed_Time) AS Actual_TAT_Hours
    FROM LabData
)
SELECT 
    *,
    -- SLA ihlali var mı yok mu flag'le
    CASE 
        WHEN Actual_TAT_Hours > SLA_Target_Hours THEN 'Breached'
        ELSE 'Met'
    END AS SLA_Status,
    -- Kaç saat gecikildiğini hesapla
    CASE 
        WHEN Actual_TAT_Hours > SLA_Target_Hours THEN (Actual_TAT_Hours - SLA_Target_Hours)
        ELSE 0 
    END AS Delay_Hours
FROM CalculatedTAT;
