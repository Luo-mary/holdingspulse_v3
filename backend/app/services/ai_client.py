"""
AI client wrapper for Gemini.

This module provides a unified interface for calling Gemini AI
with consistent error handling and response formatting.
"""
import json
import logging
from typing import Optional
import google.generativeai as genai
from app.config import settings


logger = logging.getLogger(__name__)


# Initialize Gemini client
if settings.gemini_api_key:
    genai.configure(api_key=settings.gemini_api_key)
    gemini_model = genai.GenerativeModel(
        model_name=settings.gemini_model,
        system_instruction=None,  # Set per-request for flexibility
        generation_config=genai.GenerationConfig(
            temperature=0.2,
            max_output_tokens=2000,
        ),
    )
else:
    gemini_model = None


def _strip_markdown_json(text: str) -> str:
    """Strip markdown code block wrapping from AI responses."""
    text = text.strip()
    if text.startswith("```json"):
        text = text[7:]
    elif text.startswith("```"):
        text = text[3:]
    if text.endswith("```"):
        text = text[:-3]
    return text.strip()


async def call_ai(prompt: str, system_prompt: Optional[str] = None) -> str:
    """
    Call Gemini AI with the given prompt.

    Args:
        prompt: The user prompt to send to the AI
        system_prompt: Optional system prompt (if not provided, no system prompt is used)

    Returns:
        The AI's response as a string

    Note:
        Uses Gemini 2.0 Flash - Google's latest model with enhanced reasoning
    """
    if not gemini_model:
        logger.warning("Gemini API not configured - returning mock response")
        return json.dumps({
            "headline": "Holdings Update Available",
            "what_changed": ["Position changes detected - API not configured for detailed analysis"],
            "top_buys": [],
            "top_sells": [],
            "observations": ["Data available for review"],
            "interpretation_notes": [],
            "limitations": "AI summary unavailable - API key not configured.",
            "disclaimer": "This is not investment advice.",
        })
    
    # Use Gemini - Google's latest model with enhanced reasoning
    if system_prompt:
        combined_prompt = f"{system_prompt}\n\n---\n\n{prompt}"
    else:
        combined_prompt = prompt
        
    response = await gemini_model.generate_content_async(
        combined_prompt,
        generation_config=genai.GenerationConfig(
            temperature=0.2,
            max_output_tokens=8000,
        ),
    )
    return _strip_markdown_json(response.text)


# Export public API
__all__ = ["call_ai", "gemini_model"]

