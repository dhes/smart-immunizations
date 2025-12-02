#!/bin/bash
# Load transaction bundles to HAPI FHIR server

SERVER="${FHIR_SERVER:-http://localhost:8080/fhir}"
BUNDLE_DIR="bundles-to-load"

echo "Loading resources to: $SERVER"
echo "=========================================="
echo ""

if [ ! -d "$BUNDLE_DIR" ]; then
  echo "❌ $BUNDLE_DIR not found. Run ./create-load-bundles-v2.sh first"
  exit 1
fi

# Check if server is up
if ! curl -s -f "$SERVER/metadata" > /dev/null 2>&1; then
  echo "❌ FHIR server not responding at $SERVER"
  echo "   Make sure your HAPI FHIR server is running"
  exit 1
fi

echo "✅ Server is responding"
echo ""

# Load bundles in order
for bundle in "$BUNDLE_DIR"/*.json; do
  bundle_name=$(basename "$bundle")
  echo "📦 Loading $bundle_name..."
  
  response=$(curl -s -w "\n%{http_code}" -X POST "$SERVER" \
    -H "Content-Type: application/fhir+json" \
    --data-binary @"$bundle")
  
  http_code=$(echo "$response" | tail -n 1)
  body=$(echo "$response" | sed '$d')
  
  if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ]; then
    # Count successful entries
    success_count=$(echo "$body" | jq -r '.entry[]? | select(.response.status | startswith("20")) | .response.status' 2>/dev/null | wc -l)
    echo "   ✅ Success! ($success_count resources loaded)"
  else
    echo "   ❌ Failed with HTTP $http_code"
    echo "$body" | jq -r '.issue[]?.diagnostics' 2>/dev/null || echo "$body"
  fi
  echo ""
done

echo "=========================================="
echo "🎉 Loading complete!"
echo ""
echo "Verify loaded resources:"
echo "  curl $SERVER/CodeSystem?_summary=count"
echo "  curl $SERVER/ValueSet?_summary=count"
echo "  curl $SERVER/Library?_summary=count"
echo "  curl $SERVER/PlanDefinition?_summary=count"

