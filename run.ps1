param (
    [string]$parallel = 10,
    [Parameter(Mandatory=$true)][string]$username,
    [Parameter(Mandatory=$true)][string]$headless_browser,
  	[Parameter(Mandatory=$true)][string]$remote,
	[Parameter(Mandatory=$true)][string]$report,
	[Parameter(Mandatory=$true)][string]$report_file,
    [Parameter(Mandatory=$true)][string]$tag,
	[Parameter(Mandatory=$true)][string]$use_profile,
	[Parameter(Mandatory=$true)][string]$browser,
	[Parameter(Mandatory=$true)][string[]]$retailer,
	[Parameter(Mandatory=$true)][string]$type
)
Write-Host "Running..."
Write-Host "Parallel: "$parallel
Write-Host "Account": $username
Write-Host "Retailer": $retailer
Write-Host "Headless Browser": $headless_browser
Write-Host "Remote: "$remote
Write-Host "Tags: "$tag


New-Item -ItemType Directory -Force -Path reports/tag | Out-Null
Write-Host "RUN TAG: "$tag
Write-Host "----------------------------"

pabot -d $report/$tag -r $report_file -l log_$report_file --variable env:default --include smoke --include live Tests