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

# Collect rows: status \t last_touched_epoch \t last_touched_iso \t title \t link_path \t branch \t parent \t archived(0|1) \t slug
# Active-section tables read rows with archived=0; lineage rendering reads all rows.
rows_file=$(mktemp)
trap 'rm -f "$rows_file"' EXIT

scan_dir() {
  local dir="$1"
  local archived="$2"   # 0 or 1
  [ -d "$dir" ] || return 0
  for f in "$dir"/feat-*.md; do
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

    parent=$(parse_fm "$f" "parent")
    slug="${base%.md}"
    if [ -n "$parent" ] && [ "$parent" = "$slug" ]; then
      echo "warning: $base parent is self; ignoring" >&2
      parent=""
    fi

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

    if [ "$archived" = "1" ]; then
      link="archive/$base"
    else
      link="$base"
    fi

    printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
      "$status" "$mtime" "$iso" "$title" "$link" "$branch" "$parent" "$archived" "$slug" \
      >> "$rows_file"
  done
}

scan_dir "$FEATURES_DIR" "0"
scan_dir "$FEATURES_DIR/archive" "1"

# Count of non-archived features (for the parity message with the Python script).
count=$(awk -F'\t' '$8 == "0"' "$rows_file" | wc -l | tr -d ' ')

render_section() {
  local label="$1"
  local filter="$2"
  local match_status="$3"
  local age_compare="$4"  # "ge" for recent shipped, "lt" for older shipped, "any" for ignore

  awk -F'\t' -v target="$match_status" -v cutoff="$cutoff_epoch" -v compare="$age_compare" '
    $1 == target && $8 == "0" {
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

# Render lineage section per spec v0.4 §11.2 (nested markdown list).
# Rows include archived files so that archived parents and their living
# descendants render in one tree. Output is empty if no row has a parent.
render_lineage() {
  awk -F'\t' '
    function emit_node(slug, depth,   indent, i, kids_str, n, kids, k, kid) {
      indent = ""
      for (i = 0; i < depth; i++) indent = indent "  "
      printf "%s- [%s](%s) (%s)", indent, title_of[slug], link_of[slug], status_of[slug]
      if (parent_of[slug] != "" && !(parent_of[slug] in title_of)) {
        printf " \xc2\xb7 parent `%s` not found in scope", parent_of[slug]
      }
      print ""
      kids_str = children_of[slug]
      if (kids_str == "") return
      n = split(kids_str, kids, "\n")
      # Sort kids by title for deterministic output.
      for (i = 1; i < n; i++) {
        for (k = i + 1; k <= n; k++) {
          if (title_of[kids[k]] < title_of[kids[i]]) {
            tmp = kids[i]; kids[i] = kids[k]; kids[k] = tmp
          }
        }
      }
      for (k = 1; k <= n; k++) emit_node(kids[k], depth + 1)
    }
    {
      status = $1; title = $4; link = $5; parent = $7; archived = $8; slug = $9
      if (slug == "") next
      status_of[slug] = status
      title_of[slug] = title
      link_of[slug]  = link
      parent_of[slug] = parent
      archived_of[slug] = archived
      slugs[++slug_count] = slug
      if (parent != "") children_of[parent] = children_of[parent] (children_of[parent] == "" ? "" : "\n") slug
    }
    END {
      has_parent = 0
      for (s in parent_of) if (parent_of[s] != "") has_parent = 1
      if (!has_parent) exit 0

      print ""
      print "## Lineage"
      print ""

      # Build root list. A node is a root if it has no parent, or its parent is not in scope.
      # Sort roots by title for deterministic output.
      root_count = 0
      for (i = 1; i <= slug_count; i++) {
        s = slugs[i]
        if (parent_of[s] == "" && (s in children_of)) {
          roots[++root_count] = s
        } else if (parent_of[s] != "" && !(parent_of[s] in title_of)) {
          roots[++root_count] = s
        }
      }
      for (i = 1; i < root_count; i++) {
        for (j = i + 1; j <= root_count; j++) {
          if (title_of[roots[j]] < title_of[roots[i]]) {
            tmp = roots[i]; roots[i] = roots[j]; roots[j] = tmp
          }
        }
      }
      for (i = 1; i <= root_count; i++) emit_node(roots[i], 0)
    }
  ' "$rows_file"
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
  render_lineage
} > "$OUT"

echo "wrote $OUT ($count features)"
