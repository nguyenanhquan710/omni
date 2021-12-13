param (
	[Parameter(Mandatory=$true)][string]$report,
	[Parameter(Mandatory=$true)][string]$report_file,
	[Parameter(Mandatory=$true)][string]$env,
	[Parameter(Mandatory=$true)][string]$jobNumber,
    [Parameter(Mandatory=$true)][string[]]$tags,
	[Parameter(Mandatory=$true)][string]$jobName,
)

New-Item -ItemType Directory -Force -Path reports/tag | Out-Null
Write-Host "RUN TAG: "$tag
Write-Host "----------------------------"

$includeTags = ""
ForEach ($tag in $tags) {
    $includeTags += " --include " + $tag
}

pabot -d $report --variable env:$env $includeTags Tests/
pabot -d $report/rerun --rerunfailed $report/output.xml --output rerun.xml --variable env:$env Tests/
rebot -d $report -r $report_file -l log_$report_file --output output.xml --merge results/output.xml results/rerun/rerun.xml

java -jar xteam_utilities.jar $report/output.xml $report_file/$jobName/$jobNumber/output.json
java -jar xteam_utilities.jar $report/output.xml log_$report_file/$jobName/$jobNumber/output.json