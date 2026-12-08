# Governed local knowledge retrieval

A small PowerShell example of a policy-filtered document read. It uses synthetic files and requires no model, MCP server, credentials, or network access.

## Run

```powershell
.\Test-SyntheticRetrieval.ps1
.\Invoke-SyntheticRetrieval.ps1 -RelativePath runbooks/service-restart.md
```

The test checks a cited read, a known missing record outside the published view, an explicit exclusion of a fixture that exists on disk, and invalid path rejection. The fixture corpus and policy are local inputs. This example demonstrates retrieval behavior and omits the deployed lab's ingestion, publication, audit, and recovery machinery.
