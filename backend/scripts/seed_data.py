"""
Seed script for HoldingsPulse database.

This script populates the database with diverse example investors demonstrating
the generic investor framework - NOT limited to ARK or 13F filers.

Usage:
    python -m scripts.seed_data
"""
import asyncio
import sys
from pathlib import Path

# Add parent directory to path
sys.path.insert(0, str(Path(__file__).parent.parent))

from sqlalchemy import select
from app.database import AsyncSessionLocal
from app.models.investor import (
    Investor,
    DisclosureSource,
    StrategyNote,
    InvestorType,
    DisclosureSourceType,
    DataGranularity,
    AlertFrequency,
    SupportedFeature,
    SourceReliabilityLevel,
    DataGranularityLevel,
    TransparencyScorer,
    update_investor_transparency,
    get_default_features_for_disclosure,
    get_default_alert_frequencies,
)


# =============================================================================
# DIVERSE INVESTOR EXAMPLES
# =============================================================================

INVESTORS = [
    # =========================================================================
    # ETF MANAGERS (Daily/Periodic Disclosure)
    # =========================================================================
    {
        "name": "ARK Innovation ETF (ARKK)",
        "slug": "ark-arkk",
        "short_name": "ARKK",
        "description": (
            "ARK Innovation ETF is an actively managed ETF that seeks long-term growth "
            "of capital by investing in companies relevant to disruptive innovation."
        ),
        "investor_type": InvestorType.ETF_MANAGER,
        "expected_update_frequency": DataGranularity.DAILY,
        "typical_reporting_delay_days": 1,
        # Transparency fields
        "source_reliability": SourceReliabilityLevel.OFFICIAL_VOLUNTARY,
        "data_granularity_level": DataGranularityLevel.POSITION_LEVEL,
        "aum_billions": "~$8B",
        "website_url": "https://ark-invest.com",
        "is_featured": True,
        "supported_features": [
            SupportedFeature.HOLDINGS_DIFF.value,
            SupportedFeature.TRADE_HISTORY.value,
            SupportedFeature.AI_SUMMARY.value,
            SupportedFeature.AI_RATIONALE.value,
            SupportedFeature.INSTANT_ALERTS.value,
            SupportedFeature.WEIGHT_TRACKING.value,
        ],
        "supported_alert_frequencies": [
            AlertFrequency.INSTANT.value,
            AlertFrequency.DAILY_DIGEST.value,
            AlertFrequency.WEEKLY_DIGEST.value,
        ],
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.ETF_HOLDINGS,
                "source_name": "ARK Daily Holdings CSV",
                "is_primary": True,
                "data_granularity": DataGranularity.DAILY,
                "reporting_delay_days": 1,
                "source_config": {
                    "csv_url": "https://ark-funds.com/wp-content/uploads/funds-etf-csv/ARK_INNOVATION_ETF_ARKK_HOLDINGS.csv",
                    "fund_ticker": "ARKK",
                },
                "available_fields": ["shares", "weight", "value"],
                "known_limitations": ["Execution prices not disclosed"],
            }
        ],
        "strategy_notes": [
            {
                "snippet_id": "ARK-001",
                "text": "We invest in companies we believe are leading and benefiting from cross-sector innovation.",
                "source_title": "ARK Investment Philosophy",
                "source_url": "https://ark-invest.com/investment-process",
                "topic": "innovation",
            },
            {
                "snippet_id": "ARK-002",
                "text": "We focus on five innovation platforms: AI, robotics, energy storage, DNA sequencing, and blockchain.",
                "source_title": "ARK Big Ideas 2024",
                "source_url": "https://ark-invest.com/big-ideas-2024",
                "topic": "sector_focus",
            },
        ],
    },
    {
        "name": "ARK Genomic Revolution ETF (ARKG)",
        "slug": "ark-arkg",
        "short_name": "ARKG",
        "description": (
            "ARK Genomic Revolution ETF focuses on companies expected to benefit from "
            "extending and enhancing the quality of human and other life."
        ),
        "investor_type": InvestorType.ETF_MANAGER,
        "expected_update_frequency": DataGranularity.DAILY,
        "typical_reporting_delay_days": 1,
        "data_confidence_score": 90,
        "aum_billions": "~$2B",
        "website_url": "https://ark-invest.com",
        "is_featured": True,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.ETF_HOLDINGS,
                "source_name": "ARK Daily Holdings CSV",
                "is_primary": True,
                "data_granularity": DataGranularity.DAILY,
                "source_config": {
                    "csv_url": "https://ark-funds.com/wp-content/uploads/funds-etf-csv/ARK_GENOMIC_REVOLUTION_ETF_ARKG_HOLDINGS.csv",
                    "fund_ticker": "ARKG",
                },
                "available_fields": ["shares", "weight", "value"],
                "known_limitations": ["Execution prices not disclosed"],
            }
        ],
    },
    
    # =========================================================================
    # 13F FILERS (Quarterly Disclosure)
    # =========================================================================
    {
        "name": "Berkshire Hathaway Inc.",
        "slug": "berkshire-hathaway",
        "short_name": "Berkshire",
        "description": (
            "Berkshire Hathaway is a multinational conglomerate led by Warren Buffett, "
            "known for its long-term value investing approach."
        ),
        "investor_type": InvestorType.INDIVIDUAL_INVESTOR,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 45,
        "aum_billions": "~$350B",
        "website_url": "https://berkshirehathaway.com",
        "is_featured": True,
        "supported_features": [
            SupportedFeature.HOLDINGS_DIFF.value,
            SupportedFeature.AI_SUMMARY.value,
            SupportedFeature.AI_RATIONALE.value,
            SupportedFeature.VALUE_TRACKING.value,
        ],
        "supported_alert_frequencies": [
            AlertFrequency.WEEKLY_DIGEST.value,
            AlertFrequency.ON_DISCLOSURE.value,
        ],
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001067983",
                    "filer_name": "BERKSHIRE HATHAWAY INC",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "45-day reporting delay",
                    "Quarter-end snapshot only",
                ],
            },
            {
                "source_type": DisclosureSourceType.ANNUAL_LETTER,
                "source_name": "Annual Shareholder Letter",
                "is_primary": False,
                "data_granularity": DataGranularity.ANNUAL,
                "reporting_delay_days": 60,
                "source_config": {
                    "url_pattern": "https://berkshirehathaway.com/letters/",
                },
                "available_fields": ["commentary"],
                "known_limitations": ["Selective disclosure", "Annual only"],
            },
        ],
        "strategy_notes": [
            {
                "snippet_id": "BRK-001",
                "text": "We are partial to businesses that can deploy additional capital at high rates of return.",
                "source_title": "2023 Shareholder Letter",
                "source_url": "https://berkshirehathaway.com/letters/2023ltr.pdf",
                "topic": "capital_allocation",
            },
            {
                "snippet_id": "BRK-002",
                "text": "Our favorite holding period is forever.",
                "source_title": "1988 Shareholder Letter",
                "source_url": "https://berkshirehathaway.com/letters/1988.html",
                "topic": "holding_period",
            },
        ],
    },
    {
        "name": "Bridgewater Associates",
        "slug": "bridgewater-associates",
        "short_name": "Bridgewater",
        "description": (
            "Bridgewater Associates is one of the world's largest hedge funds, "
            "known for its systematic, global macro investment approach."
        ),
        "investor_type": InvestorType.HEDGE_FUND,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 40,
        "aum_billions": "~$150B",
        "website_url": "https://bridgewater.com",
        "is_featured": True,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001350694",
                    "filer_name": "BRIDGEWATER ASSOCIATES, LP",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "45-day reporting delay",
                    "Only shows long equity positions",
                ],
            },
        ],
        "strategy_notes": [
            {
                "snippet_id": "BW-001",
                "text": "We use a systematic approach based on understanding cause-effect relationships in the economy.",
                "source_title": "Bridgewater Principles",
                "source_url": "https://principles.com",
                "topic": "systematic",
            },
        ],
    },
    {
        "name": "Renaissance Technologies",
        "slug": "renaissance-technologies",
        "short_name": "RenTech",
        "description": (
            "Renaissance Technologies is a quantitative hedge fund known for its "
            "Medallion Fund and systematic trading strategies."
        ),
        "investor_type": InvestorType.HEDGE_FUND,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 35,
        "aum_billions": "~$100B",
        "is_featured": False,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001037389",
                    "filer_name": "RENAISSANCE TECHNOLOGIES LLC",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "High turnover not fully visible",
                    "Only shows quarter-end snapshot",
                ],
            },
        ],
    },
    
    # =========================================================================
    # FAMILY OFFICES
    # =========================================================================
    {
        "name": "Soros Fund Management",
        "slug": "soros-fund-management",
        "short_name": "Soros",
        "description": (
            "Soros Fund Management is a family office managing George Soros's personal "
            "fortune, known for macro and event-driven strategies."
        ),
        "investor_type": InvestorType.FAMILY_OFFICE,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 40,
        "aum_billions": "~$25B",
        "is_featured": True,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001029160",
                    "filer_name": "SOROS FUND MANAGEMENT LLC",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "45-day reporting delay",
                ],
            },
        ],
    },
    {
        "name": "Duquesne Family Office",
        "slug": "duquesne-family-office",
        "short_name": "Duquesne",
        "description": (
            "Duquesne Family Office manages Stanley Druckenmiller's personal capital, "
            "known for macro trading and concentrated positions."
        ),
        "investor_type": InvestorType.FAMILY_OFFICE,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 40,
        "aum_billions": "~$15B",
        "is_featured": False,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001536411",
                    "filer_name": "DUQUESNE FAMILY OFFICE LLC",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "45-day reporting delay",
                ],
            },
        ],
    },
    
    # =========================================================================
    # MUTUAL FUNDS
    # =========================================================================
    {
        "name": "Fidelity Contrafund",
        "slug": "fidelity-contrafund",
        "short_name": "Contrafund",
        "description": (
            "Fidelity Contrafund is one of the largest actively managed mutual funds, "
            "seeking capital appreciation by investing in growth companies."
        ),
        "investor_type": InvestorType.MUTUAL_FUND,
        "expected_update_frequency": DataGranularity.MONTHLY,
        "typical_reporting_delay_days": 60,
        "data_confidence_score": 55,
        "aum_billions": "~$130B",
        "website_url": "https://fidelity.com",
        "is_featured": False,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.NPORT,
                "source_name": "SEC Form N-PORT",
                "is_primary": True,
                "data_granularity": DataGranularity.MONTHLY,
                "reporting_delay_days": 60,
                "source_config": {
                    "fund_name": "Fidelity Contrafund",
                    "ticker": "FCNTX",
                },
                "available_fields": ["shares", "value", "weight"],
                "known_limitations": [
                    "60-day reporting delay",
                    "Monthly snapshot only",
                    "No trade-level detail",
                ],
            },
        ],
    },
    
    # =========================================================================
    # PUBLIC INSTITUTIONS
    # =========================================================================
    {
        "name": "California Public Employees' Retirement System (CalPERS)",
        "slug": "calpers",
        "short_name": "CalPERS",
        "description": (
            "CalPERS is the largest public pension fund in the US, managing retirement "
            "benefits for California public employees."
        ),
        "investor_type": InvestorType.PUBLIC_INSTITUTION,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 45,
        "aum_billions": "~$450B",
        "website_url": "https://calpers.ca.gov",
        "is_featured": False,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0000016143",
                    "filer_name": "CALIFORNIA PUBLIC EMPLOYEES RETIREMENT SYSTEM",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                    "Diversified portfolio",
                ],
            },
        ],
    },
    
    # =========================================================================
    # ACTIVIST INVESTORS
    # =========================================================================
    {
        "name": "Pershing Square Capital Management",
        "slug": "pershing-square",
        "short_name": "Pershing Square",
        "description": (
            "Pershing Square is an activist hedge fund led by Bill Ackman, known for "
            "concentrated positions and public campaigns."
        ),
        "investor_type": InvestorType.HEDGE_FUND,
        "expected_update_frequency": DataGranularity.QUARTERLY,
        "typical_reporting_delay_days": 45,
        "data_confidence_score": 50,
        "aum_billions": "~$16B",
        "website_url": "https://pershingsquareholdings.com",
        "is_featured": True,
        "disclosure_sources": [
            {
                "source_type": DisclosureSourceType.SEC_13F,
                "source_name": "SEC Form 13F-HR",
                "is_primary": True,
                "data_granularity": DataGranularity.QUARTERLY,
                "reporting_delay_days": 45,
                "source_config": {
                    "cik": "0001336528",
                    "filer_name": "PERSHING SQUARE CAPITAL MANAGEMENT, L.P.",
                },
                "available_fields": ["shares", "value"],
                "known_limitations": [
                    "No exact trade dates",
                    "No execution prices",
                ],
            },
            {
                "source_type": DisclosureSourceType.SEC_13D_G,
                "source_name": "SEC Form 13D/13G",
                "is_primary": False,
                "data_granularity": DataGranularity.IRREGULAR,
                "reporting_delay_days": 10,
                "available_fields": ["stake_percentage", "intent"],
                "known_limitations": ["Only for >5% stakes"],
            },
        ],
        "strategy_notes": [
            {
                "snippet_id": "PS-001",
                "text": "We invest in a small number of large-cap, investment-grade companies.",
                "source_title": "Pershing Square Investment Approach",
                "source_url": "https://pershingsquareholdings.com",
                "topic": "concentration",
            },
        ],
    },
]


async def seed_investors():
    """Seed the database with diverse investor examples."""
    async with AsyncSessionLocal() as session:
        for investor_data in INVESTORS:
            # Check if investor exists
            result = await session.execute(
                select(Investor).where(Investor.slug == investor_data["slug"])
            )
            existing = result.scalar_one_or_none()
            
            if existing:
                print(f"Skipping existing investor: {investor_data['name']}")
                continue
            
            # Create investor
            investor = Investor(
                name=investor_data["name"],
                slug=investor_data["slug"],
                short_name=investor_data.get("short_name"),
                description=investor_data.get("description"),
                investor_type=investor_data["investor_type"],
                expected_update_frequency=investor_data.get("expected_update_frequency", DataGranularity.QUARTERLY),
                typical_reporting_delay_days=investor_data.get("typical_reporting_delay_days", 0),
                # Transparency fields
                source_reliability=investor_data.get("source_reliability", SourceReliabilityLevel.OFFICIAL_REGULATORY),
                data_granularity_level=investor_data.get("data_granularity_level", DataGranularityLevel.POSITION_LEVEL),
                aum_billions=investor_data.get("aum_billions"),
                website_url=investor_data.get("website_url"),
                is_featured=investor_data.get("is_featured", False),
                supported_features=investor_data.get("supported_features", [
                    SupportedFeature.HOLDINGS_DIFF.value,
                    SupportedFeature.AI_SUMMARY.value,
                ]),
                supported_alert_frequencies=investor_data.get("supported_alert_frequencies", [
                    AlertFrequency.WEEKLY_DIGEST.value,
                    AlertFrequency.ON_DISCLOSURE.value,
                ]),
            )
            
            # Compute transparency score
            update_investor_transparency(investor)
            session.add(investor)
            await session.flush()  # Get the ID
            
            # Create disclosure sources
            for source_data in investor_data.get("disclosure_sources", []):
                source = DisclosureSource(
                    investor_id=investor.id,
                    source_type=source_data["source_type"],
                    source_name=source_data["source_name"],
                    is_primary=source_data.get("is_primary", False),
                    data_granularity=source_data.get("data_granularity", DataGranularity.QUARTERLY),
                    reporting_delay_days=source_data.get("reporting_delay_days", 0),
                    source_config=source_data.get("source_config", {}),
                    available_fields=source_data.get("available_fields", []),
                    known_limitations=source_data.get("known_limitations", []),
                )
                session.add(source)
            
            # Create strategy notes
            for note_data in investor_data.get("strategy_notes", []):
                note = StrategyNote(
                    investor_id=investor.id,
                    snippet_id=note_data["snippet_id"],
                    text=note_data["text"],
                    source_title=note_data.get("source_title"),
                    source_url=note_data.get("source_url"),
                    topic=note_data.get("topic"),
                )
                session.add(note)
            
            print(f"Created investor: {investor.name} ({investor.investor_type.value})")
        
        await session.commit()
        print("\n✅ Seed data complete!")


async def main():
    """Main entry point."""
    print("🌱 Seeding HoldingsPulse database with diverse investor examples...\n")
    await seed_investors()


if __name__ == "__main__":
    asyncio.run(main())
