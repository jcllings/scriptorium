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

# Trash any existing hidden (dot-prefixed) copies of the files in the given directory, then copy them into the target.
# Assumes every destination file is named with a leading "." (hidden file).
function deploy_files {
  local src_dir target_dir src base dest

  src_dir="$1"
  target_dir="$2"

  if [ -z "${src_dir}" ]; then
    echo "Script failure. Scripts directory not provided."
    return 1
  fi

  if [ ! -d "${src_dir}" ]; then
    echo "Script failure. Scripts directory not found: ${src_dir}"
    return 1
  fi

  if [ ! -d "${target_dir}" ]; then
    echo "Script failure. Target directory not found: ${target_dir}"
    return 1
  fi

  for src in "${src_dir}"/*; do
    [ -f "${src}" ] || continue
    base="$(basename "${src}")"
    case "${base}" in
      *.obsolete) continue ;;
    esac
    dest="${target_dir}/.${base}"
    if [ -e "${dest}" ] || [ -L "${dest}" ]; then
      trsh "${dest}" || return 1
    fi
  done

  for src in "${src_dir}"/*; do
    [ -f "${src}" ] || continue
    base="$(basename "${src}")"
    case "${base}" in
      *.obsolete) continue ;;
    esac
    dest="${target_dir}/.${base}"
    cp "${src}" "${dest}" || return 1
  done
}

deploy_files envConf "${HOME}"

echo "Configuration files deployed."
