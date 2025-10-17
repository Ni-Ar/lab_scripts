#!/usr/bin/env bash
#
# convert_rgb_16bit.sh
#
# Author: Niccolò Arecco
# 
# Description: 
#   Read README
#
#
# Dependencies:
#   - awk
#   - sed

set -euo pipefail

usage() {
  echo "Usage: $0 -p <path-to-metadata-file> -o <output-dir> [-h]" >&2
  echo
  echo "Options:"
  echo "  -p    Path to metadata file (required)"
  echo "  -o    Output directory where section files will be created (required)"
  echo "  -h    Show this help message and exit"
  exit 1
}

# ------------------------------
# Parse command line flags
# ------------------------------
METADATA_FILE=""
SECTIONS_DIR=""

while getopts ":p:o:h" opt; do
  case $opt in
    p) METADATA_FILE="$OPTARG" ;;
    o) SECTIONS_DIR="$OPTARG" ;;
    h) usage ;;
    *) usage ;;
  esac
done

if [[ -z "$METADATA_FILE" || -z "$SECTIONS_DIR" ]]; then
  usage
fi

if [[ ! -f "$METADATA_FILE" ]]; then
  echo "ERROR: Metadata file not found: $METADATA_FILE" >&2
  exit 1
fi

mkdir -p "$SECTIONS_DIR"

# ------------------------------
# Check metadata columns
# ------------------------------
ncols=$(awk 'NR==1{print NF; exit}' "$METADATA_FILE")
if (( ncols < 2 )); then
  echo "ERROR: metadata file must have at least 2 columns" >&2
  exit 1
fi
echo "Detected ${ncols} columns in metadata."

# ------------------------------
# Collect (col,group) pairs
# ------------------------------
declare -a section_cols
declare -a section_groups

for col in $(seq 2 "$ncols"); do
  while IFS= read -r g; do
    [[ -z "$g" ]] && continue
    section_cols+=( "$col" )
    section_groups+=( "$g" )
  done < <(awk -v c="$col" '{ if (!seen[$c]++) print $c }' "$METADATA_FILE")
done

total=${#section_groups[@]}
if (( total == 0 )); then
  echo "No groups found in columns 2..${ncols}." >&2
  exit 0
fi

# ------------------------------
# Numbering format
# ------------------------------
digits=1
tmp=$total
while (( tmp >= 10 )); do
  tmp=$((tmp / 10))
  digits=$((digits + 1))
done
pad=$(( digits > 2 ? digits : 2 ))

echo "Creating ${total} section files (numbered with width=${pad})."

# ------------------------------
# Write section files
# ------------------------------
for i in "${!section_groups[@]}"; do
  idx=$(( i + 1 ))
  num=$(printf "%0${pad}d" "$idx")
  col="${section_cols[i]}"
  group="${section_groups[i]}"

  # sanitize group name for filename
  name=$(printf '%s' "$group" | sed -E 's/[[:space:]]+/_/g; s/[^A-Za-z0-9._-]+/_/g; s/^_+|_+$//g')
  [[ -z "$name" ]] && name="group${num}"

  out="${SECTIONS_DIR}/${num}_${name}.tab"

  # extract 2 columns: sample + grouping column
  awk -v c="$col" -v g="$group" 'BEGIN{OFS="\t"} $c==g { print $1, $c }' "$METADATA_FILE" > "$out"

  # validate max 2 columns
  maxcols=$(awk 'NF>max{max=NF}END{print max+0}' "$out")
  if (( maxcols > 2 )); then
    awk '{print $1"\t"$2}' "$out" > "${out}.tmp" && mv "${out}.tmp" "$out"
    echo "Warning: truncated $(basename "$out") to 2 columns (was ${maxcols})." >&2
  fi

  echo "Wrote: $(basename "$out")"
done

echo "All subsection files created in ${SECTIONS_DIR}"
