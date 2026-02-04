"""Database configuration and session management."""
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine, async_sessionmaker
from sqlalchemy.orm import declarative_base

from app.config import settings

# Build database URL from configuration
db_config = settings.db
if settings.database_url:
    # Use DATABASE_URL environment variable if provided (for Docker override)
    database_url = settings.database_url.replace(
        "postgresql://", "postgresql+asyncpg://"
    )
else:
    # Build from YAML configuration
    database_url = (
        f"postgresql+asyncpg://{db_config.user}:{db_config.password}"
        f"@{db_config.host}:{db_config.port}/{db_config.name}"
    )

engine = create_async_engine(
    database_url,
    echo=db_config.echo_sql,
    pool_pre_ping=True,
    pool_size=db_config.pool_size,
    max_overflow=db_config.max_overflow,
)

AsyncSessionLocal = async_sessionmaker(
    engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autocommit=False,
    autoflush=False,
)

Base = declarative_base()


async def get_db() -> AsyncSession:
    """Dependency to get database session."""
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
        finally:
            await session.close()
