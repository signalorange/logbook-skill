#!/usr/bin/env python3
"""
LOGBOOK index generator.

Scans LOGBOOK/features/*.md (excluding INDEX.md and archive/),
parses frontmatter (status, branch), extracts the H1 title, groups
by status (active, draft, recently-shipped within 90 days, older-shipped,
abandoned), and writes LOGBOOK/features/INDEX.md.

No dependencies. Python 3.7+.

Usage:
    python3 scripts/logbook_index.py
    ./scripts/logbook_index.py        (after chmod +x)

Run from the repo root.
"""

from __future__ import annotations

import datetime as dt
import os
import pathlib
import re
import sys

VALID_STATUSES = {"draft", "active", "shipped", "abandoned"}
RECENT_SHIPPED_DAYS = 90


def find_features_dir() -> pathlib.Path:
    cwd = pathlib.Path.cwd()
    candidate = cwd / "LOGBOOK" / "features"
    if not candidate.is_dir():
        sys.stderr.write(
            f"error: {candidate} not found. Run from the repo root with LOGBOOK/ at top level.\n"
        )
        sys.exit(2)
    return candidate


def parse_frontmatter(text: str) -> tuple[dict, str]:
    """Return (frontmatter_dict, rest_of_file)."""
    if not text.startswith("---"):
        return {}, text
    end = text.find("\n---", 3)
    if end == -1:
        return {}, text
    fm_block = text[3:end].strip()
    rest = text[end + 4:].lstrip("\n")
    fm = {}
    for line in fm_block.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        fm[key.strip()] = value.strip()
    return fm, rest


def extract_title(body: str, fallback: str) -> str:
    for line in body.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    return fallback


def latest_decision_date(body: str) -> dt.date | None:
    """Find the latest YYYY-MM-DD heading inside ## Decisions, if any."""
    decisions_re = re.compile(r"^## Decisions\s*$", re.MULTILINE)
    m = decisions_re.search(body)
    if not m:
        return None
    tail = body[m.end():]
    next_section = re.search(r"^## ", tail, re.MULTILINE)
    if next_section:
        tail = tail[: next_section.start()]
    dates = re.findall(r"^### (\d{4})-(\d{2})-(\d{2})\s*$", tail, re.MULTILINE)
    if not dates:
        return None
    parsed = []
    for y, m_, d in dates:
        try:
            parsed.append(dt.date(int(y), int(m_), int(d)))
        except ValueError:
            continue
    return max(parsed) if parsed else None


def collect_features(features_dir: pathlib.Path) -> list[dict]:
    rows = []
    for path in sorted(features_dir.iterdir()):
        if path.is_dir():
            continue
        if path.name == "INDEX.md":
            continue
        if not path.name.startswith("feat-") or path.suffix != ".md":
            continue
        text = path.read_text(encoding="utf-8")
        fm, body = parse_frontmatter(text)
        status = fm.get("status", "draft").lower()
        if status not in VALID_STATUSES:
            sys.stderr.write(
                f"warning: {path.name} has unknown status '{status}', treating as draft\n"
            )
            status = "draft"
        branch = fm.get("branch", path.stem)
        title = extract_title(body, fallback=path.stem)
        mtime = dt.date.fromtimestamp(path.stat().st_mtime)
        last_decision = latest_decision_date(body)
        last_touched = max(filter(None, [mtime, last_decision])) if last_decision else mtime
        rows.append(
            {
                "filename": path.name,
                "title": title,
                "branch": branch,
                "status": status,
                "last_touched": last_touched,
            }
        )
    return rows


def render_table(rows: list[dict]) -> str:
    if not rows:
        return "_None._\n"
    lines = ["| Feature | Branch | Last touched |", "|---|---|---|"]
    for r in sorted(rows, key=lambda x: x["last_touched"], reverse=True):
        lines.append(
            f"| [{r['title']}]({r['filename']}) | `{r['branch']}` | {r['last_touched'].isoformat()} |"
        )
    return "\n".join(lines) + "\n"


def main() -> int:
    features_dir = find_features_dir()
    rows = collect_features(features_dir)
    today = dt.date.today()
    cutoff = today - dt.timedelta(days=RECENT_SHIPPED_DAYS)

    active = [r for r in rows if r["status"] == "active"]
    draft = [r for r in rows if r["status"] == "draft"]
    shipped_recent = [
        r for r in rows if r["status"] == "shipped" and r["last_touched"] >= cutoff
    ]
    shipped_older = [
        r for r in rows if r["status"] == "shipped" and r["last_touched"] < cutoff
    ]
    abandoned = [r for r in rows if r["status"] == "abandoned"]

    parts = [
        "# Feature index",
        "",
        f"_Generated: {today.isoformat()} by `scripts/logbook_index.py`_",
        "",
        "## Active",
        "",
        render_table(active),
        "## Draft",
        "",
        render_table(draft),
        f"## Recently shipped (last {RECENT_SHIPPED_DAYS} days)",
        "",
        render_table(shipped_recent),
        "## Older shipped",
        "",
    ]
    if shipped_older:
        parts.append(render_table(shipped_older))
        parts.append(
            "Older shipped features are also listed above and may be archived "
            f"manually with `archive-feature.md` once mtime exceeds {RECENT_SHIPPED_DAYS} days.\n"
        )
    else:
        parts.append("See [`archive/`](archive/) for features shipped more than "
                     f"{RECENT_SHIPPED_DAYS} days ago.\n")
    parts.extend(["## Abandoned", "", render_table(abandoned)])

    output = "\n".join(parts)
    out_path = features_dir / "INDEX.md"
    out_path.write_text(output, encoding="utf-8")
    print(f"wrote {out_path} ({len(rows)} features)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
