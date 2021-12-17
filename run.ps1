param (
	[Parameter(Mandatory=$true)][string]$report,
	[Parameter(Mandatory=$true)][string]$report_file,
	[Parameter(Mandatory=$true)][string]$env,
	[Parameter(Mandatory=$true)][string]$jobNumber,
    [Parameter(Mandatory=$true)][string[]]$tag,
	[Parameter(Mandatory=$true)][string]$jobName
)

Write-Host "RUN TAG: "$tag
Write-Host "----------------------------"

$includeTags = ""
ForEach ($t in $tag) {
    $includeTags += " --include " + $t
}

${command0} = "Remove-Item –path "+$report+"/rerun –recurse"
Write-Host $command0
Invoke-Expression -Command $command0

${command1} = "pabot --processes 10 -d "+ $report+" --variable env:"+$env+$includeTags+" Tests/"
Write-Host $command1
Invoke-Expression -Command $command1

${command2} = "pabot --processes 10 -d " +$report+"/rerun --rerunfailed "+$report+"/output.xml --output rerun.xml --variable env:"+$env+" Tests/"
Write-Host $command2
Invoke-Expression -Command $command2

${command3} = "rebot -d "+ $report+" -r "+$report_file+" -l log_"+$report_file+" --output output.xml --merge "+$report+"/output.xml "+$report+"/rerun/rerun.xml"
Write-Host $command3
Invoke-Expression -Command $command3

${command4} = "java -jar xteam_utilities.jar "+$report+"/output.xml "+$report+"/"+$jobName+"/"+$jobNumber+"/output.json"
Write-Host $command4
Invoke-Expression -Command $command4