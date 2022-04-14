param (
	[Parameter(Mandatory=$true)][string]$report,
	[Parameter(Mandatory=$true)][string]$report_file,
	[Parameter(Mandatory=$true)][string]$env,
	[Parameter(Mandatory=$true)][string]$store,
	[Parameter(Mandatory=$true)][string]$retry,
	[Parameter(Mandatory=$true)][string]$retry_interval,
	[Parameter(Mandatory=$true)][string]$thread_num,
	[Parameter(Mandatory=$true)][string]$jobNumber,
    [Parameter(Mandatory=$true)][string[]]$tag,
	[Parameter(Mandatory=$true)][string]$jobName,
	[Parameter(Mandatory=$true)][string]$xray_importer,
	[Parameter(Mandatory=$true)][string]$execution_id,
	[Parameter(Mandatory=$true)][string]$project_key
)

Write-Host "RUN TAG: "$tag
Write-Host "----------------------------"

$jenkinsJobName = $jobName.Replace("X-TEAM/","")

$tags = [string]$tag
$tags = $tags.Replace(",","AND")
$tags = $tags.Replace(" ","AND")
$includeTags += " --include " + $tags

$index = $report_file.LastIndexOf("/") + 1
$length = $report_file.Length-$index
$html_report_file =  $report_file.Substring($index,$length)

# ${command1} = "pabot --processes "+$thread_num+" -d "+ $report+"/"+$jobName+"/"+$jobNumber+" -r "+$html_report_file+" --variable env:"+$store+$includeTags+" --variable retry:"+$retry+" --variable retry_interval:"+$retry_interval+" Tests/"
${command1} = "robot -d "+ $report+"/"+$jobName+"/"+$jobNumber+" -r "+$html_report_file+" --variable env:"+$store+$includeTags+" --variable retry:"+$retry+" --variable retry_interval:"+$retry_interval+" Tests/"
Write-Host $command1
Invoke-Expression -Command $command1

get-content -Raw -Encoding utf8 $report/$jobName/$jobNumber/output.xml | % {$_ -replace "\<errors((.|\n)*)errors\>",""} |  Out-File $report/$jobName/$jobNumber/output_new.xml -Encoding utf8
Remove-Item $report/$jobName/$jobNumber/output.xml
Rename-Item -Path $report/$jobName/$jobNumber/output_new.xml -Newname $report/$jobName/$jobNumber/output.xml

${command2} = "pabot --processes "+$thread_num+" -d " +$report+"/"+$jobName+"/"+$jobNumber+" --rerunfailed "+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml --output rerun.xml --variable env:"+$store+" --variable retry:"+$retry+" --variable retry_interval:"+$retry_interval+" Tests/"
${command2} = "robot -d " +$report+"/"+$jobName+"/"+$jobNumber+" --rerunfailed "+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml --output rerun.xml --variable env:"+$store+" --variable retry:"+$retry+" --variable retry_interval:"+$retry_interval+" Tests/"
Write-Host $command2
Invoke-Expression -Command $command2

get-content -Raw -Encoding utf8 $report/$jobName/$jobNumber/rerun.xml | % {$_ -replace "\<errors((.|\n)*)errors\>",""} |  Out-File $report/$jobName/$jobNumber/rerun_new.xml -Encoding utf8
Remove-Item $report/$jobName/$jobNumber/rerun.xml
Rename-Item -Path $report/$jobName/$jobNumber/rerun_new.xml -Newname $report/$jobName/$jobNumber/rerun.xml

${command3} = "rebot -d "+ $report+"/"+$jobName+"/"+$jobNumber+" -r "+$html_report_file+" --output output.xml --merge "+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml "+$report+"/"+$jobName+"/"+$jobNumber+"/rerun.xml"
Write-Host $command3
Invoke-Expression -Command $command3

${command4} = "java -Dstore="+$store +" -Denvironment="+$env +" -Dreport=http://automation-xteam.kvpos.com/vm-test-x-team-win1-2012/"+$jobName+"/"+$jobNumber+"/"+$html_report_file+".html -Djobname="+$jenkinsJobName+" -jar xteam_utilities.jar "+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml "+$report+"/"+$jobName+"/"+$jobNumber+"/output.json"
Write-Host $command4
Invoke-Expression -Command $command4

if($xray_importer -eq "true"){
    if($execution_id -eq "new"){
        ${command5} = "java -DprojectKey="+$project_key+" -Dfile="+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml -jar xray_importer.jar"
        Write-Host $command5
        Invoke-Expression -Command $command5
    }else{
        ${command5} = "java -DprojectKey="+$project_key+ " -DtestExecKey="+$execution_id+" -Dfile="+$report+"/"+$jobName+"/"+$jobNumber+"/output.xml -jar xray_importer.jar"
        Write-Host $command5
        Invoke-Expression -Command $command5
    }
}else{
    Write-Host "Skip importing Xray"
}