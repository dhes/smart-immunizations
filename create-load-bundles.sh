#!/bin/bash
# Create transaction bundles for loading resources into HAPI FHIR

OUTPUT_DIR="output"
BUNDLE_DIR="bundles-to-load"

mkdir -p "$BUNDLE_DIR"

# Function to create a transaction bundle from a list of files
create_bundle() {
  local bundle_name=$1
  shift
  local files=("$@")
  
  echo "Creating $bundle_name..."
  
  # Start the bundle
  echo '{
  "resourceType": "Bundle",
  "type": "transaction",
  "entry": [' > "$BUNDLE_DIR/$bundle_name"
  
  local first=true
  for file in "${files[@]}"; do
    if [ -f "$OUTPUT_DIR/$file" ]; then
      if [ "$first" = false ]; then
        echo "," >> "$BUNDLE_DIR/$bundle_name"
      fi
      first=false
      
      # Extract resource and wrap in entry
      echo '    {
      "resource": ' >> "$BUNDLE_DIR/$bundle_name"
      cat "$OUTPUT_DIR/$file" >> "$BUNDLE_DIR/$bundle_name"
      echo ',
      "request": {
        "method": "PUT",
        "url": "'$(basename "$file" .json | sed 's/^[^-]*-//')'"
      }
    }' >> "$BUNDLE_DIR/$bundle_name"
    fi
  done
  
  echo '
  ]
}' >> "$BUNDLE_DIR/$bundle_name"
}

# Bundle 1: CodeSystems (small, load first)
echo "=== Creating CodeSystem bundle ==="
create_bundle "01-codesystems-bundle.json" CodeSystem-*.json

# Bundle 2: ValueSets (can be large, split if needed)
echo "=== Creating ValueSet bundle ==="
create_bundle "02-valuesets-bundle.json" ValueSet-*.json

# Bundle 3: Base Libraries (dependencies)
echo "=== Creating base libraries bundle ==="
create_bundle "03-base-libraries-bundle.json" \
  Library-IMMZCommon.json \
  Library-IMMZConcepts.json \
  Library-IMMZAgeConcepts.json \
  Library-IMMZEncounterElements.json \
  Library-IMMZIndicatorCommon.json \
  Library-IMMZIndicatorElements.json \
  Library-IMMZVaccineLibrary.json \
  Library-WHOCommon.json \
  Library-WHOConcepts.json \
  Library-WHOElements.json

# Bundle 4: Measles Libraries
echo "=== Creating Measles libraries bundle ==="
create_bundle "04-measles-libraries-bundle.json" Library-*Measles*.json

# Bundle 5: ActivityDefinitions
echo "=== Creating ActivityDefinitions bundle ==="
create_bundle "05-activitydefinitions-bundle.json" ActivityDefinition-*.json

# Bundle 6: Measles PlanDefinitions
echo "=== Creating Measles PlanDefinitions bundle ==="
create_bundle "06-measles-plandefinitions-bundle.json" PlanDefinition-*Measles*.json

echo ""
echo "✅ Bundles created in $BUNDLE_DIR/"
ls -lh "$BUNDLE_DIR"
echo ""
echo "To load to your HAPI server:"
echo "  cd $BUNDLE_DIR"
echo "  for file in *.json; do"
echo "    curl -X POST http://localhost:8080/fhir -H 'Content-Type: application/fhir+json' -d @\$file"
echo "  done"
