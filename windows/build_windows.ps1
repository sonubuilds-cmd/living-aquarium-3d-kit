# Run in PowerShell on Windows with .NET 10 SDK installed
$ErrorActionPreference = "Stop"
dotnet publish LivingAquarium.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o dist
Write-Host "Built standalone Windows executable in ./dist/LivingAquarium.exe"
