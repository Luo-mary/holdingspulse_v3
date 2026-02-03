"""
Enhanced configuration management with YAML support for multiple environments.

This module loads configuration from:
1. YAML files (config/{environment}.yaml, config/ai.yaml)
2. Environment variables (override YAML values)
3. GCP Secret Manager (for production secrets)

Environment is determined by APP_ENV environment variable:
- local (default)
- test
- production
"""
import os
import yaml
from pathlib import Path
from typing import Any, Dict, Optional
from functools import lru_cache
from pydantic import BaseModel, Field
from pydantic_settings import BaseSettings


# Get environment
APP_ENV = os.getenv("APP_ENV", "local")
CONFIG_DIR = Path(__file__).parent.parent / "config"


def load_yaml_config(filename: str) -> Dict[str, Any]:
    """Load YAML configuration file."""
    config_path = CONFIG_DIR / filename
    if not config_path.exists():
        return {}
    
    with open(config_path, 'r') as f:
        return yaml.safe_load(f) or {}


def get_nested_value(data: dict, path: str, default: Any = None) -> Any:
    """Get nested dictionary value using dot notation (e.g., 'database.host')."""
    keys = path.split('.')
    value = data
    for key in keys:
        if isinstance(value, dict):
            value = value.get(key)
        else:
            return default
        if value is None:
            return default
    return value


# Load environment-specific and AI configs
env_config = load_yaml_config(f"{APP_ENV}.yaml")
ai_config = load_yaml_config("ai.yaml")


class DatabaseConfig(BaseModel):
    """Database configuration."""
    host: str = Field(default="localhost")
    port: int = Field(default=5432)
    name: str = Field(default="holdingspulse")
    user: str = Field(default="postgres")
    password: str = Field(default="postgres")
    pool_size: int = Field(default=5)
    max_overflow: int = Field(default=10)
    echo_sql: bool = Field(default=False)
    
    @property
    def url(self) -> str:
        """Build database URL."""
        return f"postgresql://{self.user}:{self.password}@{self.host}:{self.port}/{self.name}"


class RedisConfig(BaseModel):
    """Redis configuration."""
    host: str = Field(default="localhost")
    port: int = Field(default=6379)
    db: int = Field(default=0)
    password: Optional[str] = None
    max_connections: int = Field(default=10)
    ssl: bool = Field(default=False)
    
    @property
    def url(self) -> str:
        """Build Redis URL."""
        auth = f":{self.password}@" if self.password else ""
        protocol = "rediss" if self.ssl else "redis"
        return f"{protocol}://{auth}{self.host}:{self.port}/{self.db}"


class AIConfig(BaseModel):
    """AI provider configuration."""
    provider: str = Field(default="gemini")
    default_model: str = Field(default="gemini-2.0-flash")
    
    # Gemini
    gemini_model: str = Field(default="gemini-2.0-flash")
    gemini_temperature: float = Field(default=0.2)
    gemini_max_tokens: int = Field(default=2000)
    
    # OpenAI
    openai_model: str = Field(default="gpt-4-turbo-preview")
    openai_temperature: float = Field(default=0.2)
    openai_max_tokens: int = Field(default=2000)
    
    # Anthropic
    anthropic_model: str = Field(default="claude-3-sonnet-20240229")
    anthropic_temperature: float = Field(default=0.2)
    anthropic_max_tokens: int = Field(default=2000)
    
    # Features
    multimodal_analysis: bool = Field(default=True)
    reasoning_engine: bool = Field(default=True)
    evidence_tracking: bool = Field(default=True)
    
    # Rate limits
    rate_limit_per_minute: int = Field(default=60)
    max_concurrent_requests: int = Field(default=10)


class Settings(BaseSettings):
    """Application settings with YAML and environment variable support."""
    
    # Environment
    environment: str = Field(default=APP_ENV)
    
    # App
    app_name: str = Field(default=get_nested_value(env_config, "app.name", "HoldingsPulse"))
    app_url: str = Field(default=get_nested_value(env_config, "urls.app_url", "http://localhost:3000"))
    api_url: str = Field(default=get_nested_value(env_config, "urls.api_url", "http://localhost:8000"))
    debug: bool = Field(default=get_nested_value(env_config, "app.debug", False))
    log_level: str = Field(default=get_nested_value(env_config, "app.log_level", "INFO"))
    
    # Database (can be overridden by DATABASE_URL env var)
    database_url: Optional[str] = None
    
    # Redis (can be overridden by REDIS_URL env var)
    redis_url: Optional[str] = None
    
    # JWT Auth
    jwt_secret_key: str = Field(default="your-super-secret-key-change-in-production")
    jwt_algorithm: str = Field(default=get_nested_value(env_config, "jwt.algorithm", "HS256"))
    access_token_expire_minutes: int = Field(
        default=get_nested_value(env_config, "jwt.access_token_expire_minutes", 30)
    )
    refresh_token_expire_days: int = Field(
        default=get_nested_value(env_config, "jwt.refresh_token_expire_days", 7)
    )
    
    # External API Keys (loaded from environment)
    openai_api_key: Optional[str] = None
    anthropic_api_key: Optional[str] = None
    gemini_api_key: Optional[str] = None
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
    from_email: str = Field(
        default=get_nested_value(env_config, "email.from_email", "noreply@holdingspulse.com")
    )
    
    # Rate Limits
    rate_limit_requests_per_minute: int = Field(
        default=get_nested_value(env_config, "rate_limit.requests_per_minute", 60)
    )
    
    # AI Settings
    ai_provider: str = Field(default=get_nested_value(ai_config, "provider", "gemini"))
    ai_model: str = Field(default=get_nested_value(ai_config, "default_model", "gemini-2.0-flash"))
    gemini_model: str = Field(
        default=get_nested_value(ai_config, "gemini.model", "gemini-2.0-flash")
    )
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False
    
    @property
    def db(self) -> DatabaseConfig:
        """Get database configuration."""
        if self.database_url:
            # Parse DATABASE_URL if provided
            # For now, return default config
            pass
        
        return DatabaseConfig(
            host=get_nested_value(env_config, "database.host", "localhost"),
            port=get_nested_value(env_config, "database.port", 5432),
            name=get_nested_value(env_config, "database.name", "holdingspulse"),
            user=get_nested_value(env_config, "database.user", "postgres"),
            password=os.getenv("DATABASE_PASSWORD") or get_nested_value(env_config, "database.password", "postgres"),
            pool_size=get_nested_value(env_config, "database.pool_size", 5),
            max_overflow=get_nested_value(env_config, "database.max_overflow", 10),
            echo_sql=get_nested_value(env_config, "database.echo_sql", False),
        )
    
    @property
    def redis(self) -> RedisConfig:
        """Get Redis configuration."""
        if self.redis_url:
            # Parse REDIS_URL if provided
            pass
        
        return RedisConfig(
            host=get_nested_value(env_config, "redis.host", "localhost"),
            port=get_nested_value(env_config, "redis.port", 6379),
            db=get_nested_value(env_config, "redis.db", 0),
            password=os.getenv("REDIS_PASSWORD") or get_nested_value(env_config, "redis.password"),
            max_connections=get_nested_value(env_config, "redis.max_connections", 10),
            ssl=get_nested_value(env_config, "redis.ssl", False),
        )
    
    @property
    def ai(self) -> AIConfig:
        """Get AI configuration."""
        return AIConfig(
            provider=get_nested_value(ai_config, "provider", "gemini"),
            default_model=get_nested_value(ai_config, "default_model", "gemini-2.0-flash"),
            gemini_model=get_nested_value(ai_config, "gemini.model", "gemini-2.0-flash"),
            gemini_temperature=get_nested_value(ai_config, "gemini.temperature", 0.2),
            gemini_max_tokens=get_nested_value(ai_config, "gemini.max_output_tokens", 2000),
            openai_model=get_nested_value(ai_config, "openai.model", "gpt-4-turbo-preview"),
            openai_temperature=get_nested_value(ai_config, "openai.temperature", 0.2),
            openai_max_tokens=get_nested_value(ai_config, "openai.max_tokens", 2000),
            anthropic_model=get_nested_value(ai_config, "anthropic.model", "claude-3-sonnet-20240229"),
            anthropic_temperature=get_nested_value(ai_config, "anthropic.temperature", 0.2),
            anthropic_max_tokens=get_nested_value(ai_config, "anthropic.max_tokens", 2000),
            multimodal_analysis=get_nested_value(ai_config, "features.multimodal_analysis", True),
            reasoning_engine=get_nested_value(ai_config, "features.reasoning_engine", True),
            evidence_tracking=get_nested_value(ai_config, "features.evidence_tracking", True),
            rate_limit_per_minute=get_nested_value(ai_config, "rate_limits.requests_per_minute", 60),
            max_concurrent_requests=get_nested_value(ai_config, "rate_limits.max_concurrent_requests", 10),
        )


@lru_cache()
def get_settings() -> Settings:
    """Get cached settings instance."""
    return Settings()


settings = get_settings()
