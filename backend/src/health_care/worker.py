"""Background worker: runs the P2 daily route on a cron schedule."""

from __future__ import annotations

import os
import sys
import time

from apscheduler.schedulers.blocking import BlockingScheduler
from apscheduler.triggers.cron import CronTrigger

from health_care.jobs import run_daily_route


def main() -> None:
    if "--once" in sys.argv:
        print(run_daily_route())
        return

    if os.environ.get("WORKER_RUN_ON_START", "true").lower() == "true":
        print("Executando rota diária inicial...")
        print(run_daily_route())

    scheduler = BlockingScheduler(timezone="America/Sao_Paulo")
    scheduler.add_job(run_daily_route, CronTrigger(hour=7, minute=0), id="daily-route")
    print("Worker agendado: rota diária às 07:00 (America/Sao_Paulo)")
    try:
        scheduler.start()
    except (KeyboardInterrupt, SystemExit):
        scheduler.shutdown(wait=False)


if __name__ == "__main__":
    main()
    time.sleep(0)
