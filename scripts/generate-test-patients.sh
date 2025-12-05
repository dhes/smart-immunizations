#!/bin/bash
# Generate test patients from YAML definitions
# Usage: ./scripts/generate-test-patients.sh

set -e

echo "🧬 Generating test patients from YAML definitions..."

# Measles Low Transmission test cases
node tools/node/makeExample.js \
  input/tests/plandefinition/IMMZD2DTMeaslesLowTransmissionLogic/IMMZD2DTMeaslesLowTransmissionLogic.yaml \
  test-patients

echo "✅ Generated test patients in test-patients/ directory"
echo ""
echo "Available test scenarios:"
echo "  - Measles22.1: 1 day old (too young for MCV1)"
echo "  - Measles23.3: 12 months old, no vaccines (DUE for MCV1) ⭐"
echo "  - Measles24.3: 12 months old, recent flu vaccine (NOT due)"
echo "  - Measles25.2: 13 months old, has MCV1 (NOT due for MCV2 yet)"
echo "  - Measles26.3: 15 months old, has MCV1 (DUE for MCV2) ⭐"
echo "  - Measles27.3: 15 months old, has MCV1 + recent flu (NOT due)"
echo "  - Measles28.1: 20 months old, series complete ✅"
echo ""
echo "To load to HAPI FHIR server, use scripts/load-test-patients.sh"
