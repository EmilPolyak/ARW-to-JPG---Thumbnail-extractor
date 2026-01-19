This tool utilizes exiftool.

Example usage:

copy the script to the location where exiftool.exe is: such as: C:\Program Files\UTILITIES\exiftool


Run this in PowerShell in Admin mode to place the script in the context menu of the Windows explorer.

$menuName = "Extract ARW thumbnails here"
$script   = "C:\Program Files\UTILITIES\exiftool\Extract-ArwThumbnails.ps1"

$baseKey = "HKLM:\Software\Classes\Directory\shell\ArwThumbExtract"

New-Item -Path $baseKey -Force | Out-Null
Set-ItemProperty -Path $baseKey -Name "(Default)" -Value $menuName
Set-ItemProperty -Path $baseKey -Name "Icon" -Value "powershell.exe"

New-Item -Path "$baseKey\command" -Force | Out-Null

$cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$script`" -Root `"%1`""
Set-ItemProperty -Path "$baseKey\command" -Name "(Default)" -Value $cmd
