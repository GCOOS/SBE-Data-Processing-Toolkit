#!/usr/bin/env bash
set -eu

usage() {
  echo "Usage: $0 --dir TARGET_DIR --old-prefix OLD_PREFIX --new-prefix NEW_PREFIX"
  echo
  echo "Example:"
  echo "  $0 --dir ./files --old-prefix oldprefix --new-prefix newprefix"
}

dir=""
old_prefix=""
new_prefix=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir)
      dir="$2"
      shift 2
      ;;
    --dir=*)
      dir="${1#*=}"
      shift
      ;;
    --old-prefix)
      old_prefix="$2"
      shift 2
      ;;
    --old-prefix=*)
      old_prefix="${1#*=}"
      shift
      ;;
    --new-prefix)
      new_prefix="$2"
      shift 2
      ;;
    --new-prefix=*)
      new_prefix="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$dir" || -z "$old_prefix" || -z "$new_prefix" ]]; then
  echo "Error: --dir, --old-prefix, and --new-prefix are required." >&2
  usage
  exit 1
fi

if [[ ! -d "$dir" ]]; then
  echo "Error: target directory does not exist: $dir" >&2
  exit 1
fi

for path in "$dir"/*; do
  [[ -f "$path" ]] || continue

  filename="$(basename -- "$path")"

  if [[ "$filename" == "$old_prefix"* ]]; then
    suffix="${filename:${#old_prefix}}"
    new_filename="${new_prefix}${suffix}"
    new_path="$dir/$new_filename"

    if [[ "$path" == "$new_path" ]]; then
      continue
    fi

    if [[ -e "$new_path" ]]; then
      echo "Skipping '$filename': target already exists: '$new_filename'" >&2
      continue
    fi

    mv -- "$path" "$new_path"
    echo "Renamed: $filename -> $new_filename"
  fi
done
