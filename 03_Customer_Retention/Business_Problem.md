# Business Problem — Customer Retention

## Background
A subscription-based business (monthly SaaS/consumer subscription model) has seen its monthly churn rate climb from **3.2% to 5.8%** over the last two quarters. The Customer Success and Finance teams have flagged this to leadership because it is starting to offset new customer acquisition growth.

## Problem Statement
> "We don't know *why* churn is rising or *which customers* are most likely to leave next, so we can't target retention efforts effectively. We need a data-driven view of where churn is concentrated and what's driving it, plus concrete, prioritized actions."

## Scope

**In scope**
- Subscription customers only (not one-time purchase customers)
- Last 12 months of subscription and usage data
- Churn defined as: voluntary cancellation OR failed payment with no recovery within 30 days

**Out of scope**
- Pricing strategy redesign (flagged as a separate initiative)
- New market/segment expansion
- Involuntary churn caused by fraud/chargebacks (handled by Risk team)

## Stakeholders
| Stakeholder | Interest |
|---|---|
| VP Customer Success | Wants an actionable, prioritized retention plan |
| Finance | Wants a revenue-at-risk quantification |
| Product | Wants to know if churn correlates with specific features/usage patterns |
| Marketing | Wants to know if churn correlates with acquisition channel |

## Hypotheses to test
1. **H1 — Onboarding hypothesis:** Customers who don't complete key onboarding actions in the first 14 days churn at a higher rate.
2. **H2 — Engagement decay hypothesis:** A drop in usage frequency in the 30 days before renewal predicts churn.
3. **H3 — Price sensitivity hypothesis:** Customers on lower-tier plans churn at a higher rate than higher-tier plans.
4. **H4 — Support friction hypothesis:** Customers with 2+ unresolved support tickets in a billing cycle churn at a higher rate.
5. **H5 — Payment failure hypothesis:** Failed payment events that aren't recovered quickly are a leading indicator of churn, not just a symptom.

## Approach
1. Run cohort retention analysis by signup month (`SQL_Queries.sql`)
2. Segment churned vs. retained customers against each hypothesis
3. Quantify revenue at risk and build a KPI tracking workbook (`KPI_Analysis.xlsx`)
4. Translate findings into prioritized, actionable recommendations (`Recommendations.md`)

## Success Metrics
- Reduce monthly churn rate from 5.8% back to ≤ 4.0% within two quarters
- Increase 14-day onboarding completion rate by 15 percentage points
- Reduce time-to-recovery on failed payments from avg. 9 days to ≤ 3 days
