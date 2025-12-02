#!/bin/bash
# Create a single minimal bundle for Measles testing

cd /Users/danheslinga/smart-immunizations
OUTPUT_DIR="output"
BUNDLE_FILE="measles-minimal-bundle.json"

echo "Creating minimal Measles bundle..."

cat > "$BUNDLE_FILE" << 'BUNDLE_START'
{
  "resourceType": "Bundle",
  "type": "transaction",
  "entry": [
BUNDLE_START

first=true

# Helper function to add resource
add_resource() {
  local file=$1
  if [ -f "$OUTPUT_DIR/$file" ]; then
    [ "$first" = false ] && echo "," >> "$BUNDLE_FILE"
    first=false
    
    local basename=$(basename "$file" .json)
    local resource_type=$(echo "$basename" | cut -d'-' -f1)
    local resource_id=$(echo "$basename" | cut -d'-' -f2-)
    
    {
      echo '    {'
      echo '      "resource": '
      cat "$OUTPUT_DIR/$file"
      echo ','
      echo "      \"request\": {"
      echo "        \"method\": \"PUT\","
      echo "        \"url\": \"$resource_type/$resource_id\""
      echo '      }'
      echo -n '    }'
    } >> "$BUNDLE_FILE"
    return 0
  fi
  return 1
}

# 1. Essential CodeSystems
for cs in IMMZ.C IMMZ.D IMMZ.Z; do
  add_resource "CodeSystem-$cs.json"
done

# 2. Measles ValueSets + live vaccine VS
for file in "$OUTPUT_DIR"/ValueSet-*Measles*.json "$OUTPUT_DIR"/ValueSet-IMMZ.Z.*.json; do
  [ -f "$file" ] && add_resource "$(basename "$file")"
done

# 3. Base Libraries (dependencies)
for lib in IMMZCommon IMMZConcepts IMMZEncounterElements WHOCommon; do
  add_resource "Library-$lib.json"
done

# 4. Measles Libraries
for file in "$OUTPUT_DIR"/Library-*Measles*.json; do
  [ -f "$file" ] && add_resource "$(basename "$file")"
done

# 5. ActivityDefinition
add_resource "ActivityDefinition-IMMZD2DTMR.json"

# 6. Measles PlanDefinitions (just the two main ones)
add_resource "PlanDefinition-IMMZD18SMeaslesOngoingTransmission.json"
add_resource "PlanDefinition-IMMZD2DTMeaslesOngoingTransmission.json"

# Close bundle
echo '
  ]
}' >> "$BUNDLE_FILE"

echo "✅ Created $BUNDLE_FILE"
ls -lh "$BUNDLE_FILE"
echo ""
echo "To load:"
echo "  curl -X POST http://localhost:8080/fhir -H 'Content-Type: application/fhir+json' -d @$BUNDLE_FILE"

