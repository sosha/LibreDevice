$ErrorActionPreference = 'Continue'
$ports = @('COM6','COM7')
$serials = @{}
$bufs = @{}
foreach ($p in $ports) {
  try {
    $sp = [System.IO.Ports.SerialPort]::new($p, 921600, [System.IO.Ports.Parity]::None, 8, [System.IO.Ports.StopBits]::One)
    $sp.Handshake = [System.IO.Ports.Handshake]::None
    $sp.ReadTimeout = 200
    $sp.DtrEnable = $false
    $sp.RtsEnable = $false
    $sp.Open()
    $serials[$p] = $sp
    $bufs[$p] = [System.Collections.Generic.List[byte]]::new()
    Write-Output "OPENED $p @921600"
  } catch {
    Write-Output "FAILED $p : $($_.Exception.Message)"
  }
}
& "C:\Program Files\platform-tools\adb.exe" reboot
Write-Output "REBOOT ISSUED, capturing 35s..."
$deadline = (Get-Date).AddSeconds(35)
$tmp = @()
while ((Get-Date) -lt $deadline) {
  foreach ($p in @($serials.Keys)) {
    $sp = $serials[$p]
    try {
      $n = $sp.BytesToRead
      if ($n -gt 0) {
        $buf = New-Object byte[] $n
        $got = $sp.Read($buf, 0, $n)
        for ($i=0; $i -lt $got; $i++) { $bufs[$p].Add($buf[$i]) }
      }
    } catch {}
  }
  Start-Sleep -Milliseconds 100
}
foreach ($p in @($serials.Keys)) {
  $sp = $serials[$p]
  try { $sp.Close() } catch {}
  $bytes = $bufs[$p].ToArray()
  $out = "D:\Documents\LibreDevice\tmp\uart_$p.bin"
  [System.IO.File]::WriteAllBytes($out, $bytes)
  Write-Output "$p captured $($bytes.Length) bytes -> $out"
  if ($bytes.Length -gt 0) {
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    $preview = $text.Substring(0, [Math]::Min(3000, $text.Length))
    Write-Output "--- $p preview ---"
    Write-Output $preview
  }
}
Write-Output "CAPTURE_DONE"
