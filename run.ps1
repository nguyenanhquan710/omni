param (
	[Parameter(Mandatory=$true)][string]$report,
	[Parameter(Mandatory=$true)][string]$report_file,
	[Parameter(Mandatory=$true)][string]$env,
	[Parameter(Mandatory=$true)][string]$jobNumber,
	[Parameter(Mandatory=$true)][string]$jobName,
    [Parameter(Mandatory=$true)][string]$tag
)

New-Item -ItemType Directory -Force -Path reports/tag | Out-Null
Write-Host "RUN TAG: "$tag
Write-Host "----------------------------"

pabot -d $report/$tag -r $report_file -l log_$report_file --variable env:$env --include smoke --include $tag Tests