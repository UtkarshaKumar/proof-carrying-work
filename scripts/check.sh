#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if grep -RInE '\b(sorry|admit)\b' --include='*.lean' .; then
  echo "Found an unfinished proof. Remove sorry or admit before treating the check as passing."
  exit 1
fi

lake build
