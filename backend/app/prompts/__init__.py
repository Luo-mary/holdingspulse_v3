"""Prompt management utilities."""
import os
from pathlib import Path
from typing import Dict

PROMPTS_DIR = Path(__file__).parent


def load_prompt(filename: str) -> str:
    """Load a prompt from a file.
    
    Args:
        filename: Name of the prompt file (e.g., 'equity_research_system.txt')
        
    Returns:
        The prompt content as a string
        
    Raises:
        FileNotFoundError: If the prompt file doesn't exist
    """
    prompt_path = PROMPTS_DIR / filename
    if not prompt_path.exists():
        raise FileNotFoundError(f"Prompt file not found: {prompt_path}")
    
    with open(prompt_path, 'r', encoding='utf-8') as f:
        return f.read().strip()


def load_prompts(*filenames: str) -> Dict[str, str]:
    """Load multiple prompts at once.
    
    Args:
        *filenames: Names of prompt files to load
        
    Returns:
        Dictionary mapping filename (without extension) to prompt content
    """
    prompts = {}
    for filename in filenames:
        key = Path(filename).stem  # Remove extension
        prompts[key] = load_prompt(filename)
    return prompts
