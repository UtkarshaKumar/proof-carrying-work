#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

lake build

axioms="$(lake env lean AxiomCheck.lean)"
echo "$axioms"

if ! echo "$axioms" | grep -Eq "depends on axioms: \[(propext|Classical\.choice|Quot\.sound)(, (propext|Classical\.choice|Quot\.sound))*\]|does not depend on any axioms"; then
  echo "Unexpected axiom dependency. Inspect AxiomCheck.lean before treating the proof as checked."
  exit 1
fi
