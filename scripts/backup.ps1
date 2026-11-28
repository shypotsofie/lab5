param(
    [string]$SourceDir = "input",
    [string]$OutputDir = "output_ps"
)

$ErrorActionPreference = "Stop"

$BackupDir  = Join-Path $OutputDir "backup"
$LogDir     = Join-Path $BackupDir "logs"
$TextDir    = Join-Path $BackupDir "text"
$DataDir    = Join-Path $BackupDir "data" # Самостійна модифікація
$ArchiveDir = Join-Path $OutputDir "archive"
$LogFile    = Join-Path $OutputDir "automation.log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "$timestamp $Message"
    Write-Host $line
    Add-Content -Path $LogFile -Value $line
}

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
New-Item -ItemType Directory -Force -Path $TextDir | Out-Null
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
New-Item -ItemType Directory -Force -Path $ArchiveDir | Out-Null

if (-not (Test-Path -Path $SourceDir -PathType Container)) {
    Write-Log "ERROR Source directory does not exist: $SourceDir"
    exit 1
}

$count = 0
try {
    Get-ChildItem -Path $SourceDir -File |
        Where-Object { $_.Extension.ToLower() -in @(".log", ".txt", ".csv") } |
        ForEach-Object {
            $destination = switch ($_.Extension.ToLower()) {
                ".log" { $LogDir }
                ".txt" { $TextDir }
                ".csv" { $DataDir } # Самостійна модифікація
            }
            Copy-Item -Path $_.FullName -Destination $destination -Force
            Write-Log "COPIED $($_.Name) -> $destination"
            $script:count++
        }

    $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $archive = Join-Path $ArchiveDir "backup_$stamp.zip"
    Compress-Archive -Path (Join-Path $BackupDir "*") -DestinationPath $archive -Force
    Write-Log "ARCHIVE $archive"
    Write-Log "DONE Files copied: $count"
    exit 0
}
catch {
    Write-Log "ERROR $($_.Exception.Message)"
    exit 2
}