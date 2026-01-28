"""Application configuration settings."""
from functools import lru_cache
from typing import Optional
from pydantic_settings import BaseSettings
import os
class Settings(BaseSettings):
    """Application settings loaded from environment variables."""
    
    # App
    app_name: str = "HoldingsPulse"
    app_url: str = "http://localhost:3000"
    api_url: str = "http://localhost:8000"
    debug: bool = False
    
    # Database
    database_url: str = "postgresql://postgres:postgres@localhost:5432/holdingspulse"
    
    # Redis
    redis_url: str = "redis://localhost:6379/0"
    
    # JWT Auth
    jwt_secret_key: str = "your-super-secret-key-change-in-production"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 7
    
    # External APIs
    openai_api_key: Optional[str] = None
    anthropic_api_key: Optional[str] = None
    alpha_vantage_api_key: Optional[str] = None
    polygon_api_key: Optional[str] = None
    finnhub_api_key: Optional[str] = None
    
    # Stripe
    stripe_secret_key: Optional[str] = None
    stripe_webhook_secret: Optional[str] = None
    stripe_price_id_pro_monthly: Optional[str] = None
    stripe_price_id_pro_yearly: Optional[str] = None
    
    # SendGrid
    sendgrid_api_key: Optional[str] = None
    from_email: str = "noreply@holdingspulse.com"
    
    # Rate Limits
    rate_limit_requests_per_minute: int = 60
    
    # AI Settings
    ai_provider: str = "gemini"  # gemini, openai, or anthropic
    ai_model: str = "gemini-2.0-flash"  # Default Gemini 3 model
    gemini_model: str = "gemini-2.0-flash"  # Gemini 3 model for multimodal
    GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY")
    GEMINI_MODEL_NAME: str = "gemini-3-flash-preview"
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False


@lru_cache()
def get_settings() -> Settings:
    """Get cached settings instance."""
    return Settings()


settings = get_settings()
