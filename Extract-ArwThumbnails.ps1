param(
    [Parameter(Mandatory=$true)][string]$Root
)

function Export-ExifBinary {
    param(
        [Parameter(Mandatory=$true)][string]$InputFile,
        [Parameter(Mandatory=$true)][string]$Tag,
        [Parameter(Mandatory=$true)][string]$OutputFile
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "exiftool"
    $psi.Arguments = "-b -$Tag `"$InputFile`""
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError  = $true
    $psi.CreateNoWindow = $true

    $p = New-Object System.Diagnostics.Process
    $p.StartInfo = $psi
    $null = $p.Start()

    $fs = [System.IO.File]::Create($OutputFile)
    try { $p.StandardOutput.BaseStream.CopyTo($fs) } finally { $fs.Close() }

    $p.WaitForExit()

    if ($p.ExitCode -ne 0) {
        Remove-Item -Force -ErrorAction SilentlyContinue $OutputFile
        return $false
    }

    if ((Test-Path $OutputFile) -and ((Get-Item $OutputFile).Length -ge 1024)) { return $true }

    Remove-Item -Force -ErrorAction SilentlyContinue $OutputFile
    return $false
}

if (-not (Get-Command exiftool -ErrorAction SilentlyContinue)) {
    throw "exiftool not found in PATH."
}

Get-ChildItem -Path $Root -Directory | ForEach-Object {
    $folderName = $_.Name
    $outJpg     = Join-Path $Root ($folderName + ".jpg")

    $arw = Get-ChildItem -Path $_.FullName -Filter *.ARW -File -Recurse -ErrorAction SilentlyContinue |
           Select-Object -First 1

    if (-not $arw) { return }
    if (Test-Path $outJpg) { return }

    $ok = Export-ExifBinary -InputFile $arw.FullName -Tag "PreviewImage" -OutputFile $outJpg
    if (-not $ok) { $ok = Export-ExifBinary -InputFile $arw.FullName -Tag "ThumbnailImage" -OutputFile $outJpg }
}
