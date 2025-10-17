#!/usr/bin/env bash
#
# fix_tiff_16bit
#
# Author: Niccolò Arecco
#
# Description:
#   This script fixes and converts raw TIFF files produced by iBrightTM Western Blot imaging systems 
#   (Thermo Fisher Scientific).
#   The iBright-generated TIFFs are poorly annotated and often lack complete headers, making them 
#   unreadable by many applications such as ImageLab (Bio-Rad) or ffmpeg. 
#   This script normalizes them into valid, standards-compliant TIFFs using `tiff2rgba`, converts 
#   them into 16-bit grayscale images with `ffmpeg`, and finally applies LZW compression via `tiffcp`.
#
# Dependencies:
#   - tiff2rgba   (libtiff)
#   - ffmpeg
#   - tiffcp      (libtiff)

set -e

show_help() {
    cat <<EOF
Usage: ./fix_tiff_16bit -i input.tif -o output.tif

Description:
  Normalizes and converts raw TIFFs from iBright into TIFFs readable by ImageLab.

Options:
  -i <file>   Input TIFF file (raw from iBright)
  -o <file>   Output TIFF file (16-bit grayscale, LZW-compressed)
  -h          Show this help message
EOF
}

# Parse arguments
while getopts "i:o:h" opt; do
    case $opt in
        i) INPUT="$OPTARG" ;;
        o) OUTPUT="$OPTARG" ;;
        h) show_help; exit 0 ;;
        *) show_help; exit 1 ;;
    esac
done

# Validate input
if [[ -z "$INPUT" ]]; then
    echo "Error: -i <input.tif> is required."
    echo "Use -h for help."
    exit 1
fi

if [[ ! -f "$INPUT" ]]; then
    echo "Error: input file '$INPUT' not found."
    exit 1
fi

# Default output if not provided
if [[ -z "$OUTPUT" ]]; then
    BASENAME="$(basename "$INPUT" .tif)"
    DIRNAME="$(dirname "$INPUT")"
    OUTPUT="${DIRNAME}/${BASENAME}_16bitLZW.tif"
fi

OUTDIR=$(dirname "$OUTPUT")
if [[ ! -d "$OUTDIR" ]]; then
    echo "Creating output directory '$OUTDIR'..."
    mkdir -p "$OUTDIR"
fi

# Check dependencies
for tool in tiff2rgba ffmpeg tiffcp; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: '$tool' is required but not installed."
        exit 1
    fi
done

TMP_NORM="$(dirname "$INPUT")/$(basename "$INPUT" .tif)_norm.tif"
TMP_GRAY="$(dirname "$INPUT")/$(basename "$INPUT" .tif)_gray16.tif"

# echo "Step 1: Normalizing TIFF structure..."
tiff2rgba "$INPUT" "$TMP_NORM"

# echo "Step 2: Converting to 16-bit grayscale..."
# If needing 8-bit conversion.
# ffmpeg -i "$TMP_NORM" -pix_fmt gray -vf "scale=in_color_matrix=bt709:out_range=full,negate" "$TMP_GRAY"
ffmpeg -i "$TMP_NORM" -pix_fmt gray16le -vf "scale=in_color_matrix=bt709:out_range=full,negate" "$TMP_GRAY"

# echo "Step 3: Applying LZW compression..."
tiffcp -c lzw "$TMP_GRAY" "$OUTPUT"

rm -f "$TMP_NORM" "$TMP_GRAY"

# echo "Done. Output saved to '$OUTPUT'."
