#!/bin/sh
# Starts Gargoyle from wherever its folder was copied (/mnt/us/gargoyle or extensions/gargoyle).

GARGOYLE_DIR="$(CDPATH='' cd "$(dirname "$0")" && pwd -P)"
DIST="${GARGOYLE_DIR}/dist"
LOG="${GARGOYLE_DIR}/gargoyle.log"

export DISPLAY="${DISPLAY:-:0}"
export GAMES="${GAMES:-${GARGOYLE_DIR}/games}"
# garglk.ini and the settings of the interpreters live in config, and what
# they keep, such as autosaves, in data.
export XDG_CONFIG_HOME="${GARGOYLE_DIR}/config"
export XDG_DATA_HOME="${GARGOYLE_DIR}/data"
export GTK2_RC_FILES="${DIST}/gtkrc"

mkdir -p "${GAMES}" "${GARGOYLE_DIR}/saved_games" "${XDG_CONFIG_HOME}" "${XDG_DATA_HOME}"

# Saved games go to their own folder unless garglk.ini already says otherwise.
if [ ! -f "${XDG_CONFIG_HOME}/garglk.ini" ]; then
    printf "gamedata_location %s\n" "${GARGOYLE_DIR}/saved_games" >"${XDG_CONFIG_HOME}/garglk.ini"
fi

# Older FBInk builds do not know the newest devices, so prefer the ones kept up to date.
for FBINK in /var/local/kmc/bin/fbink /mnt/us/koreader/fbink; do
    if [ -x "${FBINK}" ]; then
        "${FBINK}" -q -g file="${GARGOYLE_DIR}/gargoyle.png",halign=MIDDLE,valign=MIDDLE
        break
    fi
done

if [ -f "${LOG}" ]; then
    tail -c 100000 "${LOG}" >"${LOG}.new"
    mv -f "${LOG}.new" "${LOG}"
fi

cd "${DIST}" || exit 1
./gargoyle "$@" >>"${LOG}" 2>&1

lipc-set-prop -s com.lab126.keyboard close net.fabiszewski.gargoyle
