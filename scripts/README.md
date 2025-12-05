# Testing Scripts

Scripts for generating and loading test patients for WHO SMART Immunizations testing.

## Prerequisites

```bash
# Install node dependencies (one time)
cd tools/node
npm install
cd ../..
```

## Workflow

### 1. Generate Test Patients

Generate FHIR resources from YAML test definitions:

```bash
./scripts/generate-test-patients.sh
```

This creates test patients in `test-patients/` directory with:
- Patient resources
- Immunization history (where applicable)
- Organized by scenario (Measles22.1, Measles23.3, etc.)

**Note:** Test patients use **relative dates** (e.g., "-12m" = 12 months ago), so they're regenerated daily to stay current.

### 2. Load Test Patients to HAPI FHIR

Load all generated test patients to your FHIR server:

```bash
# Default: http://localhost:8080/fhir
./scripts/load-test-patients.sh

# Custom server:
./scripts/load-test-patients.sh http://your-server:8080/fhir
```

### 3. Run $apply Tests

Use ThunderClient or curl to test PlanDefinition/$apply:

```bash
# Example: Test Measles23.3 (12mo patient - DUE for MCV1)
curl "http://localhost:8080/fhir/PlanDefinition/IMMZD18SMeaslesLowTransmission/\$apply?subject=Patient/Measles23.3"
```

## Test Scenarios

### Measles Low Transmission

| Scenario | Age | Vaccines | Expected Result |
|----------|-----|----------|-----------------|
| Measles22.1 | 1 day | None | Not due (too young) |
| Measles23.3 | 12 months | None | **DUE for MCV1** ⭐ |
| Measles24.3 | 12 months | Recent flu | Not due (4-week wait) |
| Measles25.2 | 13 months | Has MCV1 | Not due for MCV2 yet |
| Measles26.3 | 15 months | Has MCV1 | **DUE for MCV2** ⭐ |
| Measles27.3 | 15 months | MCV1 + recent flu | Not due (4-week wait) |
| Measles28.1 | 20 months | MCV1 + MCV2 | **Series complete** ✅ |

## Source Files

Test definitions are in YAML format:
- `input/tests/plandefinition/IMMZD2DTMeaslesLowTransmissionLogic/IMMZD2DTMeaslesLowTransmissionLogic.yaml`

## Generator Tool

The conversion is done by:
- `tools/node/makeExample.js` - Converts YAML → FHIR JSON

## Notes

- `test-patients/` directory is gitignored (regenerate as needed)
- Dates are calculated relative to "today" each time you regenerate
- Load scripts use PUT to allow idempotent reloading
