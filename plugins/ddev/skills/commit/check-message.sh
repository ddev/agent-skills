#!/usr/bin/env bash
# Print the lines of a commit, PR or issue text that continue a paragraph from
# the line above, because GitHub shows that line break. Fails if there are any.
# Usage: check-message.sh <file>
awk '
{ sub(/\r$/, "") }
/^ *(```|~~~)/ { fence = !fence; above = 0; next }
fence { next }
{
  # A list item, heading, quote, table row or trailer starts its own line.
  own = /^ *([-*+] |[0-9]+[.)] |#+ |[>|<])/ || /^[A-Za-z-]+-[Bb]y: /
  if ($0 !~ /^ *$/ && above && !own) { print FILENAME ":" FNR ": join this line with the one above: " $0; bad = 1 }
  above = $0 !~ /^ *$/ && $0 !~ /^ *(#+ |<)/
}
END { exit bad }' "${1:?usage: check-message.sh <file>}"
