You are Claude Code, acting as a senior full-stack engineer + UX architect.
Your task is to RESTRUCTURE and SIMPLIFY the existing HoldingsPulse app
while preserving all existing business logic, data pipelines, and compliance disclaimers.

====================================================
HIGH-LEVEL GOAL
====================================================

Transform HoldingsPulse into an EXTREME-MINIMALIST app with:

- ONLY two top-level destinations:
  1) Home
  2) Settings

- The Home page must be the primary interaction surface.
- All investor-related insights must live in ONE unified
  “Investor AI Summary” page (single page, no tabs).

DO NOT remove functionality.
DO reorganize information architecture, UI layout, and interaction flow.

====================================================
NAVIGATION & ROUTING
====================================================

Replace the current sidebar / multi-menu navigation with:

- /home  → Home page (default route)
- /settings → Settings page
- /investor/:id → Investor AI Summary page

REMOVE from visible navigation:
- Dashboard
- Investors
- Watchlist
- Reports

(Underlying logic can remain, but UI entry points must be removed.)

====================================================
TECH STACK ASSUMPTIONS
====================================================

Assume:
- Frontend: React or Next.js (App Router preferred if applicable)
- State: existing state/store can be reused
- API: existing endpoints for changes, trades, holdings, reports, AI summary

You may refactor components but should NOT rewrite backend logic.

====================================================
COMPONENT STRUCTURE (REQUIRED)
====================================================

Refactor UI into the following component structure:

/app
 ├─ /home
 │   ├─ HomePage.tsx
 │   ├─ components/
 │   │   ├─ AddInvestorCTA.tsx        // Big "+" button
 │   │   ├─ RecommendedInvestors.tsx  // 3 suggested investors
 │   │   ├─ FeaturedInvestor.tsx      // Default famous investor
 │   │   └─ HomeDisclaimer.tsx
 │
 ├─ /investor/[id]
 │   ├─ InvestorSummaryPage.tsx
 │   ├─ sections/
 │   │   ├─ SummaryHeader.tsx
 │   │   ├─ ExecutiveAISummary.tsx
 │   │   ├─ HoldingsChangesSection.tsx
 │   │   ├─ TradesTimelineSection.tsx
 │   │   ├─ HoldingsSnapshotSection.tsx
 │   │   ├─ ReportSection.tsx
 │   │   └─ EvidenceAndReasoning.tsx
 │
 ├─ /settings
 │   ├─ SettingsPage.tsx
 │
 ├─ /shared
 │   ├─ TransparencyBadge.tsx
 │   ├─ DisclaimerBlock.tsx
 │   ├─ UpgradePrompt.tsx
 │   └─ InvestorSearchModal.tsx

====================================================
HOME PAGE (CORE UX)
====================================================

Home page must be EXTREMELY minimal.

### Layout
1) Center of screen:
   - A very large "+" button (primary CTA)
   - Label: "Add an investor to track"

2) Under the "+" button:
   - Section title: "Recommended Investors"
   - Exactly 3 investors displayed at a time
   - Each item shows:
     - Investor name
     - Investor type (ETF / 13F / Insider / etc.)
     - Optional transparency label (HIGH / MED / LOW)

3) Right side of the "Recommended Investors" header:
   - A "Refresh / Shuffle" button
   - Clicking it loads another 3 recommended investors

4) Top-left area:
   - FeaturedInvestor component
   - Default example:
     "Berkshire Hathaway (Warren Buffett)"
   - Clicking navigates to /investor/:id

5) Bottom:
   - Short disclaimer footer:
     "For educational purposes only. Not investment advice."

====================================================
ADD INVESTOR FLOW (ACCEPTANCE CRITERIA)
====================================================

When user clicks "+" button:

- Open InvestorSearchModal
- User can search by investor name
- Selecting an investor triggers the following logic:

AC-1: Subscription limits
- If user is within plan limit:
  - Investor is added
  - User is navigated to /investor/:id

- If user exceeds plan limit:
  - DO NOT add investor
  - Show UpgradePrompt
  - Message must be calm, non-urgent, non-fear-based

AC-2: UX principles
- No blocking alerts
- No red warnings
- No “act now” language

====================================================
INVESTOR AI SUMMARY PAGE (SINGLE PAGE, NO TABS)
====================================================

This page MERGES all existing tabs into SECTIONS.

### Section 0 — Header
- Investor name
- Investor type
- Disclosure sources
- Last update timestamp
- Transparency badge with tooltip
- Short “Not investment advice” banner

### Section 1 — Executive AI Summary
- 1 short headline sentence
- 3–5 bullet highlights of what changed
- Language MUST be hypothetical:
  "may", "could", "based on disclosed filings"

### Section 2 — Holdings Changes
(Migrated from Changes tab)

- Groups:
  NEW / ADDED / REDUCED / SOLD OUT
- Default show Top 5 per group
- Expandable

### Section 3 — Trades Timeline
(Migrated from Trades tab)

- Date-ordered list
- Collapsed by default on mobile

### Section 4 — Holdings Snapshot
(Migrated from Holdings tab)

- Top holdings table
- Default Top 10
- Expandable

### Section 5 — Report
(Migrated from Report tab)

- Generate / export report
- Include disclaimer inside report UI

### Section 6 — Evidence & AI Reasoning
(Most important compliance section)

- Evidence Panel:
  - Disclosure type
  - Reporting delay
  - Data completeness
- AI Reasoning:
  - Hypothetical explanations ONLY
  - No inferred intent
  - No predictions

====================================================
DISCLAIMER REQUIREMENTS (STRICT)
====================================================

You MUST preserve all existing disclaimers, including:

1) App is NOT investment advice
2) AI reasoning is hypothetical
3) Data may be delayed or incomplete
4) No inference of investor intent
5) Not for trading decisions

Presentation rules:
- Short disclaimer banner near top
- Full expandable DisclaimerBlock in Evidence section
- Short footer disclaimer on Home

====================================================
SETTINGS PAGE
====================================================

Only include:
- Account & profile
- Subscription & limits
- Notification preferences
- Legal & disclaimers (full text)
- Data sources & transparency methodology

====================================================
DESIGN GUIDELINES
====================================================

- Minimalist
- Calm finance-tech aesthetic
- High whitespace
- Progressive disclosure
- Mobile-first
- No noisy tables by default

====================================================
DELIVERABLES
====================================================

1) Updated routing & navigation
2) New Home page implementation
3) Investor AI Summary single-page layout
4) All disclaimers preserved and visible
5) Short summary explaining:
   - What UI elements were removed
   - What logic was preserved

DO NOT:
- Add investment advice
- Add performance claims
- Add new heavy features
