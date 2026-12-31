#!/usr/bin/env bash
# Run a script with one DDEV build, apart from the user's own DDEV config, and
# delete its projects afterwards. Runs take turns, because they share Docker
# and its one ddev-router.
# Usage: try.sh <directory with the ddev binary> <script>
set -euo pipefail

[ $# -eq 2 ] && [ -x "$1/ddev" ] && [ -f "$2" ] || { echo "Usage: $0 <directory with the ddev binary> <script>" >&2; exit 2; }

# A perl file lock works on Linux, macOS and Git Bash, and the system drops it
# when the run ends, even after a crash.
mkdir -p "$HOME/tmp"
if [ -z "${DDEV_TRY_LOCKED:-}" ]; then
  DDEV_TRY_LOCKED=1 exec perl -MFcntl=:flock -e '
    open(my $lock, "+>>", shift) or die "lock: $!";
    flock($lock, LOCK_EX | LOCK_NB) or do {
      print STDERR "Waiting for another run to finish\n";
      flock($lock, LOCK_EX);
    };
    $SIG{TERM} = $SIG{HUP} = sub {};  # keep the lock until the cleanup is done
    my $status = system(@ARGV);
    exit($status & 127 ? 1 : $status >> 8)' "$HOME/tmp/.ddev-try.lock" "$0" "$@"
fi

PATH=$(cd "$1" && pwd):$PATH
script=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
dir=$(mktemp -d "$HOME/tmp/try-XXXXXX")
export PATH DDEV_XDG_CONFIG_HOME=$dir DDEV_NO_INSTRUMENTATION=true

cleanup() {
  cd "$HOME"
  { sed -n 's/^\([^ #:][^:]*\):.*/\1/p' "$dir/ddev/project_list.yaml" 2>/dev/null || true; } | while read -r name; do
    case $name in
      try-*) ddev delete -Oy "$name" </dev/null >"$dir/delete.log" 2>&1 || { cat "$dir/delete.log"; touch "$dir/keep"; } ;;
      *) echo "Not deleted, because its name doesn't start with try-: $name" ;;
    esac
  done
  # The Mutagen daemon that this run started, if any. BusyBox's lsof ignores its
  # arguments and lists every process, but not as plain numbers.
  lsof -t "$dir/ddev/bin/mutagen" 2>/dev/null | grep -x '[0-9]*' | xargs kill 2>/dev/null || true
  if [ -e "$dir/keep" ]; then
    echo "Still there: DDEV_XDG_CONFIG_HOME=$dir ddev delete -Oy <project>, then remove $dir"
    return
  fi
  chmod -R u+w "$dir" 2>/dev/null || true
  rm -rf "$dir" || echo "Could not remove $dir"
}
trap cleanup EXIT

ddev --version
# Older builds don't start when something else has the router's monitor port,
# such as the router of another Docker engine, so give them a free one.
if ! docker port ddev-router 10999 >/dev/null 2>&1 && (exec 3<>/dev/tcp/127.0.0.1/10999) 2>/dev/null; then
  port=$(perl -MIO::Socket::INET -e 'print IO::Socket::INET->new(Listen => 1, LocalAddr => "127.0.0.1")->sockport')
  ddev config global --traefik-monitor-port="$port" >/dev/null
fi

# The directory's name becomes the project's name. Lowercase, because Docker's
# names for the project's volumes and network are.
project=$(basename "$dir" | tr '[:upper:]' '[:lower:]')
mkdir "$dir/$project"
cd "$dir/$project"
bash "$script"
