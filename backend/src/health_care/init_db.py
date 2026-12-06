"""Create the schema and, when enabled, seed the demo dataset.

Used by the `db-init` compose service. In this prototype the schema is created
with SQLAlchemy metadata; a production evolution would use Alembic migrations.
"""

from __future__ import annotations

from health_care.conf import load_from_env
from health_care.db import SessionLocal, create_all
from health_care.seed import seed


def main() -> None:
    create_all()
    settings = load_from_env()
    if settings.seed_demo:
        with SessionLocal() as session:
            print("Seed:", seed(session))
    else:
        print("Schema criado (seed desabilitado).")


if __name__ == "__main__":
    main()
