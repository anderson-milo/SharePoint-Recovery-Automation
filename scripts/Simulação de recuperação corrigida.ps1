# SharePoint Recovery Automation
# Offline preflight of a recycle-bin CSV inventory. READ ONLY.
# Does not connect to SharePoint and does not restore files.
# Example: ./Test-SharePointRestore.ps1 -InventoryPath './inventory.csv' -ReportPath './restore-preview.csv'
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InventoryPath,
    [string]$ReportPath = './restore-preview.csv'
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $InventoryPath -PathType Leaf)) {
    throw "Inventory file not found: $InventoryPath"
}
$required = @('Stage','Id','Name','OriginalDirectory','ItemType','DeletedDate','DeletedByEmail','SizeBytes')
$header = Get-Content -LiteralPath $InventoryPath -TotalCount 1
if ([string]::IsNullOrWhiteSpace($header)) { throw 'Inventory CSV is empty.' }
$rows = @(Import-Csv -LiteralPath $InventoryPath)
# Check the CSV header even if there are no data rows.
$columns = @((($header | ConvertFrom-Csv -Header 'RawHeader').RawHeader -split ',' | ForEach-Object { $_.Trim().Trim('"') }))
$missing = @($required | Where-Object { $_ -notin $columns })
if ($missing.Count -gt 0) { throw "Missing columns: $($missing -join ', ')" }

$report = foreach ($row in $rows) {
    $issues = [System.Collections.Generic.List[string]]::new()
    $parsedId = [guid]::Empty
    if (-not [guid]::TryParse([string]$row.Id, [ref]$parsedId)) { $issues.Add('Invalid item ID') }
    if ([string]::IsNullOrWhiteSpace($row.Name)) { $issues.Add('Missing name') }
    if ([string]::IsNullOrWhiteSpace($row.OriginalDirectory)) { $issues.Add('Missing original directory') }
    if ($row.Stage -notin @('FirstStage','SecondStage')) { $issues.Add('Unknown recycle-bin stage') }
    $status = if ($issues.Count -eq 0) { 'RequiresOnlineValidation' } else { 'ReviewInventory' }
    [pscustomobject]@{
        Id = $row.Id
        Name = $row.Name
        OriginalDirectory = $row.OriginalDirectory
        Stage = $row.Stage
        Status = $status
        Notes = if ($issues.Count -eq 0) { 'Destination existence, permissions and conflicts NOT checked' } else { $issues -join '; ' }
    }
}

$fullPath = [System.IO.Path]::GetFullPath($ReportPath)
$directory = [System.IO.Path]::GetDirectoryName($fullPath)
if (-not (Test-Path -LiteralPath $directory)) {
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
}
if (@($report).Count -eq 0) {
    'Id,Name,OriginalDirectory,Stage,Status,Notes' | Set-Content -LiteralPath $fullPath -Encoding utf8
} else {
    $report | Export-Csv -LiteralPath $fullPath -NoTypeInformation -Encoding utf8
}
Write-Host "Offline preview complete. Records: $($rows.Count). Report: $fullPath"
Write-Warning 'No SharePoint connection was made. This is NOT a confirmation that items can be restored or that no conflicts exist.'
