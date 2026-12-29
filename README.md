# 📦 FreshWay: FMCG Demand Planning & Inventory Analysis

**SQL Server · Python · Power BI**

An end-to-end demand planning case study for a fictional FMCG manufacturer and distributor in Egypt:
from raw sales orders to a forecast, an inventory review and business recommendations.

> ⚠️ **All data is synthetic** and was generated with AI assistance. The company, products, customers
> and figures are not real and do not describe the Egyptian market.

## 🎯 Business questions

1. Can we trust the sales team's forecast?
2. Where do we fail to supply customers, and why?
3. Which products need action before being phased out?
4. Can a data-driven forecast do better?
5. Is inventory held where it is needed?

## 🗂️ Data

| Item | Scope |
|---|---|
| Period | 2024–2026, forecast for Jan–Jun 2027 |
| Products | 200 SKUs in 5 categories |
| Customers | 80 across Supermarkets, Retail Shops and Wholesalers |
| Warehouses | 3 |
| Transactions | 14,000 orders, 32,406 order lines |

## 🔄 Workflow

```mermaid
flowchart LR
    A[CSV files] --> B[SQL Server<br/>checks and analysis]
    B --> C[Python<br/>forecasting, ABC/XYZ, safety stock]
    C --> B
    B --> D[Power BI<br/>dashboard]
```

**Planning demand** = accepted quantity + quantity cancelled because of supply shortage.
Returns and other cancellations are kept separate.

## 🔍 Key findings

| # | Finding | Recommendation |
|---|---|---|
| 1 | **Phase-out risk:** Black Tea had 32 cases in stock against a sales forecast of 772 for Jan–Mar 2027 | Produce in two batches: about 500 cases, then up to 240 after a mid-February review |
| 2 | **Over-forecasting:** Household Cleaning was 23.8% above actual demand in 2026 | Review wholesale volumes with Sales and track bias monthly |
| 3 | **Shortage:** 87% of Drinking Yoghurt's 2026 shortage was in November, driven by large wholesale orders | Agree advance notice with key wholesalers |
| 4 | **Better forecast:** a blend reduced WMAPE from 78.5% to 71.3% and bias from +13.9% to -1.4% | Use the blend as the monthly baseline |
| 5 | **Simple beat complex:** machine learning did not outperform the blend | Keep the explainable method |
| 6 | **Inventory allocation:** shortage was 8.7% for C items and 6.0% for B, but 1.8% for A | Rebalance buffers instead of raising stock everywhere |

Details are in [findings.md](Findings.md).

## 📈 Forecasting results

Tested on 2026 at SKU × channel × month level, one month ahead.

| Method | WMAPE | Bias |
|---|---|---|
| **Blend** (12-month average + bias-corrected sales forecast) | **71.3%** | -1.4% |
| LightGBM (Tweedie) | 71.5% | -2.4% |
| Random Forest | 72.2% | +0.6% |
| 12-month moving average | 72.5% | -2.4% |
| Linear Regression | 73.4% | -0.8% |
| Sales forecast | 78.5% | +13.9% |

### Accuracy by aggregation level (2026, one month ahead)

| Level | Sales forecast WMAPE | Blend WMAPE |
|---|---|---|
| SKU × channel | 78.5% | 71.3% |
| SKU | 55.8% | 49.5% |
| Category | 17.4% | 11.6% |
| Total company | 13.9% | 7.0% |

Errors are high because demand at this level is intermittent. At total company level,
a 3-month moving average had a WMAPE of 10.3%.

## 📦 Inventory

- **ABC/XYZ** on 155 active SKUs launched before 2026: A items are mostly stable or medium
  variability (58 of 60); only 2 are AZ.
- **Safety stock scenario:** a formula-based plan would raise static targets from EGP 7.2M to 12.4M.
  It was **not** recommended across the board, because A items already show low shortage.

## 📊 Dashboard

### Executive Summary
![Executive Summary](Images/Executive_Summary.png)

### Forecast accuracy
![Forecast accuracy](Images/Forecast_Accuracy.png)

### Phase-out supply risk
![Inventory Analysis](Images/Inventory.png)

### Shortage analysis
![Shortage analysis](Images/Shortage_Analysis.png)

### 2027 plan
![2027 plan](Images/Plan_2027.png)

## 📁 Repository structure

```
├── data/        Zib file
├── sql/         analysis queries
├── python/      forecasting.ipynb
├── powerbi/     dashboard (.pbix)
├── Images      dashboard screenshots
└── Findings.md
```

## ▶️ How to run

1. Create a SQL Server database named `freshway` and import the CSV files into the `stg` schema.
2. Run the queries in `sql/`, including the view `stg.v_Forecast_Accuracy`.
3. Set your server name in the notebook and run all cells.
4. Open the Power BI file and point it to your server.

## ⚠️ Limitations

- Synthetic data; the sales forecast was generated artificially.
- The blend was chosen by comparing methods on the 2026 test year, so its score may be optimistic.
- Accuracy was tested one month ahead, not across the full six-month horizon.
- The Ramadan adjustment for February 2027 rests on three past seasons and was not back-tested.
- Lead times are assumptions; there are no purchase orders, expiry dates or production capacity data.
