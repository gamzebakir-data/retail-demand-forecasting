# retail-demand-forecasting
End-to-end retail demand forecasting project with SQL, Python and Power BI
# Retail Demand Forecasting: From Stock Risk to Forecast Model

> An end-to-end data analytics project with **SQL, Python and Power BI**. I checked the data quality, found when stockouts happen, and built a model that forecasts daily demand with **65% lower error** than a simple baseline.

![Power BI dashboard overview](dashboard/screenshots/01_overview.png)

## Key Results

| Question | Answer |
|---|---|
| Is the data reliable? | Technically clean (0 missing values, 0 duplicates), but in **27.6%** of the rows demand is lower than sales, which is logically inconsistent. |
| When does stock run short? | On promotion days the stockout rate almost doubles: **8.6% → 15.5%**. Demand rises by about 30% and orders more than double, but the stock level stays flat (302 → 299 units). |
| Can we forecast demand in advance? | Yes. A Random Forest model reached a **test MAE of 11.7**, compared with **33.0** for the best baseline (**65% lower error**). This is about 11% of the average daily demand. |
| Where is the model weakest? | On promotion days, where the stockout risk is highest: MAE **17.2** vs **9.0** on normal days. |

## Business Problem

In retail, too much stock creates cost and too little stock means lost sales. A good demand forecast balances both. This project answers three questions:

1. Can we trust the data?
2. Under which conditions does stock run short?
3. Can we forecast demand in advance, using only information known at forecast time?

## Dataset

- **Source:** [Kaggle: Retail Store Inventory and Demand Forecasting](https://www.kaggle.com/datasets/atomicd/retail-store-inventory-and-demand-forecasting)
- **Type:** synthetic data (not from a real retailer)
- **Size:** 76,000 rows × 16 columns
- **Period:** 760 days (2022-01-01 to 2024-01-30)
- **Scope:** 5 stores × 20 products = 100 store-product pairs, 5 categories, 4 regions
- **Main fields:** date, store, product, category, region, inventory level, units sold, units ordered, demand, price, discount, promotion, season, weather, epidemic indicator
- **Stockout rate:** share of days when sales reached the stock level (definition used in this project)
- Please check the license on the Kaggle dataset page before reusing the data.

## Tools

- **SQL:** relational schema design and business analysis
- **Python:** pandas, scikit-learn (data checks, outlier analysis, forecasting model)
- **Power BI:** 3-page dashboard
- **Git & GitHub:** version control and documentation

## Methodology and Findings

### 1. Data quality check (Python)

- Shape: (76,000, 16), 0 missing values, 0 duplicate rows.
- **Logic problem:** in 27.6% of the rows, demand is lower than sales. Sales cannot be higher than demand, so this needs care when using the data.

### 2. Outliers and product identity

I did not delete outliers blindly. They are not random errors: they are concentrated in specific conditions, so they are real effects that the model should learn.

| Group | Outlier rate |
|---|---|
| Without promotion / with promotion | 0.2% / 3.5% |
| Summer | 2.8% (other seasons about 0.7-0.9%) |
| Groceries | 2.6% (Furniture 0%) |

The same product code appears in different categories in different stores. Each store-product pair has exactly one category, so **the product identity is store + product code** (100 pairs).

### 3. Relational structure (SQL)

I split one wide table into a relational structure to avoid repeating region and category data and to analyze it with JOINs.

| Table | Rows | Note |
|---|---|---|
| `sales_raw` | 76,000 | daily records |
| `stores` | 5 | region belongs to the store |
| `store_products` | 100 | category belongs to the store-product pair |

### 4. Business case 1: Where do stockouts happen?

| Category | Stockout % | Avg. stock | Avg. sales | Avg. orders |
|---|---|---|---|---|
| Clothing | 15.3 | 282 | 95 | 95 |
| Toys | 11.9 | 229 | 78 | 79 |
| Electronics | 11.2 | 289 | 83 | 83 |
| Groceries | 10.7 | 360 | 103 | 103 |
| Furniture | 6.2 | 250 | 64 | 65 |

**Insight:** In every category, average orders are almost equal to average sales. The problem does not look like a simple order-quantity issue, so I looked for a factor that makes demand fluctuate.

### 5. Business case 2: What changes on promotion days?

| Category | Stockout % without promotion | Stockout % with promotion |
|---|---|---|
| Clothing | 12.2 | 21.7 |
| Toys | 9.4 | 17.0 |
| Electronics | 8.7 | 16.2 |
| Groceries | 8.6 | 14.9 |
| Furniture | 4.5 | 9.6 |

| Promotion | Days | Demand | Sales | Stock | Orders |
|---|---|---|---|---|---|
| No | 51,000 | 95 | 82 | 302 | 65 |
| Yes | 25,000 | 123 | 103 | 299 | 139 |

**Insights:**
- Stockouts roughly **double** in every category on promotion days (overall 8.6% → 15.5%).
- Demand rises by about 30% and orders by more than 2x, but **stock stays the same** (302 → 299).
- The season effect is small (at most 1-3 percentage points). The promotion effect is large (5-9 percentage points).
- **Hypothesis (not verified):** orders are placed together with the promotion and reach the stock too late. Promotion days may not be assigned randomly, so **I do not claim causality**.

### 6. Business case 3: Can we forecast demand in advance?

**Setup**
- **Time-based split:** training data before 2023-09-01 (60,800 rows), test data after (15,200 rows). In real life we forecast the future, so the split follows time.
- **Data leakage prevention:** sales, orders and stock were **not** used as model inputs, because they appear after demand or as a reaction to it.
- **Metrics:** MAE (average error in units) and RMSE.

**Results**

| Method | Test MAE |
|---|---|
| Overall average (baseline 1) | 35.4 |
| Store-product average (baseline 2) | 33.0 |
| Linear regression | 25.7 |
| **Random Forest** | **11.7** (RMSE 17.6) |

**Insights:**
- The model reduces the error by about **65%** compared with the best baseline (33.0 → 11.7). The error is about 11% of the average demand (104.3).
- The linear model was not enough, so the relationships are not linear.
- The model does not overfit: training MAE is 9.1 and test MAE is 11.7.
- Error is **9.0 on days without promotion** and **17.2 on promotion days**. The model is least reliable when the stockout risk is highest.
- Most important features: Price (0.21), Epidemic (0.15), Category Groceries (0.125), Promotion (0.095).

## Power BI Dashboard

The dashboard tells the findings to a manager at a glance.

**Page 1: Overview** | 6.75 M units sold, 104.3 average demand, 10.85% stockout rate, monthly demand trend, sales by category (Groceries 3.13 M, Clothing 1.15 M, Furniture 0.88 M, Toys 0.83 M, Electronics 0.76 M), region filter. *Main message: demand drops match the epidemic months.*

![Overview](dashboard/screenshots/01_overview.png)

**Page 2: Promotion and Stock Risk** | Stockout rate 8.58% → 15.50%, stockout by category, demand-stock-orders comparison. *Main message: risk doubles on promotion days while stock stays flat.*

![Promotion and stock risk](dashboard/screenshots/02_promotion_stock_risk.png)

**Page 3: Forecast Model** | Test MAE 11.70 vs reference 33, 64.53% error reduction, weekly actual vs predicted demand, error by category (Groceries 14.7, Clothing 13.6, Toys 10.4, Electronics 9.9, Furniture 5.7) and by promotion status. *Main message: the model reduces the error by about 65%.*

![Forecast model](dashboard/screenshots/03_forecast_model.png)

## Recommendations

These suggestions come from the findings above (they show relationships in the data, not proven causes).

1. **Use the forecast to place orders before promotions start.** In the data, orders rise with promotions but stock does not.
2. **Check order lead time and delivery on promotion days** to test the "late delivery" hypothesis.
3. **Give extra attention to Clothing and Toys**, which have the highest stockout rates on promotion days (21.7% and 17.0%).
4. **Do not rely on the model alone on promotion days.** Add a safety margin, because the error is about 2x higher there.

## Limitations

- The data is **synthetic**. Results may not be this good on real retail data.
- Promotion days may not be randomly assigned, so the promotion findings do not prove causality.
- The "late orders" explanation is a hypothesis and was not verified.
- The model is less accurate on promotion days.
- In 27.6% of the rows demand is lower than sales (a logical inconsistency in the source data).

## Possible Next Steps

- Try other models (for example gradient boosting) and add time-based features such as past demand.
- Build a separate or improved model for promotion days.
- Test the findings on real retail data.
- Add delivery lead-time data to test the late-order hypothesis.

## Repository Structure

```
retail-demand-forecasting/
├── README.md
├── requirements.txt
├── notebooks/        Python notebooks (data quality, outliers, forecasting model)
├── sql/              SQL scripts (schema and analysis queries)
├── dashboard/
│   └── screenshots/  Power BI report pages (PNG)
├── presentation/     Final presentation (PDF, in Turkish)
└── data/             Dataset instructions (the full dataset is on Kaggle)
```

The final presentation is available here: 
[Presentation (PDF, Turkish)][Presentation (PDF, Turkish)](presentation/capstone_presentation_tr.pdf)

## How to Run

```
git clone https://github.com/gamzebakir-data/retail-demand-forecasting.git
cd retail-demand-forecasting
pip install -r requirements.txt
```

1. Download the dataset from the Kaggle link above and place the CSV file in the `data/` folder.
2. Run the notebooks in the `notebooks/` folder in order.
3. Open the SQL scripts in the `sql/` folder to see the schema and the queries.
4. See the dashboard screenshots in `dashboard/screenshots/`.

## Contact

**Gamze Bakır** | Junior Data Analyst | Istanbul
LinkedIn: [https://www.linkedin.com/in/gamze-bakir-91b039247/] | Email: [bakirgamze4@gmail.com]
