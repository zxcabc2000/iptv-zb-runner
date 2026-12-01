#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: setup-runtime.sh REQUIREMENTS_FILE VENV_PATH" >&2
  exit 2
fi

REQUIREMENTS_FILE="$1"
VENV_PATH="$2"
RUNTIME_TAG="runtime-v1.0.0"
ARCHIVE="iptv-runtime-ubuntu-24.04-x86_64.tar.gz"
BASE_URL="https://github.com/zxcabc2000/iptv-zb-runner/releases/download/${RUNTIME_TAG}"
WORK_DIR="${RUNNER_TEMP:-/tmp}/iptv-runtime-download"
RUNTIME_DIR="${RUNNER_TEMP:-/tmp}/iptv-runtime"

mkdir -p "$WORK_DIR"
curl --fail --location --silent --show-error "$BASE_URL/$ARCHIVE" -o "$WORK_DIR/$ARCHIVE"
curl --fail --location --silent --show-error "$BASE_URL/$ARCHIVE.sha256" -o "$WORK_DIR/$ARCHIVE.sha256"
(
  cd "$WORK_DIR"
  sha256sum --check "$ARCHIVE.sha256"
)

rm -rf "$RUNTIME_DIR"
mkdir -p "$RUNTIME_DIR"
tar -xzf "$WORK_DIR/$ARCHIVE" -C "$RUNTIME_DIR"

test -x "$RUNTIME_DIR/bin/ffmpeg"
test -x "$RUNTIME_DIR/bin/ffprobe"
echo "$RUNTIME_DIR/bin" >> "$GITHUB_PATH"
{
  echo "LD_LIBRARY_PATH=$RUNTIME_DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  echo "IPTV_RUNTIME_DIR=$RUNTIME_DIR"
} >> "$GITHUB_ENV"
export LD_LIBRARY_PATH="$RUNTIME_DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

python3.12 -m venv "$VENV_PATH"
"$VENV_PATH/bin/python" -m pip install --disable-pip-version-check --no-index \
  --find-links "$RUNTIME_DIR/wheelhouse" -r "$REQUIREMENTS_FILE"
echo "$VENV_PATH/bin" >> "$GITHUB_PATH"

echo "[runtime] FFmpeg: $("$RUNTIME_DIR/bin/ffmpeg" -version | head -n 1)"
echo "[runtime] FFprobe: $("$RUNTIME_DIR/bin/ffprobe" -version | head -n 1)"
echo "[runtime] Python dependencies installed offline into $VENV_PATH"
