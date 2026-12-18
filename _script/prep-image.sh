#! /usr/bin/env bash

# Removes metadata from image provided and converts to avif format

function usage() {
    echo "$0 <input image path> <output image path>"
    exit 1
}

if [ -z "$1" ] || [ -z "$2" ]; then
    usage
fi

ffmpeg -i "$1" -map_metadata -1 "$2"