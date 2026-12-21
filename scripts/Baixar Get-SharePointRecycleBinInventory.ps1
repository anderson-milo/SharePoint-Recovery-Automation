# SharePoint Recovery Automation - read-only inventory example
# Requires PowerShell 7, PnP.PowerShell, site collection administrator access.
# Example:
# ./Get-SharePointRecycleBinInventory.ps1 -SiteUrl 'https://contoso.sharepoint.com/sites/demo' -ClientId 'YOUR-APP-ID' -OutputPath './inventory.csv'
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidatePattern('^https://[^/]+\.sharepoint\.com/(sites|teams)/[^/]+/?$')]
    [string]$SiteUrl,
    [Parameter(Mandatory=$true)]
    [guid]$ClientId,
    [string]$OutputPath = './recycle-bin-inventory.csv',
    [ValidateRange(1,100000)]
    [int]$RowLimit = 10000
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module -ListAvailable -Name PnP.PowerShell)) {
    throw 'PnP.PowerShell not installed. Install-Module PnP.PowerShell -Scope CurrentUser'
}
$connection = Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive -ReturnConnection
try {
    $inventory = foreach ($stage in @('FirstStage','SecondStage')) {
        $params = @{ Connection = $connection; RowLimit = $RowLimit; Includes = @('DeletedDate','DeletedByEmail','Size') }
        $params[$stage] = $true
        foreach ($item in @(Get-PnPRecycleBinItem @params)) {
            [pscustomobject]@{
                Stage = $stage
                Id = $item.Id
                Name = $item.LeafName
                OriginalDirectory = $item.DirName
                ItemType = $item.ItemType
                DeletedDate = $item.DeletedDate
                DeletedByEmail = $item.DeletedByEmail
                SizeBytes = $item.Size
            }
        }
    }
    $outputFile = [System.IO.Path]::GetFullPath($OutputPath)
    $folder = [System.IO.Path]::GetDirectoryName($outputFile)
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    if (@($inventory).Count -eq 0) {
        'Stage,Id,Name,OriginalDirectory,ItemType,DeletedDate,DeletedByEmail,SizeBytes' | Set-Content -LiteralPath $outputFile -Encoding utf8
    } else {
        $inventory | Export-Csv -LiteralPath $outputFile -NoTypeInformation -Encoding utf8
    }
    Write-Host "Inventory exported: $outputFile; items: $(@($inventory).Count)"
    if (@($inventory).Count -ge $RowLimit) { Write-Warning 'One or more stages may have reached the RowLimit. Verify completeness before relying on this inventory.' }
} finally {
    Disconnect-PnPOnline -Connection $connection -ErrorAction SilentlyContinue
}
