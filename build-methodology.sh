#!/usr/bin/env bash
# Regenerates METHODOLOGY.md from the numbered files.
# Run from the repo root after editing any of 00- to 07-:
#   bash build-methodology.sh
# The single file is a mirror. Never edit METHODOLOGY.md by hand.
set -euo pipefail
cd "$(dirname "$0")"

files=(
  00-before-you-start.md
  01-recon.md
  02-logic-bugs.md
  03-technical-bugs.md
  04-judge-the-finding.md
  05-reporting.md
  06-templates.md
  07-checklists.md
)

# GitHub's heading anchor: lower case, punctuation dropped, spaces to hyphens.
anchor() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -e 's/[^a-z0-9 -]//g' -e 's/ /-/g'
}

{
  cat <<'HEADER'
# Bug bounty methodology

One file, in the order you work: pick a target, map it, hunt every class of bug on it, prove the impact, write it up.

The numbers are the hunt. **0** is recon, **1 to 3** are the logic bugs, **4 to 24** are the technical bugs, then judging the finding and reporting it. Every numbered section opens with a checklist you can tick mid-hunt, then the detail you need, then what to save as proof. The bug sections (1 to 24) also give the usual severity; recon and the process files do not, because a recon step or a report template has no severity of its own.

## How to use this file

- Work the numbers in order on a new target. Do not open 14 while 2 is still untested.
- Each checklist line is one concrete test. If you cannot say what request you would send, you are not ready to test it.
- The proof line under each section is the minimum a report needs. Save it when you find it, not later.
- Nothing here names a program, a target or a finding. Keep it that way in your own notes.
- Each bug class names the OWASP WSTG v4.2 tests it covers (SQL injection is WSTG-INPV-05, IDOR is WSTG-ATHZ-04), so a section here lines up with the guide's own terms. Four classes have no v4.2 test and say so in place: race conditions, 2FA, JWT and mass assignment. The numbering here is my hunt order, not the guide's. WSTG v4.2 is CC BY-SA 4.0. All text is original. Sources and licence: [ATTRIBUTION.md](ATTRIBUTION.md).

## Contents

HEADER

  # Contents: every section heading, and the bug classes inside 02 and 03.
  # Headings inside a fenced block are template skeletons, not sections.
  for f in "${files[@]}"; do
    case "$f" in
      02-logic-bugs.md|03-technical-bugs.md) with_classes=1 ;;
      *) with_classes=0 ;;
    esac
    # 06-templates.md: everything after the first --- is a copy-me template,
    # so its headings are not sections of the methodology.
    case "$f" in
      06-templates.md) stop_at_rule=1 ;;
      *) stop_at_rule=0 ;;
    esac
    in_fence=0
    while IFS= read -r line; do
      [ "$stop_at_rule" = 1 ] && [ "$line" = "---" ] && break
      case "$line" in
        '```'*) [ "$in_fence" = 0 ] && in_fence=1 || in_fence=0; continue ;;
      esac
      [ "$in_fence" = 1 ] && continue
      case "$line" in
        '## '*)
          h=${line#'## '}
          printf -- '- [%s](#%s)\n' "$h" "$(anchor "$h")"
          ;;
        '### '*)
          if [ "$with_classes" = 1 ]; then
            h=${line#'### '}
            printf -- '  - [%s](#%s)\n' "$h" "$(anchor "$h")"
          fi
          ;;
      esac
    done < "$f"
  done

  printf '\n'

  # Bodies, in order. Relative links into a numbered file become in-file anchors.
  last=$((${#files[@]} - 1))
  for i in "${!files[@]}"; do
    sed -E 's/\]\([0-9]{2}-[a-z-]+\.md#/](#/g' "${files[$i]}" |
      awk '{ lines[NR] = $0 } END { n = NR; while (n > 0 && lines[n] == "") n--; for (j = 1; j <= n; j++) print lines[j] }'
    if [ "$i" -lt "$last" ]; then
      printf '\n'
    fi
  done
} > METHODOLOGY.md
