#requires -Version 5.1
param([Parameter(Mandatory=$true)][string]$RelativePath)
$ErrorActionPreference = 'Stop'
$policy = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'policy.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($RelativePath -cnotmatch '^runbooks/[a-z0-9][a-z0-9-]*\.md$') {
    return [pscustomobject]@{Status='INVALID_PATH'}
}
if ($policy.excluded -ccontains $RelativePath) {
    return [pscustomobject]@{Status='POLICY_DENIED'}
}
$entry = $policy.allowed.PSObject.Properties | Where-Object Name -CEQ $RelativePath
if ($null -eq $entry) {
    return [pscustomobject]@{Status='OUTSIDE_PUBLISHED_VIEW'}
}
if ($entry.Value -cnotmatch '^[a-z0-9][a-z0-9-]*\.md$') {
    throw 'Invalid fixture mapping.'
}
$corpus = Get-Item -LiteralPath (Join-Path $PSScriptRoot 'corpus')
$file = Join-Path $corpus.FullName $entry.Value
if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
    return [pscustomobject]@{Status='FIXTURE_MISSING'}
}
if (($corpus.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
    ((Get-Item -LiteralPath $file).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    return [pscustomobject]@{Status='INVALID_PATH'}
}
[pscustomobject]@{
    Status = 'SUCCESS'
    Citation = $RelativePath
    Content = Get-Content -LiteralPath $file -Raw -Encoding UTF8
}
