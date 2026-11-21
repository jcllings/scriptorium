#!/usr/bin/env bash

#TODO When finished, this will safely deploy my scripts and config to my local machine.

# Check to see if the trash utility is available. Fail if not
TRASH_UTIL="$(which trash)"

function trsh {
  if [ -x "${TRASH_UTIL}" ]; then
    echo "stuff"
  else
    echo "Script failure. Trash utility not found. Install with: sudo apt install trash-cli"
    exit 1
  fi
}

# Trash any ~/bin copies of bash/scripts, then install those scripts mode 750.
function deploy_scripts {
  local repo_dir script_dir target_dir src base dest

  repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  script_dir="${repo_dir}/bash/scripts"
  target_dir="${HOME}/bin"

  if [ ! -d "${script_dir}" ]; then
    echo "Script failure. Scripts directory not found: ${script_dir}"
    return 1
  fi

  if [ ! -d "${target_dir}" ]; then
    echo "Script failure. Target directory not found: ${target_dir}"
    return 1
  fi

  for src in "${script_dir}"/*; do
    [ -f "${src}" ] || continue
    base="$(basename "${src}")"
    case "${base}" in
      *.obsolete) continue ;;
    esac
    dest="${target_dir}/${base}"
    if [ -e "${dest}" ] || [ -L "${dest}" ]; then
      trsh "${dest}" || return 1
    fi
  done

  for src in "${script_dir}"/*; do
    [ -f "${src}" ] || continue
    base="$(basename "${src}")"
    case "${base}" in
      *.obsolete) continue ;;
    esac
    dest="${target_dir}/${base}"
    cp "${src}" "${dest}" || return 1
    chmod 750 "${dest}" || return 1
  done
}




