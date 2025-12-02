#!/bin/bash
# Create transaction bundles for loading resources into HAPI FHIR

cd /Users/danheslinga/smart-immunizations
OUTPUT_DIR="output"
BUNDLE_DIR="bundles-to-load"

rm -rf "$BUNDLE_DIR"
mkdir -p "$BUNDLE_DIR"

# Function to create a transaction bundle from glob patterns
create_bundle_from_pattern() {
  local bundle_name=$1
  local pattern=$2
  
  echo "Creating $bundle_name from pattern: $pattern"
  
  # Start the bundle
  cat > "$BUNDLE_DIR/$bundle_name" << 'BUNDLE_START'
{
  "resourceType": "Bundle",
  "type": "transaction",
  "entry": [
BUNDLE_START
  
  local first=true
  local count=0
  
  for file in $OUTPUT_DIR/$pattern; do
    if [ -f "$file" ]; then
      if [ "$first" = false ]; then
        echo "," >> "$BUNDLE_DIR/$bundle_name"
      fi
      first=false
      count=$((count + 1))
      
      # Get resource type and ID from the file
      local basename=$(basename "$file" .json)
      local resource_type=$(echo "$basename" | cut -d'-' -f1)
      local resource_id=$(echo "$basename" | cut -d'-' -f2-)
      
      # Add entry
      {
        echo '    {'
        echo '      "resource": '
        cat "$file"
        echo ','
        echo "      \"request\": {"
        echo "        \"method\": \"PUT\","
        echo "        \"url\": \"$resource_type/$resource_id\""
        echo '      }'
        echo -n '    }'
      } >> "$BUNDLE_DIR/$bundle_name"
    fi
  done
  
  # Close the bundle
  echo '
  ]
}' >> "$BUNDLE_DIR/$bundle_name"
  
  echo "  → Added $count resources"
}

# Bundle 1: CodeSystems
create_bundle_from_pattern "01-codesystems.json" "CodeSystem-IMMZ*.json"

# Bundle 2: ValueSets (all of them - it's fine for local)
create_bundle_from_pattern "02-valuesets.json" "ValueSet-*.json"

# Bundle 3: Base Libraries
echo "Creating 03-base-libraries.json..."
cat > "$BUNDLE_DIR/03-base-libraries.json" << 'EOF2'
{
  "resourceType": "Bundle",
  "type": "transaction",
  "entry": [
EOF2

first=true
for lib in IMMZCommon IMMZConcepts IMMZAgeConcepts IMMZEncounterElements WHOCommon WHOConcepts WHOElements; do
  file="$OUTPUT_DIR/Library-$lib.json"
  if [ -f "$file" ]; then
    [ "$first" = false ] && echo "," >> "$BUNDLE_DIR/03-base-libraries.json"
    first=false
    {
      echo '    {'
      echo '      "resource": '
      cat "$file"
      echo ','
      echo '      "request": {'
      echo '        "method": "PUT",'
      echo "        \"url\": \"Library/$lib\""
      echo '      }'
      echo -n '    }'
    } >> "$BUNDLE_DIR/03-base-libraries.json"
  fi
done

echo '
  ]
}' >> "$BUNDLE_DIR/03-base-libraries.json"

# Bundle 4: Measles Libraries
create_bundle_from_pattern "04-measles-libraries.json" "Library-*Measles*.json"

# Bundle 5: Other supporting Libraries (if needed)
create_bundle_from_pattern "05-other-libraries.json" "Library-IMMZD*.json"

# Bundle 6: ActivityDefinitions
create_bundle_from_pattern "06-activitydefinitions.json" "ActivityDefinition-*.json"

# Bundle 7: Measles PlanDefinitions
create_bundle_from_pattern "07-measles-plandefinitions.json" "PlanDefinition-*Measles*.json"

echo ""
echo "✅ Bundles created in $BUNDLE_DIR/"
ls -lh "$BUNDLE_DIR"

