$ErrorActionPreference = "Stop"

$dir = "$env:LOCALAPPDATA\Programs\musikcube"
if (Test-Path "$dir\musikcube.exe") { return }

$asset = (Invoke-RestMethod "https://api.github.com/repos/clangen/musikcube/releases/latest").assets `
    | Where-Object name -like "*_win64.zip" | Select-Object -First 1
$zip = Join-Path $env:TEMP $asset.name
try {
    Invoke-WebRequest $asset.browser_download_url -OutFile $zip
    Expand-Archive $zip -DestinationPath $dir -Force
}
finally { Remove-Item $zip -Force -ErrorAction SilentlyContinue }

$path = [Environment]::GetEnvironmentVariable("Path", "User")
if (($path -split ';') -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", "$path;$dir", "User")
}
Write-Host "musikcube installed to $dir"
