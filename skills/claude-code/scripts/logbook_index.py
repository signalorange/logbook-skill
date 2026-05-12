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
    """Scan features/ and features/archive/. Active-section rows come from
    features/; archive rows are included so lineage rendering can resolve
    parents that have been moved into archive/.
    """
    rows = []
    archive_dir = features_dir / "archive"

    def scan(directory: pathlib.Path, archived: bool):
        if not directory.is_dir():
            return
        for path in sorted(directory.iterdir()):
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
            parent = fm.get("parent", "") or ""
            slug = path.stem.removeprefix("feat-") if path.stem.startswith("feat-") else path.stem
            if parent and parent == f"feat-{slug}":
                sys.stderr.write(f"warning: {path.name} parent is self; ignoring\n")
                parent = ""
            title = extract_title(body, fallback=path.stem)
            mtime = dt.date.fromtimestamp(path.stat().st_mtime)
            last_decision = latest_decision_date(body)
            last_touched = max(filter(None, [mtime, last_decision])) if last_decision else mtime
            link_path = f"archive/{path.name}" if archived else path.name
            rows.append(
                {
                    "filename": path.name,
                    "slug": f"feat-{slug}",
                    "title": title,
                    "branch": branch,
                    "status": status,
                    "parent": parent,
                    "archived": archived,
                    "link": link_path,
                    "last_touched": last_touched,
                }
            )

    scan(features_dir, archived=False)
    scan(archive_dir, archived=True)
    return rows


def render_table(rows: list[dict]) -> str:
    if not rows:
        return "_None._\n"
    lines = ["| Feature | Branch | Last touched |", "|---|---|---|"]
    for r in sorted(rows, key=lambda x: x["last_touched"], reverse=True):
        lines.append(
            f"| [{r['title']}]({r['link']}) | `{r['branch']}` | {r['last_touched'].isoformat()} |"
        )
    return "\n".join(lines) + "\n"


def render_lineage(rows: list[dict]) -> str:
    """Spec v0.4 §11.2: render a tree per root for features with a parent."""
    if not any(r["parent"] for r in rows):
        return ""

    by_slug = {r["slug"]: r for r in rows}
    children_by_parent: dict[str, list[dict]] = {}
    for r in rows:
        if r["parent"]:
            children_by_parent.setdefault(r["parent"], []).append(r)

    for parent_slug in list(children_by_parent.keys()):
        if parent_slug not in by_slug:
            sys.stderr.write(
                f"warning: parent '{parent_slug}' referenced but no feature file found; treating descendants as roots\n"
            )

    # A node is a root if it has no parent OR its parent is missing from scope.
    # Only render a root if it has at least one descendant.
    roots: list[dict] = []
    for r in rows:
        if r["parent"] and r["parent"] in by_slug:
            continue  # not a root
        if r["slug"] in children_by_parent:
            roots.append(r)
    # Orphans (have a parent that does not resolve) are still rendered, rooted on themselves.
    for r in rows:
        if r["parent"] and r["parent"] not in by_slug and r["slug"] in children_by_parent:
            if r not in roots:
                roots.append(r)
    # Children of missing parents that themselves have no descendants: still surface so the
    # broken link is visible.
    for r in rows:
        if r["parent"] and r["parent"] not in by_slug and r["slug"] not in children_by_parent:
            if r not in roots:
                roots.append(r)

    if not roots:
        return ""

    def render_node(node: dict, depth: int) -> list[str]:
        indent = "  " * depth
        line = f"{indent}- [{node['title']}]({node['link']}) ({node['status']})"
        if node["parent"] and node["parent"] not in by_slug:
            line += f" · parent `{node['parent']}` not found in scope"
        lines = [line]
        kids = sorted(children_by_parent.get(node["slug"], []), key=lambda x: x["title"])
        for kid in kids:
            lines.extend(render_node(kid, depth + 1))
        return lines

    out = ["## Lineage", ""]
    for root in sorted(roots, key=lambda r: r["title"]):
        out.extend(render_node(root, 0))
    return "\n".join(out) + "\n"


def main() -> int:
    features_dir = find_features_dir()
    rows = collect_features(features_dir)
    today = dt.date.today()
    cutoff = today - dt.timedelta(days=RECENT_SHIPPED_DAYS)

    # Per-status tables: §11.1 excludes archived files.
    live = [r for r in rows if not r["archived"]]
    active = [r for r in live if r["status"] == "active"]
    draft = [r for r in live if r["status"] == "draft"]
    shipped_recent = [
        r for r in live if r["status"] == "shipped" and r["last_touched"] >= cutoff
    ]
    shipped_older = [
        r for r in live if r["status"] == "shipped" and r["last_touched"] < cutoff
    ]
    abandoned = [r for r in live if r["status"] == "abandoned"]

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

    lineage = render_lineage(rows)
    if lineage:
        parts.append(lineage)

    output = "\n".join(parts)
    out_path = features_dir / "INDEX.md"
    out_path.write_text(output, encoding="utf-8")
    print(f"wrote {out_path} ({len(live)} features)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
