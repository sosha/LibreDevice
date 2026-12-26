param(
    [string]$File = "D:/Documents/LibreDevice/MT6795_phone_data/preloader_gionee6795_lwt_l1.bin"
)

$bytes = [System.IO.File]::ReadAllBytes($File)
Write-Output ("File: " + $File)
Write-Output ("Total size: 0x" + $bytes.Length.ToString("X") + " (" + $bytes.Length + " bytes)")
Write-Output ""

# Walk MMM block chain starting at 0
$off = 0
$i = 0
while ($off -lt [Math]::Min($bytes.Length - 8, 0x1000)) {
    if ($bytes[$off] -eq 0x4D -and $bytes[$off+1] -eq 0x4D -and $bytes[$off+2] -eq 0x4D) {
        $ver = $bytes[$off+3]
        $size = [BitConverter]::ToUInt16($bytes, $off+4)
        $type = [BitConverter]::ToUInt16($bytes, $off+6)
        Write-Output ("Block {0}: offset=0x{1:X4} magic=MMM ver=0x{2:X2} size=0x{3:X4} ({4}) type=0x{5:X4}" -f $i, $off, $ver, $size, $size, $type)
        if ($size -lt 8) {
            Write-Output ("  !! size < 8, invalid; stopping chain walk")
            break
        }
        $off += $size
        $i++
    } else {
        Write-Output ("Block chain ends at 0x{0:X4} (no MMM magic). First bytes: {1:X2} {2:X2} {3:X2} {4:X2}" -f $off, $bytes[$off], $bytes[$off+1], $bytes[$off+2], $bytes[$off+3])
        break
    }
}
Write-Output ""
Write-Output ("Total blocks walked: " + $i)
Write-Output ("End of chain at offset: 0x" + $off.ToString("X4"))
