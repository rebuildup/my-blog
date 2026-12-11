#!/bin/sh
set -eu
cd "$(dirname "$0")"
inkscape 02-externalization-layer.svg --export-width=1800 --export-filename=../externalization-layer.png
inkscape 03-tastile-responsibility.svg --export-width=1800 --export-filename=../tastile-responsibility.png
