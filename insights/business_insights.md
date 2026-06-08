## Q1 — Total Revenue Per Year

**Query:** Annual revenue aggregated from order line items with discount applied.

**Result:** The business generated $68,137 in total revenue across 40 orders in 2006.

**Business Implication:** With an average order value of ~$1,703, the business operates
in a mid-to-high ticket size range. A single year snapshot suggests this is either a
new business or a sample period — further monthly breakdown (Q2) will reveal
seasonality patterns.


## Q2 — Monthly Revenue Trend

**Query:** Monthly revenue aggregated with % share using SUM() OVER() window function.

**Result:**
- March alone contributes 47.86% of total annual revenue ($32,609 from just 8 orders)
- April is second at 28.41% with the highest order volume (13 orders)
- Q1+Q2 (Jan–Jun) accounts for 100% of data — no H2 orders in this sample period
- May is the weakest month at just 2.62% revenue share despite 4 orders

**Business Implication:** Revenue is heavily concentrated in March–April (76% combined).
This signals either a seasonal demand spike or a promotional cycle in Q1. The business
should investigate what drives March performance — if it's a campaign, replicating it
in low months like May ($1,788) could meaningfully lift annual revenue.


## Q3 — Revenue Contribution by Product Category

**Query:** Three-table JOIN (orders → order_details → products) with RANK() window 
function to rank categories by revenue without LIMIT.

**Result:**
- Beverages dominates with 56.15% of total revenue ($38,260) across 11 orders
- Top 3 categories (Beverages, Jams, Dried Fruit) account for 70.12% of revenue
- Bottom 5 categories combined contribute only 8.36% despite 11 total orders
- Dairy Products punches above its weight — only 2 orders but $3,132 revenue
  (avg order value of $1,566, highest in the dataset)

**Business Implication:** Heavy revenue concentration in Beverages signals both an
opportunity and a risk. If Beverage demand drops, the business loses over half its
revenue. Recommend diversifying focus toward high-AOV categories like Dairy Products
and investing less shelf space in low-performing categories like Grains and Oil.