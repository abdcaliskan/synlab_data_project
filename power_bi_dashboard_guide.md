# Synlab SLA Dashboard: Power BI Design Guide

This guide provides a step-by-step visualization plan and DAX formulas for creating a professional **SLA & Turnaround Time (TAT) Analytics Dashboard** in Power BI using the `synlab_mock_data.csv` dataset.

---

## 1. Data Connection Options & Missing Columns Definition

In our raw dataset (`synlab_mock_data.csv`), the columns `Actual_TAT_Hours`, `Delay_Hours`, and `SLA_Status` are not pre-calculated. You have **two options** to add these columns to Power BI:

### Option A: Loading Data via SQL (Recommended - Showcases SQL Skills)
This is the ideal scenario to demonstrate SQL and Data Warehousing concepts:
1. Load `synlab_mock_data.csv` into your SQL database (e.g., PostgreSQL, SQL Server, SQLite).
2. Save our `model_data.sql` query as a **View** in your database.
3. In Power BI, connect via "Get Data -> SQL Server" to this View. All calculated columns will load automatically.

### Option B: Connecting the CSV Directly to Power BI (DAX Modeling)
If you prefer to load the CSV directly into Power BI without a database, you can create the missing columns as **DAX Calculated Columns**:

1.  **Actual_TAT_Hours:**
    Right-click the table, select *New Column*, and use the following formula:
    ```dax
    Actual_TAT_Hours = DATEDIFF(LabData[Received_Time], LabData[Completed_Time], HOUR)
    ```

2.  **SLA_Status:**
    Select *New Column* again:
    ```dax
    SLA_Status = IF(LabData[Actual_TAT_Hours] > LabData[SLA_Target_Hours], "Breached", "Met")
    ```

3.  **Delay_Hours:**
    Select *New Column* again:
    ```dax
    Delay_Hours = IF(LabData[Actual_TAT_Hours] > LabData[SLA_Target_Hours], LabData[Actual_TAT_Hours] - LabData[SLA_Target_Hours], 0)
    ```

Once these columns are defined, proceed to create the DAX measures and design the visuals below.

---

## 2. DAX Measures (Data Modeling)

Create the following measures to summarize the overall operational metrics:

*   **Total Tests:**
    ```dax
    Total_Tests = COUNT(LabData[Test_ID])
    ```

*   **SLA Compliance Rate (%):**
    ```dax
    SLA_Compliance_Rate = 
    DIVIDE(
        CALCULATE([Total_Tests], LabData[SLA_Status] = "Met"),
        [Total_Tests],
        0
    )
    ```

*   **Average Turnaround Time (TAT) in Hours:**
    ```dax
    Average_Actual_TAT = AVERAGE(LabData[Actual_TAT_Hours])
    ```

*   **Total Delay Hours:**
    ```dax
    Total_Delay_Hours = SUM(LabData[Delay_Hours])
    ```

---

## 3. Step-by-Step Dashboard Layout

We will structure the dashboard into three main sections:
1. **Top Section (KPI Cards):** Executive summary of operations.
2. **Middle Section (Analytical Charts):** Main drivers affecting SLA (Time, Region, Test Type).
3. **Bottom Section (Operations Table):** Detailed test logs for actionable follow-up.

```mermaid
graph TD
    A[SLA & TAT Dashboard] --> B(Top: KPI Cards)
    A --> C(Middle: Analytics Charts)
    A --> D(Bottom: Operations Table)

    B --> B1[Total Tests]
    B --> B2[SLA Compliance %]
    B --> B3[Avg TAT Hours]
    B --> B4[Total Delay Hours]

    C --> C1[Donut: Met vs Breached]
    C --> C2[Bar Chart: TAT vs SLA Target by Test Type]
    C --> C3[Line Chart: SLA Compliance Trend]
    C --> C4[Bar Chart: SLA Compliance by Region]

    D --> D1[Operational Detail Table with Conditional Formatting]
```

---

### Step 1: KPI Cards (Top Panel)
Add 4 card visuals side-by-side at the top.

1.  **Total Tests Processed:**
    *   **Visual:** `Card` or `New Card`
    *   **Field:** `[Total_Tests]`

2.  **SLA Compliance % (Critical KPI):**
    *   **Visual:** `Card` or `New Card`
    *   **Field:** `[SLA_Compliance_Rate]` (Format as `%`)
    *   **Design:** Apply **Conditional Formatting** to change color to Red if < 85%, and Green if >= 85%.

3.  **Average TAT:**
    *   **Visual:** `Card`
    *   **Field:** `[Average_Actual_TAT]` (e.g., `31.98 Hours`)

4.  **Total Delay:**
    *   **Visual:** `Card`
    *   **Field:** `[Total_Delay_Hours]` (e.g., `9,299 Hours`)

---

### Step 2: SLA Status Breakdown (Donut Chart - Middle Left)
To show the overall ratio of met vs breached SLAs.

*   **Visual:** `Donut Chart`
*   **Legend:** `SLA_Status` (`Met` and `Breached`)
*   **Values:** `[Total_Tests]`
*   **Color Palette:**
    *   `Met`: **Emerald Green** (`#10B981`)
    *   `Breached`: **Bright Red** (`#EF4444`)

---

### Step 3: TAT vs SLA Target by Test Type (Clustered Bar Chart - Middle Center)
To identify which test types are closest to breaching or have breached targets.

*   **Visual:** `Clustered Bar Chart`
*   **Y-Axis:** `Test_Type` (`Blood_Count`, `PCR_COVID`, `Toxicology`, `Biopsy`)
*   **X-Axis:** `[Average_Actual_TAT]` and `Average of SLA_Target_Hours`
*   **Design:** Set one bar to Dark Blue (Actual TAT) and the other to Light Blue/Grey (SLA Target).

---

### Step 4: SLA Compliance Trend Over Time (Line Chart - Middle Right)
To track performance improvement or degradation over months.

*   **Visual:** `Line Chart`
*   **X-Axis:** `Received_Time` (Drill down to Month level)
*   **Y-Axis:** `[SLA_Compliance_Rate]`
*   **Design:** Enable data markers and set the line color to Blue (`#3B82F6`).

---

### Step 5: SLA Compliance by Region (Clustered Column Chart)
To compare regional lab performance.

*   **Visual:** `Clustered Column Chart`
*   **X-Axis:** `Region` (`Munich`, `Berlin`, `Stuttgart`, etc.)
*   **Y-Axis:** `[SLA_Compliance_Rate]`

---

### Step 6: Operational Detail Table (Table - Bottom)
Allows operations teams to drill down and inspect individual breached tests.

*   **Visual:** `Table`
*   **Columns:** `Test_ID`, `Region`, `Test_Type`, `Received_Time` (raw date format), `Completed_Time` (raw date format), `Actual_TAT_Hours`, `SLA_Status`, `Delay_Hours`
*   **Conditional Formatting:**
    *   Apply a rules-based background color to `SLA_Status`.
    *   If value is `Breached`, set background to Light Red (`#FEE2E2`) and text to Dark Red (`#991B1B`).
    *   If value is `Met`, set background to Light Green (`#D1FAE5`).

---

## 4. UX/UI Best Practices

To make the dashboard look premium and polished:

1.  **Typography:** Replace default fonts with **Segoe UI Bold** for headers and **Segoe UI Semibold** for metrics and values.
2.  **Borders & Shadows:** Apply a border radius (`8-10px`) and a very light grey drop shadow to all visualization cards.
3.  **Slicers (Filters):** Add two dropdown slicers at the top right:
    *   `Region` (Dropdown format)
    *   `Test_Type` (Tile/Button format)
