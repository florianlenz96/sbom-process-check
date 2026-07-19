# sanitize-html Docker Demo (SBOM + Grype)
 
Ziel: In wenigen Schritten zeigen, dass eine App **funktioniert**, aber trotzdem CVEs hat — und dass ein Fix im Scan sichtbar wird.

## Kommandos

```bash
make vuln
make sbom
make scan
```

Dann Fix-Variante:

```bash
make fixed
make sbom
make scan
```

## Manuelle Verify-Analyse mit jq

Gesamtzahl:

```bash
jq '[.matches[]] | length' artifacts/demo.grype.json
```

Critical/High:

```bash
jq -r '
  [.matches[]
   | select(.vulnerability.severity == "Critical" or .vulnerability.severity == "High")]
  | length
' artifacts/demo.grype.json
```

Ein konkretes Finding:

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

Gezielt `sanitize-html` anschauen:

```bash
jq -r '
  .matches[]
  | select(.artifact.name == "sanitize-html" and .vulnerability.id == "GHSA-3j7m-hmh3-9jmp")
  | {
      package: .artifact.name,
      version: .artifact.version,
      cve: .vulnerability.id,
      severity: .vulnerability.severity,
      fix_versions: .vulnerability.fix.versions
    }
' artifacts/demo.grype.json
```

## Harmloser lokaler XSS-PoC für die Vorführung

In der Demo-App in das Textfeld eingeben:

```text
<<img src=x onerror=alert('demo')>img src=x onerror=alert('demo')>
```

Die Seite rendert den sanitisierten Output sichtbar.  
Damit kannst du lokal zeigen, warum die Sanitizer-Version relevant ist.

## In eigene Pipeline übernehmen (DevSecOps-Check)

Du kannst diese App als Canary-Check in CI nutzen:

1. Demo-Image bauen (`vuln` oder `fixed`)
2. SBOM erzeugen (Syft)
3. Scannen (Grype)
4. Gate mit `jq` definieren (z. B. blocken bei Critical/High oder bei bestimmten CVEs)