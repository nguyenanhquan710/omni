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

$tags = [string]$tag
$tags = $tags.Replace(",","AND")
$tags = $tags.Replace(" ","AND")
$includeTags += " --include " + $tags

$html_file = $report_file.Substring($report_file.LastIndexOf("/"),$report_file.Length-1)

${command1} = "pabot --processes 5 -d "+ $report_file+" -r "+$html_file+" --variable env:"+$env+$includeTags+" Tests/"
Write-Host $command1
Invoke-Expression -Command $command1

${command2} = "pabot --processes 5 -d " +$report_file+" --rerunfailed "+$report_file+"/output.xml --output rerun.xml --variable env:"+$env+" Tests/"
Write-Host $command2
Invoke-Expression -Command $command2

${command3} = "rebot -d "+ $report_file+" -r "+$html_file+" --output output.xml --merge "+$report_file+"/output.xml "+$report_file+"/rerun.xml"
Write-Host $command3
Invoke-Expression -Command $command3

${command4} = "java -jar xteam_utilities.jar "+$report_file+"/output.xml "+ $report_file + "/output.json"
Write-Host $command4
Invoke-Expression -Command $command4