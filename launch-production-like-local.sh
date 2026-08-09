#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
clones_root="${script_dir}/../Production-Clones"
express_server_dir="${clones_root}/Express-Server"
life_helper_dir="${clones_root}/Life-Helper"
cert_source="${script_dir}/../Express-Server/cert"

terminal_cmd=""
launch_mode=""

if command -v x-terminal-emulator >/dev/null 2>&1; then
  terminal_cmd="x-terminal-emulator"
  launch_mode="x-terminal-emulator"
elif command -v gnome-terminal >/dev/null 2>&1; then
  terminal_cmd="gnome-terminal"
  launch_mode="gnome-terminal"
elif command -v konsole >/dev/null 2>&1; then
  terminal_cmd="konsole"
  launch_mode="konsole"
elif command -v xfce4-terminal >/dev/null 2>&1; then
  terminal_cmd="xfce4-terminal"
  launch_mode="xfce4-terminal"
elif command -v xterm >/dev/null 2>&1; then
  terminal_cmd="xterm"
  launch_mode="xterm"
fi

if [[ -z "${terminal_cmd}" ]]; then
  printf 'No supported external terminal emulator was found. Install x-terminal-emulator, gnome-terminal, konsole, xfce4-terminal, or xterm.\n' >&2
  exit 1
fi

if [[ ! -d "${express_server_dir}" ]]; then
  printf 'Missing directory: %s\n' "${express_server_dir}" >&2
  exit 1
fi

if [[ ! -d "${life_helper_dir}" ]]; then
  printf 'Missing directory: %s\n' "${life_helper_dir}" >&2
  exit 1
fi

if [[ ! -d "${cert_source}" ]]; then
  printf 'Missing directory: %s\n' "${cert_source}" >&2
  exit 1
fi

# The sed commands below change the port number from 3001 to 3003 for the Express server and from 3000 to 3002 for the Life Helper app,
# allowing them to run simultaneously with the dev versions of the apps. That is, this allows me to use the Life Helper app in production-like mode
# while also running the dev version of the app for development purposes.
express_command=$(cat <<EOF
set -euo pipefail
cd "${express_server_dir}"
cp -r "${cert_source}" .
sed -i '/"prod": {/,/}/{s/"port":[[:space:]]*3001/"port": 3003/}' config.js
npm run prod_no_debug
EOF
)

life_helper_command=$(cat <<EOF
set -euo pipefail
cd "${life_helper_dir}"
sed -i '/server:[[:space:]]*{/,/}/{s/port:[[:space:]]*3000/port: 3002/}' vite.config.js
npm run dev
EOF
)

case "${launch_mode}" in
  x-terminal-emulator)
    "${terminal_cmd}" -T "Life Helper Express Server" -e bash -lc "${express_command}" &
    "${terminal_cmd}" -T "Life Helper App" -e bash -lc "${life_helper_command}" &
    ;;
  gnome-terminal)
    "${terminal_cmd}" --title="Life Helper Express Server" -- bash -lc "${express_command}" &
    "${terminal_cmd}" --title="Life Helper App" -- bash -lc "${life_helper_command}" &
    ;;
  konsole)
    "${terminal_cmd}" --new-tab -p tabtitle="Life Helper Express Server" -e bash -lc "${express_command}" &
    "${terminal_cmd}" --new-tab -p tabtitle="Life Helper App" -e bash -lc "${life_helper_command}" &
    ;;
  xfce4-terminal)
    "${terminal_cmd}" --title="Life Helper Express Server" -x bash -lc "${express_command}" &
    "${terminal_cmd}" --title="Life Helper App" -x bash -lc "${life_helper_command}" &
    ;;
  xterm)
    "${terminal_cmd}" -T "Life Helper Express Server" -e bash -lc "${express_command}" &
    "${terminal_cmd}" -T "Life Helper App" -e bash -lc "${life_helper_command}" &
    ;;
esac
