# Recommendations — Customer Retention

Based on the hypothesis testing in `SQL_Queries.sql` and the KPI workbook (`KPI_Analysis.xlsx`), the analysis (illustrative figures) found:

| Hypothesis | Finding | Verdict |
|---|---|---|
| H1 — Onboarding | Customers with incomplete 14-day onboarding churned at **11.4%** vs. **3.1%** for those who completed it | **Strongly supported** |
| H2 — Engagement decay | Cancelled customers showed a **42% drop** in usage events in their final 30 days vs. the prior 30 | **Strongly supported** |
| H3 — Plan tier | Entry-tier plan churn (**7.9%**) was higher than premium-tier (**2.6%**) | **Supported** |
| H4 — Support friction | Customers with 2+ unresolved tickets churned at **9.8%** vs. **4.0%** | **Supported** |
| H5 — Payment recovery | Customers whose failed payment was never recovered churned at **68%**; recovered-within-3-days churned at **6%** | **Strongly supported** |

## Prioritized Recommendations

Prioritized using Impact (revenue at risk addressed) vs. Effort (implementation complexity).

### 1. Fix failed-payment recovery flow — **High Impact, Low Effort**
- Add automated retry logic on day 1, day 3, and day 7 after a failed payment (currently manual/ad hoc)
- Send proactive "update your payment method" email + in-app banner immediately on failure
- **Owner:** Product/Engineering · **Target:** Reduce avg. recovery time from 9 days to ≤3 days

### 2. Redesign the 14-day onboarding checklist — **High Impact, Medium Effort**
- Identify the 3 actions most correlated with retention and make them the guided first-run experience
- Add a Customer Success touchpoint (email or call) for accounts at day 7 with < 50% onboarding completion
- **Owner:** Product + Customer Success · **Target:** +15pp onboarding completion rate

### 3. Build a usage-decline early warning trigger — **High Impact, Medium Effort**
- Flag accounts with a ≥30% drop in usage over a rolling 30-day window
- Route flagged accounts to Customer Success for proactive outreach before renewal
- **Owner:** Data/Customer Success · **Target:** Intervene on at-risk accounts 30+ days before churn, not after

### 4. Prioritize support ticket resolution for paying customers — **Medium Impact, Low Effort**
- SLA: no unresolved ticket older than 5 business days for active subscribers
- Escalation path for any customer with 2+ open tickets
- **Owner:** Customer Support · **Target:** Reduce churn in the "2+ unresolved tickets" segment from 9.8% to ≤5%

### 5. Re-evaluate entry-tier plan value proposition — **Medium Impact, High Effort**
- Investigate whether entry-tier churn is price-driven or feature-gap-driven (requires customer interviews / exit survey analysis)
- Consider a mid-tier "step-up" plan to reduce the value gap
- **Owner:** Product + Pricing · **Target:** Reduce entry-tier churn from 7.9% toward premium-tier levels (directional, needs further discovery)

## Roadmap (Suggested Sequencing)

| Quarter | Focus |
|---|---|
| Q1 | Failed-payment recovery flow (#1), Support SLA (#4) — fastest wins |
| Q2 | Onboarding redesign (#2), Usage-decline early warning (#3) |
| Q3 | Entry-tier value proposition discovery (#5) |

## Tracking
Progress against these recommendations should be tracked against the KPI targets defined in `Business_Problem.md` (monthly churn rate, onboarding completion rate, payment recovery time), reviewed monthly with the VP of Customer Success and Finance.
