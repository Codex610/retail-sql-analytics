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


## Q9 — Top Revenue Generating Products

**Query:** Product-level revenue aggregation with effective price per unit
(revenue/quantity), revenue % share via SUM() OVER(), and RANK() window function.
Top 10 by revenue using LIMIT.

**Result:**
- Northwind Traders Coffee is the single biggest revenue driver — $29,900 (43.88%)
  from 650 units at $46 list price with zero discount applied
- Top 2 products are both Beverages — combined $36,718 (53.89% of total revenue)
  confirming the category dominance found in Q3
- Marmalade ranks 3rd despite only 40 units sold — purely a high price ($81) play,
  not a volume play
- Clam Chowder sells 290 units at $9.65 — high volume, low price, ranks only 5th
- All 10 products show effective price = list price — no discounts applied on
  top revenue products

**Business Implication:** Coffee is a single-product revenue dependency — if supply
is disrupted or demand shifts, the business loses 43.88% of revenue overnight.
The contrast between Marmalade (high price, low volume) and Clam Chowder (low price,
high volume) reveals two distinct product strategies coexisting in the portfolio.
The business should evaluate whether pushing Marmalade volume via promotions or
expanding Coffee's distribution would have a greater revenue impact.


## Q10 — Understocked Products with Reorder Risk

**Query:** LEFT JOIN to retain products with no inventory transactions, COALESCE()
to handle NULL stock values, HAVING clause to filter post-aggregation, and 3-tier
CASE WHEN stock status classification (Out of Stock / Critical / Low).

**Result:**
- 17 out of 45 active products (37.8%) are completely out of stock
- Total restock cost to bring all flagged products to target levels: ~$5,595
- NT Hot Cereal has the highest single restock cost at $1,000 (200 units needed)
- All Out of Stock products have current_stock = 0 — no inventory transactions
  recorded, suggesting these are either new SKUs never stocked or a data gap
- NT Tea is the only Beverage Out of Stock — notable given Beverages drives
  56% of category revenue (Q3)
- Only 1 product (Dried Plums) is in Low status — everything else is either
  fully stocked or completely empty, no middle ground

**Business Implication:** 37.8% stock-out rate is operationally critical. NT Tea
being out of stock in the top revenue category is the highest priority restock.
The binary pattern (fully stocked or completely empty) suggests an all-or-nothing
purchasing strategy rather than continuous replenishment — a supply chain process
risk that should be flagged to operations management.


## Q11 — Discount Rate Analysis by Category

**Query:** Gross vs net revenue comparison to calculate actual revenue lost to
discounting, discount impact % of gross revenue, and CASE WHEN 4-tier discount
classification (No Discount / Minimal / Moderate / Heavy).

**Result:**
- Zero discounts applied across all 14 product categories — every transaction
  was billed at full list price
- Gross revenue equals net revenue exactly: $68,137 with $0 lost to discounting
- This is consistent with Q9 findings where effective price per unit matched
  list price exactly for all top 10 products

**Business Implication:** Two possible interpretations — either this business has
a strict no-discount pricing policy (premium positioning, strong brand power) or
the sample dataset simply has no discount records populated. In a real analytics
role, this finding would warrant a data quality check: verify with the business
whether discounts are tracked in a separate table or applied outside the order
system. Flagging data gaps is as valuable as finding insights — it prevents
incorrect conclusions from being acted upon.

**SQL Note:** The query infrastructure for gross vs net comparison is fully built
and production-ready. If discount data is ever populated, it will surface
margin erosion by category automatically without any query changes.


## Q12 — Discontinued Products Still Being Ordered

**Query:** Boolean flag filter (discontinued = 1) to identify products that should
be inactive, with order frequency, revenue generated, and CASE WHEN operational
risk classification (High/Medium/Low based on order count).

**Result:**
- Data quality finding: the discontinued flag is set to 0 for all 45 products
  in this dataset — no products are marked as discontinued in the source data
- Query returned all products due to this data gap, confirming the flag column
  exists structurally but was never populated with discontinuation records
- If the flag were correctly populated, NT Coffee (5 orders, $29,900, 136 active
  days) and NT Beer (3 orders, $6,818) would be the highest operational risks —
  together representing $36,718 in revenue from potentially unauthorized sales

**Business Implication:** In a real analytics engagement, this finding would
trigger an immediate data governance conversation — a product status flag that
is never updated is worse than having no flag at all, because it creates false
confidence that all products are active. Recommendation: implement a product
lifecycle management process where discontinued status is updated at source
within 24 hours of a product being delisted.

**SQL Note:** Query logic and schema are production-ready. This is a data
population issue, not a query issue — an important distinction when presenting
findings to stakeholders.


## Q13 — Average Shipping Delay Analysis

**Query:** DATEDIFF() for shipping delay calculation, MIN/MAX for range analysis,
SUM(CASE WHEN DATEDIFF > 7 THEN 1 ELSE 0) conditional count pattern for late
shipment flagging, and 3-tier CASE WHEN performance classification.

**Result:**
- 5 out of 6 months rated Fast — overall shipping performance is strong
- March is the only Normal month with 4.0 avg shipping days and 1 late shipment
  (20% late rate) — notable because March is also the highest revenue month
  at $32,609 (Q2), suggesting volume pressure may strain fulfillment capacity
- April through June all show 0.0 avg shipping days — data quality flag,
  shipped_date = order_date for all these orders which is operationally
  implausible for physical goods
- One March order took 14 days to ship — the worst individual delay in the dataset
- February fastest overall at 1.7 avg days

**Business Implication:** The 0.0 shipping days in April–June is a data integrity
issue — either shipped_date is being recorded as order_date incorrectly, or these
are digital/service orders with instant fulfillment. This should be validated with
the operations team before using shipping KPIs in any executive dashboard. March's
20% late shipment rate during peak revenue month is the most operationally
significant finding — scaling fulfillment capacity ahead of Q1 peak demand should
be a planning priority.


## Q14 — Employee Performance on High-Value Orders

**Query:** Correlated subquery inside CASE WHEN inside COUNT DISTINCT to flag
orders exceeding $2,000 threshold, SUM() OVER() for revenue share %, and
RANK() window function for performance ranking.

**Result:**
- Top 2 employees (Nancy Freehafer + Anne Hellung-Larsen) handle 61.97% of
  total revenue between them — both Sales Representatives
- Anne Hellung-Larsen has the highest AOV at $2,853.46 and 2 high-value orders
  — most efficient revenue generator per order
- Nancy Freehafer leads in volume (11 orders) but lower AOV ($2,023) — quantity
  over quality compared to Anne
- Mariya Sergienko handles 7 orders (tied 2nd highest volume) but zero
  high-value orders and only $896 AOV — significant efficiency gap vs peers
  with similar order counts
- Andrew Cencini is VP of Sales but ranks 7th by revenue at $2,997.50 —
  below 5 of his Sales Representatives, suggesting he is in a management
  rather than direct sales role
- Laura Giussani (Sales Coordinator) handles only 1 order at $680 —
  role likely not focused on direct sales

**Business Implication:** Performance gap between top and bottom Sales Reps
is stark — Nancy and Anne together outperform the remaining 6 employees
combined ($42,229 vs $25,907). Mariya Sergienko is the clearest coaching
opportunity — 7 orders but no high-value wins suggests she needs support
on upselling and account development. Anne's $2,853 AOV should be studied
as a best practice model for the rest of the team.


## Q15 — Late Shipment % by Order Size

**Query:** Two-level derived table pattern — inner subquery calculates per-order
revenue and shipping days, outer query buckets into size tiers and applies
conditional count pattern SUM(CASE WHEN ... THEN 1 ELSE 0 END) for
late/on-time/same-day classification.

**Result:**
- Only 1 late shipment across all 32 orders (3.125% overall late rate) —
  strong overall fulfillment performance
- The single late order falls in the Medium ($500–$999) bucket — 12.5%
  late rate for that tier, highest of all four buckets
- Enterprise orders (>$2,000) have the best performance — 0% late rate
  and 0.2 avg shipping days, with 5 out of 6 shipped same day
- Large orders ($1,000–$1,999) also perfect — 0% late, 7 out of 10 same day
- Counter-intuitive finding: bigger orders ship faster — Enterprise AOV
  is $4,991 with near-instant fulfillment vs Medium at $625 with 2.4 avg days
- 22 out of 32 orders (68.75%) were shipped same day across all tiers

**Business Implication:** The business appears to prioritize high-value order
fulfillment — Enterprise and Large orders get same-day treatment while Medium
orders lag. This could be intentional (VIP customer prioritization) or
accidental (warehouse processes favor bulk picks). Either way, the Medium
tier needs attention — a 12.5% late rate on $500–$999 orders affects
a meaningful customer segment. Standardizing same-day fulfillment across
all tiers would reduce this gap with minimal operational change.


## Q16 — Shipping Cost Analysis by Region

**Query:** Freight-to-revenue efficiency ratio (shipping cost / revenue * 100),
net revenue after freight deduction, RANK() window function by total freight
spend, and 3-tier CASE WHEN efficiency classification (High Cost / Moderate /
Efficient).

**Result:**
- NV and CO are High Cost shipping regions — freight consumes 15.21% and
  14.01% of revenue respectively, well above the 10% threshold
- WI has the highest absolute freight spend ($612) but only Moderate efficiency
  at 7.64% — high spend justified by high revenue ($8,007)
- TN is the most efficient high-revenue state — $15,432 revenue with only
  $130 freight (0.84%) — Amritansh Raghav's orders are extremely profitable
  after logistics costs
- ID and WA show $0 freight — same data quality pattern as Q13 same-day
  shipments, likely digital orders or freight recorded elsewhere
- NY is a standout efficiency win — 4 orders, $4,949 revenue, only $29
  total freight (0.59% ratio) — most cost-efficient physical shipping state

**Business Implication:** NV and CO freight costs need immediate review —
at 15% freight-to-revenue, these states are barely profitable after logistics.
Two options: negotiate better carrier rates for mountain/western routes, or
apply a regional freight surcharge to NV and CO customers. TN and NY
represent the ideal logistics model — high revenue, minimal freight burden.
The $0 freight states (ID, WA) need data validation before any logistics
decisions are made using this data.


## Q17 — Customer Revenue Ranking with Window Functions

**Query:** Three ranking functions compared side by side (RANK, DENSE_RANK,
ROW_NUMBER), cumulative revenue using SUM() OVER() with ROWS BETWEEN UNBOUNDED
PRECEDING AND CURRENT ROW window frame, and revenue % share per customer.
All computed from a derived table pre-aggregating customer totals.

**Result:**
- RANK, DENSE_RANK, and ROW_NUMBER all produce identical results here —
  no tied revenue values exist in this dataset, making all three equivalent.
  In datasets with ties, RANK skips numbers (1,1,3), DENSE_RANK does not (1,1,2),
  ROW_NUMBER always unique (1,2,3)
- Top 3 customers reach 54.65% cumulative revenue — more than half of all
  revenue from just 3 out of 15 customers (20% of customer base)
- Top 5 customers reach 68.79% — classic Pareto pattern approaching 80/20 rule
- Top 10 customers cover 91.21% of revenue — bottom 5 customers contribute
  only 8.79% combined
- Revenue drop-off is steep: rank 1 ($15,432) to rank 5 ($4,683) is a 70%
  decline in individual customer value

**Business Implication:** The cumulative % column is the most actionable output
here — it tells the business exactly where to draw the line for tiered account
management. Top 3 customers deserve dedicated account managers. Customers 4–10
warrant regular check-ins. Customers 11–15 ($8.79% combined) can be served
through self-service or automated outreach. This is a direct input to a
customer success strategy.


## Q18 — Cumulative Monthly Revenue with Running Totals

**Query:** SUM() OVER() with ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
for running total, cumulative % of annual total, monthly % share, and RANK()
on monthly revenue — all computed from a derived table of monthly aggregates.

**Note:** MySQL 8 does not support LAG(SUM() OVER()) OVER() nested window functions.
Milestone detection was derived manually from cumulative % output instead.

**Result:**
- 50% revenue milestone crossed in March — cumulative jumps from 8.92%
  (February) to 56.78% (March) in a single month
- 75% milestone crossed in April — cumulative reaches 85.18% by end of April
- Business earns 85.18% of annual revenue in just 2 months (March + April)
- January and February combined contribute only 8.92% — effectively a
  slow ramp period before the March spike
- May is the weakest month by both revenue ($1,788) and rank (6th) despite
  coming immediately after the two strongest months
- June closes the year at 3rd highest monthly revenue ($8,306) — suggesting
  a partial recovery after the May dip

**Business Implication:** The business crosses its annual halfway point in
March alone — driven by the Coffee and Beverage demand spike identified in
Q2 and Q3. The January–February period (8.92% of revenue) is a strategic
window for the business to run promotions, clear slow inventory, or invest
in pipeline building ahead of the March peak. The May collapse after April's
strong performance (28.41%) warrants investigation — is this a demand drop,
a fulfillment gap, or a data collection issue?


## Q19 — Month-Over-Month Revenue Growth Rate

**Query:** LAG() window function to access previous month's revenue, absolute
and percentage change calculation, NULLIF() for January baseline edge case,
and 4-tier CASE WHEN growth classification (Strong Growth / Moderate Growth /
Moderate Decline / Sharp Decline).

**Result:**
- March is the most explosive month — +1,354.80% MoM growth from February,
  the single largest revenue swing in the dataset (+$30,367)
- May is the worst month — -90.76% MoM decline from April, losing $17,566
  in a single month, the sharpest absolute drop in the dataset
- June recovers strongly at +364.44% MoM from May's low base — but this
  partly reflects how low May was rather than genuine demand acceleration
- 3 out of 5 measurable months show Sharp Decline — revenue pattern is
  extremely volatile with no stable growth trajectory
- Zero months classified as Moderate Growth — every month is either
  explosive growth or sharp decline, no middle ground

**Business Implication:** A 1,354% spike followed by consistent sharp
declines is not a healthy growth pattern — it signals event-driven or
seasonal demand rather than compounding business growth. The March spike
is almost certainly tied to a single large order or promotional event
(Coffee dominance from Q9 supports this). The business needs to smooth
revenue distribution across months — either by securing recurring contracts,
building subscription revenue, or running counter-seasonal promotions in
February and May to fill the valleys. Relying on a single month for 47.86%
of annual revenue is an existential planning risk.


## Q20 — Top Product Per Category (CTE + ROW_NUMBER + PARTITION BY)

**Query:** Two chained CTEs — product_revenue CTE calculates per-product metrics
with ROW_NUMBER() OVER(PARTITION BY category) for within-category ranking and
SUM() OVER(PARTITION BY category) for category-level % share. category_totals
CTE aggregates category totals and product counts. Final SELECT filters
WHERE category_rank = 1 to return only the top product per category.

**Result:**
- 9 out of 14 categories (64.3%) have a single product with 100% Monopoly
  status — only one product sold in that entire category
- NT Coffee is Dominant at 78.15% of Beverages revenue — the only multi-product
  category where the top product doesn't have a complete monopoly
- Beverages is the only category with genuine competition (4 products) —
  all other categories have 1–2 products maximum
- NT Marmalade leads Jams at 56.45% and NT Dried Apples leads Dried Fruit
  at 56.05% — both Leading tier, the most competitive categories after Beverages
- NT Ravioli controls 83.69% of Pasta revenue despite only 1 order —
  Monopoly classification from minimal competition not genuine demand strength

**Business Implication:** 64.3% single-product categories means the portfolio
has almost no redundancy — if any one product is discontinued, unavailable,
or faces a price increase, that entire category revenue disappears overnight.
This is a product diversification risk that compounds the customer concentration
risk found in Q4 and Q17. The business is simultaneously dependent on one
product per category AND one category (Beverages) for over half its revenue —
a compounding single point of failure that any serious business review should
flag as a strategic priority.