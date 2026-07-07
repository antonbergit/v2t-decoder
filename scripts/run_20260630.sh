#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
INPUT_DIR="${1:-$PROJECT_DIR/../20260630}"
TEMPLATE_CONFIG="$PROJECT_DIR/config.20260630.yaml"
TMP_DIR="$PROJECT_DIR/.tmp_20260630_configs"
OUTPUT_DIR="$PROJECT_DIR/output_20260630"
PYTHON_BIN="$PROJECT_DIR/.venv/bin/python"

if [[ ! -x "$PYTHON_BIN" ]]; then
  echo "[ERROR] Python venv not found: $PYTHON_BIN" >&2
  exit 1
fi

mkdir -p "$TMP_DIR" "$OUTPUT_DIR"

shopt -s nullglob
files=("$INPUT_DIR"/*.m4a)

if (( ${#files[@]} == 0 )); then
  echo "No .m4a files found in: $INPUT_DIR" >&2
  exit 1
fi

for audio_file in "${files[@]}"; do
  base_name="$(basename "${audio_file%.*}")"
  tmp_config="$TMP_DIR/${base_name}.yaml"

  sed \
    -e "s|^video_file:.*|video_file: $audio_file|" \
    -e "s|^output_dir:.*|output_dir: $OUTPUT_DIR|" \
    "$TEMPLATE_CONFIG" > "$tmp_config"

  echo "==> Transcribing: $audio_file"
  "$PYTHON_BIN" "$PROJECT_DIR/main.py" --config "$tmp_config"
done
