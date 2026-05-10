#!/usr/bin/env bash
# LOGBOOK index generator (bash + awk).
#
# Scans LOGBOOK/features/feat-*.md (excluding INDEX.md and archive/),
# parses frontmatter (status, branch), extracts the H1 title, groups by
# status, and writes LOGBOOK/features/INDEX.md.
#
# Run from the repo root:
#   ./scripts/logbook_index.sh
#   bash scripts/logbook_index.sh

set -euo pipefail

FEATURES_DIR="LOGBOOK/features"
OUT="$FEATURES_DIR/INDEX.md"
RECENT_DAYS=90

if [ ! -d "$FEATURES_DIR" ]; then
  echo "error: $FEATURES_DIR not found. Run from the repo root." >&2
  exit 2
fi

today_epoch=$(date +%s)
cutoff_epoch=$((today_epoch - RECENT_DAYS * 86400))
today_iso=$(date +%Y-%m-%d)

# Portable mtime in seconds: try GNU stat first, then BSD stat (macOS).
file_mtime() {
  local f="$1"
  if stat -c %Y "$f" >/dev/null 2>&1; then
    stat -c %Y "$f"
  else
    stat -f %m "$f"
  fi
}

# Extract a frontmatter value: parse_fm <file> <key>
parse_fm() {
  awk -v key="$2" '
    BEGIN { in_fm = 0; count = 0 }
    /^---$/ {
      count++
      if (count == 1) { in_fm = 1; next }
      if (count == 2) { exit }
    }
    in_fm && index($0, key ":") == 1 {
      sub("^" key ":[[:space:]]*", "")
      print
      exit
    }
  ' "$1"
}

extract_title() {
  awk '
    /^# / { sub("^# ", ""); print; exit }
  ' "$1"
}

# Latest YYYY-MM-DD heading inside ## Decisions, or empty string.
# Uses portable awk: extracts decisions section, then greps for date headings.
# Tolerates empty matches (grep returning nothing must not fail the script).
latest_decision_date() {
  awk '
    /^## Decisions[[:space:]]*$/ { in_dec = 1; next }
    /^## / && in_dec { in_dec = 0 }
    in_dec { print }
  ' "$1" | { grep -E '^### [0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]]*$' || true; } \
        | sed -E 's/^### ([0-9]{4}-[0-9]{2}-[0-9]{2}).*/\1/' \
        | sort \
        | tail -n 1
}

# Convert YYYY-MM-DD to epoch (portable).
iso_to_epoch() {
  local iso="$1"
  if date -d "$iso" +%s >/dev/null 2>&1; then
    date -d "$iso" +%s
  else
    date -j -f "%Y-%m-%d" "$iso" +%s
  fi
}

# Collect rows: status \t last_touched_epoch \t last_touched_iso \t title \t filename \t branch
rows_file=$(mktemp)
trap 'rm -f "$rows_file"' EXIT

for f in "$FEATURES_DIR"/feat-*.md; do
  [ -e "$f" ] || continue
  base=$(basename "$f")
  [ "$base" = "INDEX.md" ] && continue

  status=$(parse_fm "$f" "status")
  status=${status:-draft}
  case "$status" in
    draft|active|shipped|abandoned) ;;
    *)
      echo "warning: $base has unknown status '$status', treating as draft" >&2
      status="draft"
      ;;
  esac

  branch=$(parse_fm "$f" "branch")
  [ -z "$branch" ] && branch="${base%.md}"

  title=$(extract_title "$f")
  [ -z "$title" ] && title="${base%.md}"

  mtime=$(file_mtime "$f")
  last_dec=$(latest_decision_date "$f")
  if [ -n "$last_dec" ]; then
    dec_epoch=$(iso_to_epoch "$last_dec")
    if [ "$dec_epoch" -gt "$mtime" ]; then
      mtime="$dec_epoch"
    fi
  fi

  iso=$(date -r "$mtime" +%Y-%m-%d 2>/dev/null || date -d "@$mtime" +%Y-%m-%d)

  printf "%s\t%s\t%s\t%s\t%s\t%s\n" "$status" "$mtime" "$iso" "$title" "$base" "$branch" >> "$rows_file"
done

count=$(wc -l < "$rows_file" | tr -d ' ')

render_section() {
  local label="$1"
  local filter="$2"
  local match_status="$3"
  local age_compare="$4"  # "ge" for recent shipped, "lt" for older shipped, "any" for ignore

  awk -F'\t' -v target="$match_status" -v cutoff="$cutoff_epoch" -v compare="$age_compare" '
    $1 == target {
      keep = 1
      if (compare == "ge" && $2 < cutoff) keep = 0
      if (compare == "lt" && $2 >= cutoff) keep = 0
      if (keep) print
    }
  ' "$rows_file" | sort -t $'\t' -k2,2 -nr | awk -F'\t' '
    BEGIN { has = 0 }
    {
      if (!has) {
        print "| Feature | Branch | Last touched |"
        print "|---|---|---|"
        has = 1
      }
      printf "| [%s](%s) | `%s` | %s |\n", $4, $5, $6, $3
    }
    END { if (!has) print "_None._" }
  '
}

{
  echo "# Feature index"
  echo
  echo "_Generated: $today_iso by \`scripts/logbook_index.sh\`_"
  echo
  echo "## Active"
  echo
  render_section "Active" "" "active" "any"
  echo
  echo "## Draft"
  echo
  render_section "Draft" "" "draft" "any"
  echo
  echo "## Recently shipped (last $RECENT_DAYS days)"
  echo
  render_section "Recently shipped" "" "shipped" "ge"
  echo
  echo "## Older shipped"
  echo
  older=$(render_section "Older shipped" "" "shipped" "lt")
  if echo "$older" | grep -q "^_None._$"; then
    echo "See [\`archive/\`](archive/) for features shipped more than $RECENT_DAYS days ago."
  else
    echo "$older"
    echo
    echo "Older shipped features may be archived manually with \`archive-feature.md\` once mtime exceeds $RECENT_DAYS days."
  fi
  echo
  echo "## Abandoned"
  echo
  render_section "Abandoned" "" "abandoned" "any"
} > "$OUT"

echo "wrote $OUT ($count features)"
