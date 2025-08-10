<#
.SYNOPSIS
    Moves all files from subfolders into a single destination folder.
.DESCRIPTION
    This script collects all files from all subfolders of the specified source folder
    and moves them to the destination folder, automatically renaming duplicates.
.NOTES
    File Name: MoveAllFilesToOneFolder.ps1
#>

# Prompt for source folder
$sourceFolder = Read-Host "Enter the FULL PATH of the source folder (with subfolders containing files)"
$destinationFolder = Read-Host "Enter the FULL PATH of the destination folder"

# Verify folders exist
if (-not (Test-Path -Path $sourceFolder -PathType Container)) {
    Write-Host "Source folder does not exist!" -ForegroundColor Red
    exit
}

# Create destination folder if it doesn't exist
if (-not (Test-Path -Path $destinationFolder -PathType Container)) {
    New-Item -ItemType Directory -Path $destinationFolder | Out-Null
}

# Get all files from all subfolders
$allFiles = Get-ChildItem -Path $sourceFolder -File -Recurse

$movedCount = 0
$renamedCount = 0
$skippedCount = 0

foreach ($file in $allFiles) {
    $destinationPath = Join-Path -Path $destinationFolder -ChildPath $file.Name
    $originalDestination = $destinationPath
    
    # Handle duplicate filenames
    $counter = 1
    while (Test-Path -Path $destinationPath) {
        $nameWithoutExt = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
        $ext = [System.IO.Path]::GetExtension($file.Name)
        $destinationPath = Join-Path -Path $destinationFolder -ChildPath "${nameWithoutExt}_$counter$ext"
        $counter++
    }

    try {
        Move-Item -Path $file.FullName -Destination $destinationPath -Force
        if ($originalDestination -ne $destinationPath) {
            Write-Host "Moved and renamed: $($file.Name) -> $(Split-Path $destinationPath -Leaf)" -ForegroundColor Yellow
            $renamedCount++
        } else {
            Write-Host "Moved: $($file.Name)" -ForegroundColor Green
        }
        $movedCount++
    } catch {
        Write-Host "Failed to move $($file.FullName): $_" -ForegroundColor Red
        $skippedCount++
    }
}

# Summary
Write-Host "`nOperation completed:" -ForegroundColor Cyan
Write-Host "Total files moved: $movedCount" -ForegroundColor Green
Write-Host "Files renamed due to conflicts: $renamedCount" -ForegroundColor Yellow
Write-Host "Files skipped: $skippedCount" -ForegroundColor Gray