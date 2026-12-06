from pydantic import BaseModel, ConfigDict, Field


class Settings(BaseModel):
    model_config = ConfigDict(arbitrary_types_allowed=True, extra="ignore")

    database_url: str = Field(
        alias="DATABASE_URL",
        default="postgresql+psycopg://gpn:gpn@localhost:5432/gpn",
    )
    jwt_secret: str = Field(alias="JWT_SECRET", default="change-me-in-production")
    jwt_expires_minutes: int = Field(alias="JWT_EXPIRES_MINUTES", default=720)
    seed_demo: bool = Field(alias="SEED_DEMO", default=True)
    app_name: str = Field(alias="APP_NAME", default="Saúde Cidadã")
    cors_origins: str = Field(alias="CORS_ORIGINS", default="http://localhost:8080")


def load_from_env() -> Settings:
    from os import environ

    values: dict[str, str] = {}
    sentinel = object()

    for key, field_info in Settings.model_fields.items():
        field_alias = field_info.alias
        field_name = key if field_alias is None else field_alias
        value = environ.get(field_name, sentinel)
        if value != sentinel:
            values[field_name] = value

    return Settings(**values)
