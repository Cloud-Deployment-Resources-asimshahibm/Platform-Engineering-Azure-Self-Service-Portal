# ${{ values.name }}

${{ values.description }}

Created from the **New Python service** golden path. CI (`.github/workflows/ci.yml`) runs secret scanning, tests, SAST,
dependency audit, Dockerfile lint, scans the image before push, generates an SBOM, signs the image and opens a GitOps PR.
