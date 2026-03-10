Write-Host "Defining and enabling Kapacitor task 'cpu_alert'..."

# Ensure Kapacitor is running
$up = @('docker','compose','up','-d','kapacitor')
Write-Host "Running: " ($up -join ' ')
$procUp = Start-Process -FilePath $up[0] -ArgumentList ($up[1..$up.Length]) -Wait -NoNewWindow -PassThru
if ($procUp.ExitCode -ne 0) {
  Write-Error "Failed to start Kapacitor (exit $($procUp.ExitCode))"
  exit $procUp.ExitCode
}

# Define and enable the task from the mounted TICKscript
$define = @(
  'docker','compose','exec','kapacitor',
  'bash','-lc',
  'cat /kapacitor/tasks/cpu_alert.tick | kapacitor define cpu_alert -type batch -tick - && kapacitor enable cpu_alert'
)
Write-Host "Running: " ($define -join ' ')
$procDef = Start-Process -FilePath $define[0] -ArgumentList ($define[1..$define.Length]) -Wait -NoNewWindow -PassThru
if ($procDef.ExitCode -ne 0) {
  Write-Error "Failed to define/enable Kapacitor task (exit $($procDef.ExitCode))"
  exit $procDef.ExitCode
}

# List tasks as confirmation
$list = @('docker','compose','exec','kapacitor','kapacitor','list','tasks')
Write-Host "Running: " ($list -join ' ')
$procList = Start-Process -FilePath $list[0] -ArgumentList ($list[1..$list.Length]) -Wait -NoNewWindow -PassThru
if ($procList.ExitCode -ne 0) {
  Write-Error "Failed to list Kapacitor tasks (exit $($procList.ExitCode))"
  exit $procList.ExitCode
}

Write-Host "Kapacitor task 'cpu_alert' enabled and listed successfully."