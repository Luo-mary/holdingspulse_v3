# WhyTheyBuy — Demo Video Script (English)

## 180-Second Version (fast pitch)

### first 30 seconds
Hi everyone, we are the team to build WhyTheyBuy, consisting of 3 data scientists and engineers who are motivated to contribute to AI application community. 

In today’s markets, disclosure visibility is high, but true understanding is low. **WhyTheyBuy** aims to fill the gap between tons of financial information and systematic investment logic, democratizing investment reasoning system for retail investors.

**WhyTheyBuy** is a multi-model multi-agenti AI application that helps you understand **why** famous investors changed their holdings with a 6-pillar reasoing system, leveraging Google Gemini 3 and AI ecosystems.

### 31-60 seconds
So, let's see what is inside. This is the user interface, where you can see most famous financial institutions in the world. You can add investors to your watch list. We also shows a default "free" investor: berkshire hathaway, one of the most famous investors in the world. All financial information in this application are declosed from SEC form 13F filling.

For each investors, it will start with a general introduction and portfolio overview consists of sector location risk activity and holding snapshot. The most important part is holding change. It shows the increased or decreased position of each company in recent two time point (for this investor, recent 2 quarterly change). Let's click the first one to see why berkshire hathaway has increase position of Google in last quarter. 

### 60-120 seconds
The reasoning was provided by a six pillar multi-agent system: fundamental, news & market, technical, debate and risk. We try to reduce AI hallucination by well-designed output format, using external public source as evidence, measure confidence level and risk assessment. We don't provide recommendation, but education.

Let's see what is inside for each step:

In the first agent. It will be responsibly for fundamental analysis. It provided key insight from the public external resources and we also have a disclaimer to remind users the risk awareness for AI generated content. We also have a confidence level to measure how confident the insight is provided by this agent. Similar content and format hold for news and sentiment agent, market context agent and technical analysis agent. After you get all this information, it it comes to the fifth part investment debate and verdict where two agent holding bullish or bearish points are debating with each other and then they will reach agreement on the insight and on the key insight of why the investors has this holding change. Last but not least, risk assessment agent, as we will see the assessment of risk level of this insight and also expose the risk factors that under the consideration

### 120-180 seconds 
Why they buy is designed for education, avoid any recommendation, caps confidence and explicitly states what it doesn't know. In the future, we are also going to implement more advanced function in the future such as email alert to notify the users that if there is a recent holding change of their favorite investors. Hope this application can bring more financial knowledge to the retail investors and contribute to fill in information gaps. Thanks for your attention.

## supplyment points
The key is that each step builds on the previous one, which helps keep the narrative consistent and grounded. When multimodal inputs are available — like charts or filing screenshots — Gemini 3 can extract relevant signals to enrich the explanation while keeping it constrained to observable evidence.

We also built this compliance-first: the language is intentionally cautious — “may” and “could” — confidence is capped, and the system explicitly states unknowns rather than guessing.

So instead of giving you a flat summary, WhyTheyBuy shows **how** the explanation is formed step by step — helping you learn faster, with context, and with clear uncertainty.

---

## Recording Checklist (what to show on screen)
- Investor list / fund selection
- A specific holdings change: NEW / ADDED / REDUCED / SOLD OUT
- The six pillars displayed in order (scroll through each)
- Evidence / sources view (if present in the UI)
- A quick mention of “education, not advice” + “uncertainty-aware”

---

## 4) Optional 1-Line Disclaimer (spoken)
This is an educational explanation tool and not financial advice; outputs may be incomplete and should be verified against public sources.
