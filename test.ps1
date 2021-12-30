# pabot --processes 10 -d E:/Automation-Xteam/report/X-TEAM/smoke-test-live/78 -r fe55d981-9f24-4da2-840d-ff2048ebda70 --variable env:default --include smokeANDlive Tests
${command} = "java -Xmx5G -Xms2G -jar xteam_utilities.jar E:/Automation-Xteam/report/X-TEAM/system-test-dev/43/output.xml E:/Automation-Xteam/report/X-TEAM/system-test-dev/43/output.json"
Write-Host $command0
Invoke-Expression -Command $command
