#!/bin/bash

# A script to create an HDR image from a set of JPEG exposures.
#
# This script uses the Hugin tools:
# - align_image_stack: To align the images, correcting for camera shake.
# - enfuse: To blend the aligned images into a single HDR image.
#
# Usage:
#   ./create_hdr.sh image1.jpg image2.jpg image3.jpg ...
#
# The script will produce an output file named 'hdr_output.tif'.

# --- Configuration ---

# Exit immediately if a command exits with a non-zero status.
set -e

# The name of the final HDR output file.
OUTPUT_FILE="hdr_output.tif"

# A prefix for the intermediate aligned image files.
ALIGNED_PREFIX="aligned_"

# --- Pre-flight Checks ---

# 1. Check if required tools are installed.
for tool in align_image_stack enfuse convert exiftool; do
  if ! command -v "$tool" &> /dev/null; then
    echo "Error: Required tool '$tool' is not installed or not in your PATH."
    exit 1
  fi
done

# 2. Check if at least two images were provided.
if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <image1.jpg> <image2.jpg> [image3.jpg ...]"
  echo "Error: You must provide at least two JPEG images."
  exit 1
fi

# --- Main Script ---

echo "Starting HDR creation process..."
echo "Input images: $@"

# Step 1: Align the input images.
# The '-a' flag sets the prefix for the output aligned TIFF files.
echo "Step 1/3: Aligning images..."
align_image_stack -a "${ALIGNED_PREFIX}" "$@"

# Step 2: Fuse the aligned images into an HDR image.
# 'enfuse' will take all files matching the pattern and blend them.
# The '--output' flag specifies the name of the final output file.
echo "Step 2/3: Fusing images into HDR..."
enfuse --output="${OUTPUT_FILE}" "${ALIGNED_PREFIX}"*.tif

# Step 3: Clean up the intermediate aligned files.
echo "Step 3/3: Cleaning up intermediate files..."
rm "${ALIGNED_PREFIX}"*.tif

OUTPUT_JPEG="${OUTPUT_FILE/tif/jpg}"
convert "${OUTPUT_FILE}" -quality 95 "${OUTPUT_JPEG}"
exiftool -tagsFromFile "$1" "${OUTPUT_JPEG}"

echo ""
echo "-------------------------------------"
echo "HDR image created successfully!"
echo "Output files: ${OUTPUT_FILE} ${OUTPUT_JPEG}"
echo "-------------------------------------"
