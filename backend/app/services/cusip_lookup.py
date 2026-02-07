"""
CUSIP to Ticker lookup service.

13F filings use CUSIPs as identifiers, but we need tickers for:
- User-friendly display
- AI reasoning (Gemini can better analyze tickers like "KHC" vs CUSIPs like "500754106")
- Price data lookups

This module provides lookup functionality using multiple sources:
1. Local cache (fast)
2. OpenFIGI API (free, authoritative)
3. Fallback heuristics
"""

import asyncio
import logging
import httpx
from functools import lru_cache
from typing import Optional

logger = logging.getLogger(__name__)

# Well-known CUSIP to Ticker mappings for popular stocks
# This serves as a fast local cache for common holdings
KNOWN_CUSIP_MAPPINGS = {
    # Tech Giants
    "594918104": "MSFT",    # Microsoft
    "037833100": "AAPL",    # Apple
    "02079K305": "GOOG",    # Alphabet Class C
    "02079K107": "GOOGL",   # Alphabet Class A
    "023135106": "AMZN",    # Amazon
    "30303M102": "META",    # Meta Platforms
    "67066G104": "NVDA",    # NVIDIA
    "88160R101": "TSLA",    # Tesla

    # Berkshire's top holdings
    "500754106": "KHC",     # Kraft Heinz
    "674599105": "OXY",     # Occidental Petroleum
    "172967424": "C",       # Citigroup
    "060505104": "BAC",     # Bank of America
    "20825C104": "KO",      # Coca-Cola
    "035420103": "AXP",     # American Express
    "166764100": "CVX",     # Chevron
    "459200101": "IBM",     # IBM
    "571748102": "MA",      # Mastercard
    "92343V104": "VZ",      # Verizon
    "G5480U104": "LLY",     # Eli Lilly (foreign CUSIP)

    # Financial
    "46625H100": "JPM",     # JPMorgan Chase
    "38141G104": "GS",      # Goldman Sachs
    "949746101": "WFC",     # Wells Fargo
    "084670702": "BRK.B",   # Berkshire Hathaway B
    "084670108": "BRK.A",   # Berkshire Hathaway A

    # Healthcare
    "478160104": "JNJ",     # Johnson & Johnson
    "58933Y105": "MRK",     # Merck
    "718172109": "PFE",     # Pfizer
    "002824100": "ABBV",    # AbbVie
    "91324P102": "UNH",     # UnitedHealth

    # Consumer
    "742718109": "PG",      # Procter & Gamble
    "931142103": "WMT",     # Walmart
    "254687106": "DIS",     # Disney
    "532457108": "LMT",     # Lockheed Martin

    # Insurance (Berkshire holdings)
    "H1467J104": "CB",      # Chubb Limited
    "00206R102": "T",       # AT&T

    # Energy
    "30231G102": "XOM",     # Exxon Mobil
    "345370860": "F",       # Ford
    "369604103": "GE",      # General Electric
}

# Reverse mapping: Ticker -> CUSIP (built from KNOWN_CUSIP_MAPPINGS)
KNOWN_TICKER_TO_CUSIP = {v: k for k, v in KNOWN_CUSIP_MAPPINGS.items()}


def get_cusip_from_ticker(ticker: str) -> Optional[str]:
    """
    Reverse lookup: Get CUSIP from ticker symbol.

    This is useful when the frontend sends a resolved ticker (like "KHC")
    but the database stores the original CUSIP (like "500754106").

    Args:
        ticker: The ticker symbol

    Returns:
        CUSIP if found in the known mappings, None otherwise
    """
    if not ticker:
        return None
    return KNOWN_TICKER_TO_CUSIP.get(ticker.upper())


async def lookup_ticker_from_cusip(cusip: str, company_name: Optional[str] = None) -> Optional[str]:
    """
    Look up ticker symbol from CUSIP.

    Args:
        cusip: The CUSIP identifier (9 characters)
        company_name: Optional company name for fallback matching

    Returns:
        Ticker symbol if found, None otherwise
    """
    if not cusip:
        return None

    # Clean CUSIP (remove any spaces/dashes)
    cusip = cusip.strip().replace("-", "").replace(" ", "").upper()

    # 1. Check local cache first (fast)
    if cusip in KNOWN_CUSIP_MAPPINGS:
        return KNOWN_CUSIP_MAPPINGS[cusip]

    # 2. Try OpenFIGI API
    ticker = await _lookup_openfigi(cusip)
    if ticker:
        # Cache for future lookups
        KNOWN_CUSIP_MAPPINGS[cusip] = ticker
        return ticker

    # 3. Fallback: try to extract from company name
    if company_name:
        ticker = _guess_ticker_from_name(company_name)
        if ticker:
            return ticker

    return None


async def _lookup_openfigi(cusip: str) -> Optional[str]:
    """
    Query OpenFIGI API for CUSIP to ticker mapping.

    OpenFIGI is free and provides authoritative security identifiers.
    Rate limit: 25 requests per minute for unauthenticated.
    """
    try:
        url = "https://api.openfigi.com/v3/mapping"
        payload = [{"idType": "ID_CUSIP", "idValue": cusip}]

        async with httpx.AsyncClient() as client:
            response = await client.post(
                url,
                json=payload,
                headers={"Content-Type": "application/json"},
                timeout=10.0,
            )

            if response.status_code == 200:
                data = response.json()
                if data and len(data) > 0 and "data" in data[0]:
                    for item in data[0]["data"]:
                        ticker = item.get("ticker")
                        if ticker:
                            logger.info(f"OpenFIGI resolved {cusip} -> {ticker}")
                            return ticker

    except Exception as e:
        logger.warning(f"OpenFIGI lookup failed for {cusip}: {e}")

    return None


def _guess_ticker_from_name(company_name: str) -> Optional[str]:
    """
    Attempt to guess ticker from company name.

    This is a last resort fallback - not always accurate.
    """
    if not company_name:
        return None

    name_upper = company_name.upper()

    # Common mappings based on company name
    name_mappings = {
        "KRAFT HEINZ": "KHC",
        "OCCIDENTAL PETE": "OXY",
        "OCCIDENTAL PETROLEUM": "OXY",
        "CHUBB": "CB",
        "BANK OF AMERICA": "BAC",
        "COCA-COLA": "KO",
        "COCA COLA": "KO",
        "AMERICAN EXPRESS": "AXP",
        "APPLE": "AAPL",
        "MICROSOFT": "MSFT",
        "AMAZON": "AMZN",
        "ALPHABET": "GOOGL",
        "GOOGLE": "GOOGL",
        "META PLATFORMS": "META",
        "FACEBOOK": "META",
        "NVIDIA": "NVDA",
        "TESLA": "TSLA",
        "BERKSHIRE": "BRK.B",
        "JPMORGAN": "JPM",
        "WELLS FARGO": "WFC",
        "CHEVRON": "CVX",
        "EXXON": "XOM",
    }

    for pattern, ticker in name_mappings.items():
        if pattern in name_upper:
            return ticker

    return None


async def enrich_holdings_with_tickers(holdings: list[dict]) -> list[dict]:
    """
    Enrich a list of holdings with ticker symbols from CUSIPs.

    Args:
        holdings: List of holding dicts with 'cusip', 'ticker', and 'company_name' keys

    Returns:
        Same list with 'ticker' fields populated where possible
    """
    tasks = []
    for holding in holdings:
        cusip = holding.get("cusip") or ""
        current_ticker = holding.get("ticker") or ""
        company_name = holding.get("company_name") or ""

        # Skip if already has a valid ticker (not a share class description)
        if current_ticker and len(current_ticker) <= 5 and current_ticker.isalpha():
            continue

        # Look up ticker from CUSIP
        tasks.append(lookup_ticker_from_cusip(cusip, company_name))

    if tasks:
        results = await asyncio.gather(*tasks, return_exceptions=True)

        result_idx = 0
        for holding in holdings:
            current_ticker = holding.get("ticker") or ""

            # Skip if already has a valid ticker
            if current_ticker and len(current_ticker) <= 5 and current_ticker.isalpha():
                continue

            if result_idx < len(results) and not isinstance(results[result_idx], Exception):
                new_ticker = results[result_idx]
                if new_ticker:
                    holding["ticker"] = new_ticker
            result_idx += 1

    return holdings


def get_ticker_from_cusip_sync(cusip: str) -> Optional[str]:
    """
    Synchronous version that only checks local cache.
    Use for display purposes when async isn't available.
    """
    if not cusip:
        return None
    cusip = cusip.strip().replace("-", "").replace(" ", "").upper()
    return KNOWN_CUSIP_MAPPINGS.get(cusip)
