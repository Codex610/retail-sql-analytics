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


## Q4 — Top 5 Customers by Revenue

**Query:** Three-table JOIN (customers → orders → order_details) with CONCAT() 
for name formatting, revenue % share via SUM() OVER(), and LIMIT 5.

**Result:**
- Top 5 customers contribute 68.78% of total revenue ($46,872 out of $68,137)
- Amritansh Raghav (Company BB) is #1 at $15,432 — 3 orders, high avg order value of $5,144
- Ming-Yang Xie (Company G) is #2 at $13,800 from just 1 order — single highest-value
  transaction in the dataset, extreme concentration risk
- Francisco Pérez-Olaeta places 5 orders but ranks 3rd — frequent but lower-value buyer
- Top 2 customers alone account for 42.9% of all revenue

**Business Implication:** The business has dangerous revenue concentration — losing
either of the top 2 customers would wipe out 42.9% of revenue overnight. Recommend
building loyalty programs for top accounts and actively developing mid-tier customers
(ranks 3–5) into higher-value relationships to reduce dependency risk.


## Q5 — Average Orders Per Customer

**Query:** Three-table JOIN with CASE WHEN segmentation into High/Medium/Low 
frequency buckets based on order count, plus avg order value per customer.

**Result:**
- 4 High Frequency customers (4+ orders), 3 Medium (3 orders), 8 Low (1–2 orders)
- Most valuable anomaly: Amritansh Raghav is Medium Frequency (3 orders) but has
  the highest AOV at $5,144 — more valuable than all 4 High Frequency customers
- Ming-Yang Xie places only 1 order but at $13,800 AOV — highest single transaction
- Roland Wacker is High Frequency (4 orders) but lowest AOV at $353 — high engagement,
  low value
- 53% of customers (8/15) are Low Frequency with 1–2 orders

**Business Implication:** Frequency alone is a misleading loyalty metric here. A better
segmentation would combine frequency + AOV (classic RFM logic). Roland Wacker needs
upselling — 4 visits but only $353 avg spend. Amritansh Raghav and Sven Mortensen
are high-AOV low-frequency customers who could be nudged into repeat purchases with
targeted outreach.


## Q6 — Churn Risk Analysis

**Query:** MAX/MIN order dates per customer, DATEDIFF() for lifespan, DATE_SUB() 
with correlated subquery for dynamic date reference, CASE WHEN for 3-tier 
churn risk segmentation.

**Result:**
- 2 customers At Risk (last order 5+ months ago): Karen Toh and John Edwards,
  both single-order customers from Las Vegas with combined revenue of $2,695
- 3 customers Need Attention (last order 2–5 months ago) including Ming-Yang Xie
  — the #2 revenue customer at $13,800 from a single order in March
- 10 customers Active (ordered within last month)
- Critical finding: Ming-Yang Xie is flagged Needs Attention despite being the
  highest single-order value customer — no repeat purchase in 3 months is a
  significant retention risk worth $13,800

**Business Implication:** Immediate re-engagement priority should be Ming-Yang Xie
— a single follow-up could recover a $13,800+ repeat order. Karen Toh and John
Edwards are likely one-time buyers; a win-back campaign with a discount incentive
is warranted. The 10 Active customers should be nurtured with loyalty rewards to
maintain engagement before they slide into the At Risk bucket.


## Q7 — Average Order Value by Country

**Query:** Derived table subquery in FROM clause to pre-calculate per-order revenue
before averaging — required pattern when AVG(SUM()) is needed. RANK() window
function for country-level AOV ranking.

**Result:**
- All 15 customers are based in the USA — no international sales in this dataset
- Overall AOV is $1,602.72 across 40 orders
- Revenue per customer averages $4,542.47 — driven upward by high-value outliers
  like Ming-Yang Xie ($13,800 single order) and Amritansh Raghav ($15,432 total)

**Business Implication:** The business is entirely US-dependent with zero geographic
diversification. This is both a concentration risk and an untapped opportunity —
expanding to even 2–3 international markets could meaningfully reduce domestic
dependency. The high AOV of $1,602 suggests a B2B or premium product positioning
that could translate well to international markets.

**SQL Note:** Direct AVG(SUM()) is not valid in SQL — a derived table was used to
first calculate per-order totals, then average them in the outer query. This is a
common interview pattern worth noting.


## Q8 — Customer Lifetime Value (CLV)

**Query:** NULLIF() to prevent division by zero for single-order customers,
estimated monthly value from lifespan-adjusted spend rate, RANK() window
function, and CASE WHEN for Platinum/Gold/Silver/Bronze CLV tiering.

**Result:**
- 2 Platinum customers (Amritansh Raghav + Ming-Yang Xie) generate $29,232 combined
  — 42.9% of total revenue from just 13.3% of the customer base
- Amritansh Raghav has the highest estimated monthly value at $5,201 — most
  consistently valuable customer across both volume and frequency
- Ming-Yang Xie is Platinum by total spend but NULL monthly value — single order
  with 0 lifespan days, making CLV projection impossible without repeat purchase data
- 1 Gold, 7 Silver, 5 Bronze customers make up the remaining 57.1% of revenue
- Roland Wacker is an anomaly — 4 orders (High Frequency from Q5) but Bronze tier
  at only $1,412 total revenue and $694 estimated monthly value

**Business Implication:** Platinum tier needs white-glove retention treatment —
losing either customer is a $10,000+ revenue event. Ming-Yang Xie's NULL monthly
value is the biggest unknown in the dataset; converting this single-order Platinum
customer into a repeat buyer should be the #1 sales priority. Roland Wacker's
Bronze status despite high frequency suggests upselling opportunities — he visits
often but spends little per order.