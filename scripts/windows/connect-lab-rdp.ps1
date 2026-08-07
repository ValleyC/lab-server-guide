[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Username,

    [ValidateRange(1024, 65535)]
    [int]$LocalPort = 13389
)

$ErrorActionPreference = 'Stop'
$server = '142.244.63.221'
$remoteRdpEndpoint = '127.0.0.1:3389'

if ([string]::IsNullOrWhiteSpace($Username)) {
    $Username = Read-Host 'Lab server username'
}

if ($Username -notmatch '^[A-Za-z_][A-Za-z0-9_-]*$') {
    throw 'Username contains unsupported characters.'
}

$ssh = Get-Command ssh.exe -ErrorAction SilentlyContinue
$mstsc = Get-Command mstsc.exe -ErrorAction SilentlyContinue

if (-not $ssh) {
    throw 'OpenSSH Client was not found. Install it from Windows Optional Features.'
}

if (-not $mstsc) {
    throw 'Remote Desktop Connection (mstsc.exe) was not found.'
}

# Binding the port momentarily provides a reliable preflight check without
# depending on elevated networking commands.
$portProbe = [System.Net.Sockets.TcpListener]::new(
    [System.Net.IPAddress]::Loopback,
    $LocalPort
)

try {
    $portProbe.Start()
}
catch {
    throw "Local port $LocalPort is already in use. Close the older tunnel or pass another port."
}
finally {
    $portProbe.Stop()
}

$sshArguments = @(
    '-o', 'ExitOnForwardFailure=yes'
    '-o', 'ServerAliveInterval=30'
    '-o', 'ServerAliveCountMax=3'
    '-N'
    '-L', "${LocalPort}:${remoteRdpEndpoint}"
    "${Username}@${server}"
)

Write-Host "Opening an SSH tunnel to ${server}."
Write-Host 'Approve the server fingerprint only if it matches the value in the repository guide.'
Write-Host 'Enter your own server password if SSH requests it; this script does not store credentials.'

$sshProcess = $null

try {
    $sshProcess = Start-Process `
        -FilePath $ssh.Source `
        -ArgumentList $sshArguments `
        -NoNewWindow `
        -PassThru

    $deadline = [DateTime]::UtcNow.AddSeconds(120)
    $tunnelReady = $false

    while ([DateTime]::UtcNow -lt $deadline) {
        $sshProcess.Refresh()
        if ($sshProcess.HasExited) {
            throw "SSH exited before the tunnel was ready (exit code $($sshProcess.ExitCode))."
        }

        $client = [System.Net.Sockets.TcpClient]::new()
        try {
            $attempt = $client.BeginConnect('127.0.0.1', $LocalPort, $null, $null)
            if ($attempt.AsyncWaitHandle.WaitOne(250) -and $client.Connected) {
                $client.EndConnect($attempt)
                $tunnelReady = $true
                break
            }
        }
        catch {
            # The SSH process may still be authenticating; retry until the deadline.
        }
        finally {
            $client.Dispose()
        }

        Start-Sleep -Milliseconds 500
    }

    if (-not $tunnelReady) {
        throw 'Timed out waiting for the SSH tunnel.'
    }

    Write-Host "Tunnel ready. Opening Remote Desktop at 127.0.0.1:${LocalPort}."
    Start-Process `
        -FilePath $mstsc.Source `
        -ArgumentList "/v:127.0.0.1:${LocalPort}", '/prompt' `
        -Wait
}
finally {
    if ($sshProcess) {
        $sshProcess.Refresh()
        if (-not $sshProcess.HasExited) {
            Stop-Process -Id $sshProcess.Id
            $sshProcess.WaitForExit()
        }
    }
}
