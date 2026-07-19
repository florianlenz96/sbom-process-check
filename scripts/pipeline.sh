#!/usr/bin/env bash
set -euo pipefail

IMAGE_VULN="${IMAGE_VULN:-sanitize-demo:vuln}"
IMAGE_FIXED="${IMAGE_FIXED:-sanitize-demo:fixed}"
CONTAINER_NAME="${CONTAINER_NAME:-sanitize-demo}"
PORT="${PORT:-3000}"
ARTIFACT_DIR="${ARTIFACT_DIR:-artifacts}"
SBOM_FILE="${ARTIFACT_DIR}/demo.cdx.json"
REPORT_FILE="${ARTIFACT_DIR}/demo.grype.json"
STATE_FILE="${ARTIFACT_DIR}/state.env"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required tool: $1" >&2
    exit 1
  }
}

save_state() {
  mkdir -p "${ARTIFACT_DIR}"
  printf 'CURRENT_IMAGE=%s\n' "$1" > "${STATE_FILE}"
}

load_state_image() {
  if [[ -f "${STATE_FILE}" ]]; then
    # shellcheck disable=SC1090
    source "${STATE_FILE}"
    echo "${CURRENT_IMAGE}"
    return
  fi
  docker inspect --format='{{.Config.Image}}' "${CONTAINER_NAME}" 2>/dev/null || true
}

build_image() {
  local mode="$1"
  local image="$2"
  local sanitize_version="$3"
  local base_image="$4"

  need docker
  docker build \
    --build-arg SANITIZE_VERSION="${sanitize_version}" \
    --build-arg BASE_IMAGE="${base_image}" \
    -t "${image}" \
    -f demo-app/Dockerfile \
    .
  echo "Built image (${mode}): ${image}"
}

start_container() {
  local image="$1"
  need docker
  docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true
  docker run -d --name "${CONTAINER_NAME}" -p "${PORT}:3000" "${image}" >/dev/null
  save_state "${image}"
  echo "Demo is running: http://localhost:${PORT} (${image})"
}

case "${1:-}" in
  vuln)
    build_image "vuln" "${IMAGE_VULN}" "1.4.2" "node:16-alpine3.16"
    start_container "${IMAGE_VULN}"
    ;;
  fixed)
    build_image "fixed" "${IMAGE_FIXED}" "latest" "node:22-alpine3.22"
    start_container "${IMAGE_FIXED}"
    ;;
  down)
    need docker
    docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true
    echo "Container stopped."
    ;;
  sbom)
    need syft
    current_image="$(load_state_image)"
    [[ -n "${current_image}" ]] || { echo "No running container. Run: make vuln or make fixed"; exit 1; }
    mkdir -p "${ARTIFACT_DIR}"
    syft "${current_image}" -o cyclonedx-json="${SBOM_FILE}"
    echo "SBOM created: ${SBOM_FILE}"
    ;;
  scan)
    need grype
    [[ -f "${SBOM_FILE}" ]] || { echo "SBOM is missing. Run: make sbom"; exit 1; }
    grype "sbom:${SBOM_FILE}" -o json --file "${REPORT_FILE}" >/dev/null
    echo "Scan completed: ${REPORT_FILE}"
    ;;
  clean)
    rm -rf "${ARTIFACT_DIR}"
    echo "Artifacts removed."
    ;;
  *)
    echo "Usage: $0 {vuln|fixed|down|sbom|scan|clean}" >&2
    exit 1
    ;;
esac
