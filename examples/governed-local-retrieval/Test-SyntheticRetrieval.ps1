#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$read = Join-Path $PSScriptRoot 'Invoke-SyntheticRetrieval.ps1'
$allowed = & $read -RelativePath 'runbooks/service-restart.md'
if ($allowed.Status -ne 'SUCCESS' -or $allowed.Citation -cne 'runbooks/service-restart.md' -or
    $allowed.Content -notmatch 'Synthetic service restart') { throw 'Allowed read failed.' }

$missing = & $read -RelativePath 'runbooks/never-published.md'
if ($missing.Status -ne 'OUTSIDE_PUBLISHED_VIEW' -or $missing.PSObject.Properties['Content']) {
    throw 'Known-missing denial failed.'
}

if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'corpus/recovery-fixture.md') -PathType Leaf)) {
    throw 'Expected excluded fixture is absent.'
}
$excluded = & $read -RelativePath 'runbooks/recovery-fixture.md'
if ($excluded.Status -ne 'POLICY_DENIED' -or $excluded.PSObject.Properties['Content']) {
    throw 'Explicit exclusion failed.'
}

$invalid = & $read -RelativePath '../recovery-fixture.md'
if ($invalid.Status -ne 'INVALID_PATH' -or $invalid.PSObject.Properties['Content']) {
    throw 'Invalid path denial failed.'
}

'PASS: cited read, known-missing denial, explicit exclusion, invalid path denial.'
