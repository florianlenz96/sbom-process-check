# sanitize-html Docker Demo (SBOM + Grype)

This repository is a minimal, reproducible security demo:
- a deliberately vulnerable app variant
- a fixed app variant
- SBOM generation and vulnerability scanning
- manual `jq` checks to explain what was found

The goal is to show that an app can look functional while still containing CVEs, and to verify that your DevSecOps gate actually catches them.

## Local commands

```bash
make vuln
make sbom
make scan
```

Switch to fixed:

```bash
make fixed
make sbom
make scan
```

Cleanup:

```bash
make down
make clean
```

## Manual verification with jq

All commands below read:

```bash
artifacts/demo.grype.json
```

Count all findings:

```bash
jq '[.matches[]] | length' artifacts/demo.grype.json
```

Count Critical + High findings:

```bash
jq -r '
  [.matches[]
   | select(.vulnerability.severity == "Critical" or .vulnerability.severity == "High")]
  | length
' artifacts/demo.grype.json
```

Show one concrete finding:

```bash
jq -r '
  .matches
  | map(select(.vulnerability.severity == "Critical" or .vulnerability.severity == "High"))
  | .[0]
  | {
      package: .artifact.name,
      version: .artifact.version,
      cve: .vulnerability.id,
      severity: .vulnerability.severity,
      fix_versions: .vulnerability.fix.versions
    }
' artifacts/demo.grype.json
```

Focus on sanitize-html:

```bash
jq -r '
  .matches[]
  | select(.artifact.name == "sanitize-html")
  | {
      package: .artifact.name,
      version: .artifact.version,
      cve: .vulnerability.id,
      severity: .vulnerability.severity,
      fix_versions: .vulnerability.fix.versions
    }
' artifacts/demo.grype.json
```

## Harmless local XSS PoC (presentation only)

Use this input in the app text box:

```text
<<img src=x onerror=alert('demo')>img src=x onerror=alert('demo')>
```

This is only for a local, controlled demonstration in your own browser.

## GitHub Actions canary (fails on purpose for vuln mode)

This repo includes `.github/workflows/devsecops-canary.yml`.

It runs the vulnerable variant and fails if **any Critical or High findings** are present.  
That is intentional: it is a canary to validate that your DevSecOps pipeline really triggers on known-bad inputs.

## Reusing this in your own DevSecOps pipeline

Use this sample as a pipeline health check:

1. Build and scan the vulnerable demo image.
2. Enforce a fail gate (Critical/High > 0).
3. Confirm the pipeline fails.
4. Run the fixed variant and compare deltas.

If your pipeline does not fail for the vulnerable sample, your security gate is not wired correctly.
