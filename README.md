# fake-commit-history

Enterprise-grade daily commit infrastructure.

- 14 years.
- Zero days off.
- Every commit at exactly 03:14:15. Consistency is a soft skill.

Ask me about work-life balance.

## Retroactive perfect attendance

With Python 3.7+ installed, run `./backfill.py --dry-run` to check your
attendance, then `./backfill.py` to make up the missing days.

Each missing date in `PROGRESS.md` from 2012-01-01 through today gets one
local commit at 03:14:15 local time. Use `--end YYYY-MM-DD` to stop earlier.
Existing commits stay put. Run it again anytime you accidentally take a weekend.
