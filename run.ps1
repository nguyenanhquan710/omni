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

${install} = "pip install robotframework-stringformat==0.4.7"
Write-Host $install
Invoke-Expression -Command $install
pip install robotframework-requests==0.4.7

${install1} = "pip list"
Write-Host $install1
Invoke-Expression -Command $install1
pip list

$tags = [string]$tag
$tags = $tags.Replace(",","AND")
$tags = $tags.Replace(" ","AND")
$includeTags += " --include " + $tags

$index = $report_file.LastIndexOf("/") + 1
$length = $report_file.Length-$index
$html_report_file =  $report_file.Substring($index,$length)

${command1} = "pabot --processes 5 -d "+ $report+ "/" + $report_file+" -r "+$html_report_file+" --variable env:"+$env+$includeTags+" Tests/"
Write-Host $command1
Invoke-Expression -Command $command1

${command2} = "pabot --processes 5 -d " +$report+ "/" + $report_file+" --rerunfailed "+$report+ "/" + $report_file+"/output.xml --output rerun.xml --variable env:"+$env+" Tests/"
Write-Host $command2
Invoke-Expression -Command $command2

${command3} = "rebot -d "+ $report+ "/" + $report_file+" -r "+$html_report_file+" --output output.xml --merge "+$report+ "/" + $report_file+"/output.xml "+$report+ "/" + $report_file+"/rerun.xml"
Write-Host $command3
Invoke-Expression -Command $command3

${command4} = "java -jar xteam_utilities.jar "+$report+ "/" + $report_file+"/output.xml "+ $report+ "/" + $report_file + "/output.json"
Write-Host $command4
Invoke-Expression -Command $command4