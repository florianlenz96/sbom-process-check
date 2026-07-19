SHELL := /bin/bash

IMAGE_VULN ?= sanitize-demo:vuln
IMAGE_FIXED ?= sanitize-demo:fixed
CONTAINER_NAME ?= sanitize-demo
PORT ?= 3000
ARTIFACT_DIR ?= artifacts

.PHONY: help vuln fixed down sbom scan clean

help:
	@echo "make vuln    - build + start vulnerable demo (bad base image + sanitize-html 1.4.2)"
	@echo "make fixed   - build + start fixed demo (better base image + latest sanitize-html)"
	@echo "make sbom    - create SBOM from current running image"
	@echo "make scan    - run Grype scan on SBOM"
	@echo "make down    - stop demo container"
	@echo "make clean   - remove local artifacts"

vuln:
	@scripts/pipeline.sh vuln

fixed:
	@scripts/pipeline.sh fixed

sbom:
	@scripts/pipeline.sh sbom

scan:
	@scripts/pipeline.sh scan

down:
	@scripts/pipeline.sh down

clean:
	@scripts/pipeline.sh clean
