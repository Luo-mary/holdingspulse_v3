"""
AI client wrapper for multiple providers.

This module provides a unified interface for calling different AI providers
(Gemini, OpenAI, Anthropic) with consistent error handling and response formatting.
"""
import json
import logging
from typing import Optional
import openai
from anthropic import Anthropic
import google.generativeai as genai
from app.config import settings


logger = logging.getLogger(__name__)


# Initialize AI clients based on configuration
if settings.openai_api_key:
    openai_client = openai.AsyncOpenAI(api_key=settings.openai_api_key)
else:
    openai_client = None

if settings.anthropic_api_key:
    anthropic_client = Anthropic(api_key=settings.anthropic_api_key)
else:
    anthropic_client = None

# Initialize Gemini 3 client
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
    Call the configured AI provider with the given prompt.

    Args:
        prompt: The user prompt to send to the AI
        system_prompt: Optional system prompt (if not provided, no system prompt is used)

    Returns:
        The AI's response as a string

    Supports:
        - Gemini 3 (primary) - Google's latest model with enhanced reasoning
        - OpenAI GPT-4 (fallback)
        - Anthropic Claude (fallback)

    Note:
        Gemini 3 is the default for the Gemini 3 Hackathon submission.
    """
    if settings.ai_provider == "gemini" and gemini_model:
        # Use Gemini 3 - Google's latest model with enhanced reasoning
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

    elif settings.ai_provider == "openai" and openai_client:
        messages = []
        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})
        messages.append({"role": "user", "content": prompt})
        
        response = await openai_client.chat.completions.create(
            model=settings.ai_model,
            messages=messages,
            temperature=0.2,
            max_tokens=2000,
        )
        return response.choices[0].message.content

    elif settings.ai_provider == "anthropic" and anthropic_client:
        kwargs = {"max_tokens": 2000, "messages": [{"role": "user", "content": prompt}]}
        if system_prompt:
            kwargs["system"] = system_prompt
            
        response = anthropic_client.messages.create(
            model="claude-3-sonnet-20240229",
            **kwargs,
        )
        return response.content[0].text

    else:
        logger.warning("No AI API configured - returning mock response")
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


# Export public API
__all__ = ["call_ai", "gemini_model", "openai_client", "anthropic_client"]
