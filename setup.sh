#!/usr/bin/env bash
# Two things the panel cannot grant itself: smartctl for the "Read SMART"
# button, and a narrowly scoped sudoers rule for the Intel RAPL counters that
# make CPU watts live in the panel.
#
# bash setup.sh            install what is missing (asks for your password)
# bash setup.sh status     show what is ready, without sudo
# bash setup.sh --remove   drop the sudoers rule; smartmontools stays
#
# The panel runs this same script through pkexec ("Set up" button), so it has to
# work both ways: as the user it goes through sudo, as root with PKEXEC_UID set
# it edits files directly. As root it must not treat a readable RAPL file as
# proof, because root can read it without any rule; there it checks the rule.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
rule=/etc/sudoers.d/pulse-rapl
rapl=/sys/class/powercap/intel-rapl:0/energy_uj
rapl_core=/sys/class/powercap/intel-rapl:0:0/energy_uj

usage() {
  cat <<'EOF'
Usage:
  bash setup.sh            install smartmontools and the RAPL sudoers rule
  bash setup.sh status     show what is ready (no password needed)
  bash setup.sh --remove   remove the sudoers rule, keep smartmontools

The "Read SMART" button needs smartctl (smartmontools). Live CPU watts need
read access to the Intel RAPL energy counters, which the kernel exposes to
root only, so setup.sh installs /etc/sudoers.d/pulse-rapl allowing a
passwordless read of exactly those two files. GPU watts work without either.
EOF
}

die() { printf '%s\n' "$*" >&2; exit 1; }

if [[ $EUID -eq 0 ]]; then
  as_root() { "$@"; }
  # pkexec keeps the caller's uid, so the rule is written for that account.
  user=$(getent passwd "${PKEXEC_UID:-0}" | cut -d: -f1)
  [[ -n $user ]] || die 'Не удалось определить пользователя, от имени которого идёт pkexec.'
  rapl_ok() { [[ -e $rule ]] && grep -q 'energy_uj' "$rule"; }
else
  as_root() { sudo "$@"; }
  user=$(id -un)
  rapl_ok() { sudo -n /usr/bin/cat "$rapl" >/dev/null 2>&1 && sudo -n /usr/bin/cat "$rapl_core" >/dev/null 2>&1; }
fi

has_smartctl() { command -v smartctl >/dev/null 2>&1; }
has_rapl() { [[ -e /sys/class/powercap/intel-rapl:0/name ]]; }

status() {
  local failed=0
  if has_smartctl; then
    printf 'smartctl: %s\n' "$(command -v smartctl)"
  else
    printf 'smartctl: missing — "Read SMART" cannot work (smartmontools)\n'
    failed=1
  fi
  if ! has_rapl; then
    printf 'RAPL: this CPU exposes no intel-rapl counters — CPU watts are unavailable\n'
  elif rapl_ok; then
    printf 'RAPL: readable without a password (%s)\n' "$rule"
  else
    printf 'RAPL: root-only — CPU watts need %s\n' "$rule"
    failed=1
  fi
  return $failed
}

install_deps() {
  has_smartctl || as_root pacman -S --needed --noconfirm smartmontools

  if ! has_rapl; then
    printf 'No intel-rapl counters on this CPU: skipping the sudoers rule.\n' >&2
  elif ! rapl_ok; then
    local tmp
    tmp=$(mktemp)
    cat > "$tmp" <<EOF
# Pulse: read the Intel RAPL energy counters (live CPU watts) without a password.
$user ALL=(root) NOPASSWD: /usr/bin/cat $rapl, /usr/bin/cat $rapl_core
EOF
    # A broken sudoers file locks out sudo, so validate before installing.
    as_root visudo -c -f "$tmp"
    as_root install -o root -g root -m 0440 "$tmp" "$rule"
    rm -f "$tmp"
    printf 'Installed %s\n' "$rule"
  fi

  status || die 'Setup finished but something is still missing.'
}

remove_rule() {
  if as_root test -e "$rule"; then
    as_root rm -f "$rule"
    printf 'Removed %s. CPU watts will show as — until it is reinstalled.\n' "$rule"
  else
    printf '%s is not installed.\n' "$rule"
  fi
}

case "${1:-}" in
  '') install_deps ;;
  status) status ;;
  --remove|remove) remove_rule ;;
  -h|--help) usage ;;
  *) usage >&2; exit 2 ;;
esac
