param(
    [string]$Org = "myorg",
    [string]$Bucket = "telegraf",
    [string]$Username = "kapacitor",
    [string]$Password = "kapacitor-password",
    [string]$TokenFile = "./influxdb2/influxdb2-admin-token"
)

Write-Host "Setting up InfluxDB v1 auth for Kapacitor..."

if (!(Test-Path -Path $TokenFile)) {
    Write-Error "Token file not found: $TokenFile"
    exit 1
}

$token = (Get-Content -Path $TokenFile -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($token)) {
    Write-Error "Token file is empty: $TokenFile"
    exit 1
}

Write-Host "Using org '$Org' and bucket '$Bucket'"

# Create v1 auth mapping for Kapacitor to query the bucket
$cmd = @(
    'docker', 'compose', 'exec', '-e', "INFLUX_TOKEN=$token", 'influxdb2',
    'influx', 'v1', 'auth', 'create',
    '--username', $Username,
    '--password', $Password,
    '--org', $Org,
    '--read-bucket', $Bucket
)

Write-Host "Running: " ($cmd -join ' ')

$process = Start-Process -FilePath $cmd[0] -ArgumentList ($cmd[1..$cmd.Length]) -Wait -NoNewWindow -PassThru

if ($process.ExitCode -ne 0) {
    Write-Error "Failed to create v1 auth mapping (exit $($process.ExitCode))"
    exit $process.ExitCode
}

Write-Host "Kapacitor v1 auth created successfully for user '$Username'"