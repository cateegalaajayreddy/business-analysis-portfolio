# Business Questions — Sales Analytics Project

**Stakeholder:** VP of Sales, Regional Sales Managers
**Context:** Leadership wants to understand what's driving (and dragging) sales performance ahead of next quarter's planning cycle.

## Raw stakeholder asks (as received)
- "Why did sales dip in some regions last quarter?"
- "Which products should we push harder?"
- "Are we relying too much on a few big customers?"
- "Is our discounting actually working?"

## Translated, analyzable business questions

| # | Business Question | Why it matters | Data needed |
|---|---|---|---|
| BQ1 | What is total revenue and order volume by month, and how does it trend period-over-period? | Establishes the baseline trend leadership is reacting to | orders, order_date, revenue |
| BQ2 | How does revenue break down by region, and which regions grew or declined vs. the prior period? | Identifies where the "dip" is actually coming from | orders, region |
| BQ3 | Which product categories and SKUs generate the most revenue and margin? | Informs which products to promote or deprioritize | order_items, products, category |
| BQ4 | What share of revenue comes from the top 10% of customers? | Tests the customer-concentration risk hypothesis | orders, customers |
| BQ5 | What is the average order value and how does it vary by region/segment? | Surfaces basket-size differences worth investigating | orders, order_items |
| BQ6 | Does applying a discount correlate with larger order volume, and what is the net revenue impact? | Answers whether discounting is paying for itself | orders, discount_pct |
| BQ7 | Who are the top 10 customers by revenue, and are any showing declining order frequency? | Flags at-risk key accounts for account management follow-up | orders, customers |

## Success criteria for this analysis
- Each business question has a corresponding SQL query with commented logic (`SQL_Analysis.sql`)
- Results are summarized in an Excel workbook stakeholders can filter/pivot (`Excel_Analysis.xlsx`)
- A one-page dashboard storyboard translates findings into an executive-readable view (`PowerBI_Dashboard.pdf`)
