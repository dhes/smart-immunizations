#!/bin/bash
# Load test patients to HAPI FHIR server
# Usage: ./scripts/load-test-patients.sh [base-url]
# Default base-url: http://localhost:8080/fhir

set -e

BASE_URL="${1:-http://localhost:8080/fhir}"

echo "🚀 Loading test patients to HAPI FHIR server at $BASE_URL"
echo ""

# Check if test-patients directory exists
if [ ! -d "test-patients" ]; then
  echo "❌ test-patients directory not found. Run ./scripts/generate-test-patients.sh first"
  exit 1
fi

# Function to load a resource with PUT
load_resource() {
  local file=$1
  local resource_type=$(basename $(dirname "$file"))
  local resource_id=$(basename "$file" .json)

  echo "  Loading $resource_type/$resource_id..."

  curl -s -X PUT \
    "$BASE_URL/$resource_type/$resource_id" \
    -H "Content-Type: application/fhir+json" \
    -d @"$file" > /dev/null

  if [ $? -eq 0 ]; then
    echo "    ✅ $resource_type/$resource_id"
  else
    echo "    ❌ Failed to load $resource_type/$resource_id"
  fi
}

# Load all test patients
for patient_dir in test-patients/Measles*; do
  scenario=$(basename "$patient_dir")
  echo "📋 Loading scenario: $scenario"

  # Load Patient first
  if [ -d "$patient_dir/Patient" ]; then
    for file in "$patient_dir/Patient"/*.json; do
      load_resource "$file"
    done
  fi

  # Then load Immunizations
  if [ -d "$patient_dir/Immunization" ]; then
    for file in "$patient_dir/Immunization"/*.json; do
      load_resource "$file"
    done
  fi

  # Load any Observations
  if [ -d "$patient_dir/Observation" ]; then
    for file in "$patient_dir/Observation"/*.json; do
      load_resource "$file"
    done
  fi

  echo ""
done

echo "✅ All test patients loaded successfully!"
echo ""
echo "Verify with: curl -s '$BASE_URL/Patient?_summary=count'"
