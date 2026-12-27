#!/usr/bin/env bash
# Test of retrobox-update with a stand-in apt-get, flatpak and installer of Retrobox,
# of the pre-releases, and of retrobox-console-settings update and prereleases with
# a stand-in pkexec.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
UPDATE="${ROOT}/bin/retrobox-update"
SETTINGS="${ROOT}/bin/retrobox-console-settings"

command -v apt-get >/dev/null 2>&1 || { echo "skipped: no apt-get"; exit 0; }

# retrobox-update runs itself through pkexec when it is not root, and that drops
# the environment that points it at the stand-ins: it would update the real
# system. So the whole test runs as root, with the caller's PATH and no
# trace of the sudo it came through.
if [[ "${EUID}" -ne 0 ]]; then
  if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    exec sudo -n env -u SUDO_USER -u SUDO_UID -u SUDO_GID -u SUDO_COMMAND \
      "PATH=${PATH}" "${BASH_SOURCE[0]}" "$@"
  fi
  echo "skipped: needs root, or sudo without a password"
  exit 0
fi

fail() {
  echo "UPDATE TEST FAILED: $*" >&2
  exit 1
}
pass() { echo "ok - $*"; }

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

export RETROBOX_INSTALLER="${WORK}/install.sh" RETROBOX_PRERELEASES_FILE="${WORK}/etc/prereleases"

# --- 1. what the system has pending ------------------------------------------------------
mkdir -p "${WORK}/apt"
cat >"${WORK}/apt/apt-get" <<SH
#!/bin/sh
echo "apt-get \$*" >>"${WORK}/apt.log"
case "\$*" in
*indextargets*) printf '%s\n' "Debian trixie-security" "RetroX stable" "Debian trixie" "Debian trixie-updates" ;;
*dist-upgrade*) printf '%s\n' "Reading package lists..." "Inst a [1] (2 Debian:13 [arm64])" "Inst b (1 Debian:13 [all])" "Inst retrobox-core [0.10] (0.11 Retrobox:trixie [all])" "Conf a (2)" ;;
esac
SH
chmod +x "${WORK}/apt/apt-get"
pending() { PATH="${WORK}/apt:${PATH}" RETROBOX_UPDATE_STATE_DIR="${WORK}/pending" "${UPDATE}" --pending "$@"; }
[[ "$(pending)" == $'retrobox-core 0.10 > 0.11\nDebian trixie 2' && "$(pending)" == *"Debian trixie 2" ]] || fail "pending: $(pending)"
[[ "$(grep -c 'apt-get -qq update' "${WORK}/apt.log")" == 1 ]] || fail "the lists are read more than once a day: $(cat "${WORK}/apt.log")"
pending --refresh >/dev/null
[[ "$(grep -c 'apt-get -qq update' "${WORK}/apt.log")" == 2 ]] || fail "--refresh does not read the lists: $(cat "${WORK}/apt.log")"
pass "--pending says Retrobox's packages with a newer version, the system's channel and how many of the others have one"
cat >"${RETROBOX_INSTALLER}" <<SH
echo "install.sh \$*" >>"${WORK}/apt.log"
[ "\$*" != "--tarball --check" ] || echo "retrostation 0.5 > 0.6"
SH
[[ "$(pending)" == $'retrobox-core 0.10 > 0.11\nDebian trixie 2' ]] || fail "the installer runs more than once a day: $(pending)"
[[ "$(pending --refresh)" == $'retrostation 0.5 > 0.6\nretrobox-core 0.10 > 0.11\nDebian trixie 2' && "$(pending)" == "retrostation 0.5 > 0.6"* ]] ||
  fail "pending with the installer: $(pending)"
echo "exit 1" >"${RETROBOX_INSTALLER}"
pending --refresh >/dev/null || fail "pending fails without the releases of Retrobox"
rm "${RETROBOX_INSTALLER}"
pending --refresh >/dev/null
pass "...and what Retrobox's installer finds, once a day too"
# (and Flatpak's, of the system and of who asks)
chmod 755 "${WORK}"
cat >"${WORK}/apt/flatpak" <<'SH'
#!/bin/sh
echo "$(id -nu) ${HOME} $*" >&2
case "$*" in *--system*) echo flathub; echo flathub ;; *) echo flathub; echo beta ;; esac
SH
chmod +x "${WORK}/apt/flatpak"
[[ "$(HOME=/root PKEXEC_UID=65534 pending 2>"${WORK}/flatpak.log")" == $'retrobox-core 0.10 > 0.11\nDebian trixie 2\nFlatpak beta 1\nFlatpak flathub 3' ]] || fail "pending with Flatpak: $(PKEXEC_UID=65534 pending 2>&1)"
[[ "$(cat "${WORK}/flatpak.log")" == "root /root remote-ls --system --updates --columns=origin"$'\n'"nobody $(getent passwd 65534 | cut -d: -f6) remote-ls --user --updates --columns=origin" ]] ||
  fail "flatpak: $(cat "${WORK}/flatpak.log")"
[[ "$(pending 2>/dev/null)" == $'retrobox-core 0.10 > 0.11\nDebian trixie 2\nFlatpak flathub 2' ]] || fail "root has no apps of its own: $(pending 2>&1)"
pass "...and those of Flatpak, with the ones of the user who asks"
rm "${WORK}/apt/flatpak"

# --- 2. the pre-releases ------------------------------------------------------------------
export RETROBOX_UPDATE_STATE_DIR="${WORK}/state"
HELPER="${ROOT}/libexec/retrobox-settings-helper"
mkdir -p "${RETROBOX_UPDATE_STATE_DIR}"
touch "${RETROBOX_UPDATE_STATE_DIR}/lists"
"${HELPER}" prereleases on || fail "prereleases on"
[[ -f "${RETROBOX_PRERELEASES_FILE}" && ! -e "${RETROBOX_UPDATE_STATE_DIR}/lists" ]] ||
  fail "prereleases on: no file, or what is pending is not looked for again"
"${HELPER}" prereleases off || fail "prereleases off"
[[ ! -e "${RETROBOX_PRERELEASES_FILE}" ]] || fail "prereleases off: the file is still there"
"${HELPER}" prereleases maybe >/dev/null && fail "neither on nor off, and it was taken"
pass "the pre-releases, on and off"

# --- 3. the update ------------------------------------------------------------------------
echo "echo \"install.sh \$*\" >>'${WORK}/apt.log'" >"${RETROBOX_INSTALLER}"
: >"${WORK}/apt.log"
printf '#!/bin/sh\n' >"${WORK}/apt/flatpak"
chmod +x "${WORK}/apt/flatpak"
PATH="${WORK}/apt:${PATH}" RETROBOX_UPDATE_INHIBITED=1 "${UPDATE}" >/dev/null 2>&1 || fail "update"
[[ "$(sed 's/ -y -o [^ ]* -o [^ ]*//' "${WORK}/apt.log")" == $'apt-get update\napt-get dist-upgrade\ninstall.sh --tarball\napt-get autoremove --purge\napt-get clean' ]] \
  || fail "the update runs: $(cat "${WORK}/apt.log")"
[[ ! -e "${RETROBOX_PRERELEASES_FILE}" ]] || fail "the pre-releases came in without asking"
PATH="${WORK}/apt:${PATH}" RETROBOX_UPDATE_INHIBITED=1 "${UPDATE}" --allow-prereleases >/dev/null 2>&1 || fail "update --allow-prereleases"
[[ -f "${RETROBOX_PRERELEASES_FILE}" ]] || fail "--allow-prereleases does not turn them on"
pass "retrobox-update brings the system's packages and then Retrobox, and --allow-prereleases turns them on"

# --- 4. retrobox-console-settings update and prereleases -------------------------------------------------------
STUBS="${WORK}/stubs"
mkdir -p "${STUBS}"
cat >"${STUBS}/pkexec" <<SH
#!/bin/sh
echo "pkexec \$*" >>"${WORK}/pkexec.log"
[ -z "\${DENY:-}" ] || exit 127
shift
echo "updating..."
exec "\$@"
SH
cat >"${WORK}/fake-update" <<'SH'
#!/bin/sh
echo "fake update $*"
SH
chmod +x "${STUBS}/pkexec" "${WORK}/fake-update"
settings() { PATH="${STUBS}:${PATH}" RETROBOX_UPDATERS="${UPDATERS}" "${SETTINGS}" "$@"; }
UPDATERS="${WORK}/none ${WORK}/fake-update"
settings update available || fail "update not available"
out="$(settings update run --allow-prereleases)" || fail "update run: ${out}"
[[ "${out}" == $'updating...\nfake update --allow-prereleases' ]] || fail "output: ${out}"
grep -qx "pkexec --disable-internal-agent ${WORK}/fake-update --allow-prereleases" "${WORK}/pkexec.log" || fail "pkexec: $(cat "${WORK}/pkexec.log")"
[[ "$(settings update pending)" == $'updating...\nfake update --pending' ]] || fail "update pending: $(settings update pending)"
out="$(DENY=1 settings update run)" && fail "a refusal must fail"
[[ "${out}" == "Error: cannot update: not authorized"* ]] || fail "refusal: ${out}"
UPDATERS="${WORK}/none"
settings update available && fail "available without retrobox-update"
out="$(settings update run)" && fail "no updater must fail"
[[ "${out}" == "Error: cannot update: retrobox-update is not installed"* ]] || fail "missing: ${out}"
pass "retrobox-console-settings update runs retrobox-update through pkexec, and says why it can't"


prereleases() { PATH="${STUBS}:${PATH}" RETROBOX_SETTINGS_HELPERS="${HELPER}" "${SETTINGS}" prereleases "$@"; }
[[ "$(prereleases get)" == on ]] || fail "prereleases get: $(prereleases get)"
prereleases off || fail "prereleases off"
[[ "$(prereleases get)" == off && ! -e "${RETROBOX_PRERELEASES_FILE}" ]] || fail "prereleases off changes nothing"
prereleases on || fail "prereleases on"
[[ "$(prereleases get)" == on ]] || fail "prereleases on changes nothing"
grep -qx "pkexec --disable-internal-agent ${HELPER} prereleases on" "${WORK}/pkexec.log" || fail "pkexec: $(cat "${WORK}/pkexec.log")"
pass "retrobox-console-settings prereleases turns them on and off, through pkexec"

echo "All update tests passed."
