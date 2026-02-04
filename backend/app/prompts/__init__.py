"""
Prompt loading utilities for AI services.

This module provides functions to load prompts from external text files,
making them easier to manage, version, and edit without modifying code.
"""
from pathlib import Path
from typing import Dict


# Get the prompts directory path
PROMPTS_DIR = Path(__file__).parent


def load_prompt(filename: str) -> str:
    """
    Load a prompt from a text file.
    
    Args:
        filename: Name of the prompt file (e.g., "ai_system_prompt.txt")
    
    Returns:
        The prompt content as a string
    
    Raises:
        FileNotFoundError: If the prompt file doesn't exist
    """
    prompt_path = PROMPTS_DIR / filename
    
    if not prompt_path.exists():
        raise FileNotFoundError(
            f"Prompt file not found: {filename}\n"
            f"Expected location: {prompt_path}\n"
            f"Available prompts: {list_available_prompts()}"
        )
    
    with open(prompt_path, 'r', encoding='utf-8') as f:
        return f.read()


def load_prompts(*filenames: str) -> Dict[str, str]:
    """
    Load multiple prompts from text files.
    
    Args:
        *filenames: Names of prompt files to load
    
    Returns:
        Dictionary mapping filenames to their content
    
    Example:
        prompts = load_prompts("system.txt", "user_template.txt")
        system_prompt = prompts["system.txt"]
    """
    return {filename: load_prompt(filename) for filename in filenames}


def list_available_prompts() -> list[str]:
    """
    List all available prompt files in the prompts directory.
    
    Returns:
        List of prompt filenames
    """
    return [f.name for f in PROMPTS_DIR.glob("*.txt")]


# Export public API
__all__ = ["load_prompt", "load_prompts", "list_available_prompts"]
