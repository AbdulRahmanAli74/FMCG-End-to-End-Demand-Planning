## Finding 1: Black Tea supply risk before phase-out

Problem: Nile Harvest Black Tea 200g has only 32 cases in stock against a sales forecast of 772 cases for Jan–Mar 2027, a gap of 740.

Analysis: The forecast (257 per month) is 43% above the Jul–Dec 2026 average (179). Those months are not comparable, because tea demand is higher in winter and Ramadan starts in February. The same months in earlier years averaged 229 (2024), 296 (2025) and 329 (2026), so the forecast is reasonable.

Recommendation: Produce in two batches: about 500 cases in early January, then up to 240 more after a mid-February review. This protects Ramadan sales and limits leftover stock before the April phase-out.

## Finding 2: Systematic over-forecasting in Household Cleaning

Problem: In 2026, the sales forecast for Household Cleaning was 23.8% above actual demand.

Analysis: CleanNile Detergent Powder 2.5kg is a clear example. It was over-forecast in all three channels, mainly Wholesalers (2,434 forecast vs 978 actual), which caused about 91% of the extra cases. The wholesale forecast was too high in 9 of 12 months, and 4 months had no demand at all.

Impact: Stock did not build up in 2026 (about 1.4 months of cover). But planning production on this forecast would risk overstock and tie up cash.

Recommendation: Review the wholesale forecast with the sales manager, require a confirmed order or deal to support large volumes, and track forecast bias every month.

## Finding 3: Shortage driven by large wholesale orders

Problem: Baladi Farms Drinking Yoghurt 500g had the most shortage-cancelled demand in 2026: 366 cases (7.9% of orders, against about 3% company-wide over three years).

Analysis: 87% of the shortage (318 cases) was in November. No November promotion or price change was found, and it was outside Ramadan. Three wholesale orders made up 83% of November demand, and two of them account for all of its shortage. The largest (408 cases) was short by 271.

Impact: Unannounced large orders can leave customers unsupplied.

Recommendation: Sales should agree advance notice with key wholesalers for large orders, and Planning should flag unusually large orders. Holding much more stock all year is not advised for a perishable product.


## Finding 4: A blended forecast improves on the sales forecast

Problem: In 2026, the sales forecast over-forecasted by 14%, with a WMAPE of 78.5% at SKU × channel × month level.

Analysis: I compared simple methods on 2026. The best was a 50/50 blend of a 12-month moving average and the sales forecast corrected for its 2025 bias.

Impact: WMAPE improved to 71.3% and bias to -1.4%.

Recommendation: Use the blend as the monthly baseline, review it with Sales, and cover the remaining error with safety stock, starting with the highest-volume products.

## Finding 5: Machine learning did not beat the blend

(Linear Regression, Random Forest, LightGBM) did not beat the simple blend (71.5% at best vs 71.3%). Demand at SKU × channel × month level is highly intermittent, so the simpler and explainable method is preferred.

## Finding 6: Inventory is not allocated where shortages happen

Problem: In 2026, shortage was 8.7% for C items and 6.0% for B items, but only 1.8% for A items.

Analysis: A items hold about 75% of average stock value (EGP 15.0M of 20.0M). A formula-based safety stock plan would raise the static targets from EGP 7.2M to 12.4M, mostly without evidence that A items need it.

Recommendation: Don't apply the plan across the board. Raise buffers for selected B and C items with repeated shortages, review A items for possible reduction, and drop or make-to-order weak CZ items.

## Planning scenario: Ramadan 2027 (Food & Beverages)

Base forecast for February is about 5,600 cases. If Ramadan demand repeats 2026, it could reach about 7,400. Hold extra safety stock and review weekly from mid-January.
