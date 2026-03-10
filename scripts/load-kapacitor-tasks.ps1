Write-Host "Defining and enabling all Kapacitor TICKscripts in /kapacitor/tasks ..."

# Ensure Kapacitor is running
$up = @('docker','compose','up','-d','kapacitor')
Write-Host "Running: " ($up -join ' ')
$procUp = Start-Process -FilePath $up[0] -ArgumentList ($up[1..$up.Length]) -Wait -NoNewWindow -PassThru
if ($procUp.ExitCode -ne 0) {
  Write-Error "Failed to start Kapacitor (exit $($procUp.ExitCode))"
  exit $procUp.ExitCode
}

# Get list of .tick files inside the mounted folder and define tasks by filename
$tasks = @('cpu_alert','mem_alert','disk_alert')

foreach ($t in $tasks) {
  $cmd = @(
    'docker','compose','exec','kapacitor',
    'bash','-lc',
    "cat /kapacitor/tasks/$t.tick | kapacitor define $t -type batch -tick - && kapacitor enable $t"
  )
  Write-Host "Running: " ($cmd -join ' ')
  $proc = Start-Process -FilePath $cmd[0] -ArgumentList ($cmd[1..$cmd.Length]) -Wait -NoNewWindow -PassThru
  if ($proc.ExitCode -ne 0) {
    Write-Warning "Failed to define/enable task '$t' (exit $($proc.ExitCode))"
  }
}

# List tasks
$list = @('docker','compose','exec','kapacitor','kapacitor','list','tasks')
Write-Host "Running: " ($list -join ' ')
$procList = Start-Process -FilePath $list[0] -ArgumentList ($list[1..$list.Length]) -Wait -NoNewWindow -PassThru
if ($procList.ExitCode -ne 0) {
  Write-Warning "Failed to list Kapacitor tasks (exit $($procList.ExitCode))"
}

Write-Host "All example tasks processed."