param(
    [string]$File = "D:/Documents/LibreDevice/MT6795_phone_data/preloader_gionee6795_lwt_l1.bin",
    [int]$Start = 0,
    [int]$Length = 256
)

$bytes = [System.IO.File]::ReadAllBytes($File)

Write-Output ("File: " + $File)
Write-Output ("Total size: " + $bytes.Length + " bytes")
Write-Output ("Dump range: 0x{0:X4} - 0x{1:X4}" -f $Start, ($Start + $Length - 1))
Write-Output ""

for ($off = $Start; $off -lt ($Start + $Length); $off += 16) {
    $chunk = $bytes[$off..([Math]::Min($off + 15, $bytes.Length - 1))]
    $hex = ($chunk | ForEach-Object { $_.ToString("X2") }) -join " "
    $ascii = -join ($chunk | ForEach-Object {
        if ($_ -ge 32 -and $_ -le 126) { [char]$_ } else { "." }
    })
    $pad = " " * (48 - $hex.Length)
    Write-Output ("{0:X8}  {1}{2} |{3}|" -f $off, $hex, $pad, $ascii)
}
