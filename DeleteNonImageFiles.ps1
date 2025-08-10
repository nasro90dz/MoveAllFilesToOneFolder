<#
.SYNOPSIS
    Deletes all non-image files from a directory and its subdirectories.
.DESCRIPTION
    This script will recursively scan a folder and delete all files that are not common image file types,
    while preserving image files (like .jpg, .png, etc.) and the folder structure.
.NOTES
    File Name      : DeleteNonImageFiles.ps1
    Author         : Your Name
    Prerequisite   : PowerShell 5.1 or later
    Version        : 1.0
#>

# Define the image file extensions to keep
$imageExtensions = @('.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff', '.tif', '.webp', '.svg', '.raw', '.heic', '.heif')

# Prompt user for the target folder
$targetFolder = Read-Host "Enter the full path of the folder to clean (e.g., C:\MyImages)"

# Verify the folder exists
if (-not (Test-Path -Path $targetFolder -PathType Container)) {
    Write-Host "Error: The specified folder does not exist." -ForegroundColor Red
    exit
}

# Confirm with user
Write-Host "This will delete ALL non-image files in $targetFolder and its subfolders." -ForegroundColor Yellow
$confirmation = Read-Host "Are you sure you want to continue? (Y/N)"

if ($confirmation -ne 'Y' -and $confirmation -ne 'y') {
    Write-Host "Operation cancelled by user." -ForegroundColor Yellow
    exit
}

# Get all files recursively
$allFiles = Get-ChildItem -Path $targetFolder -File -Recurse

$deletedCount = 0
$skippedCount = 0

foreach ($file in $allFiles) {
    # Check if the file extension is in our image extensions list (case insensitive)
    if ($imageExtensions -contains $file.Extension.ToLower()) {
        $skippedCount++
        Write-Host "Keeping image file: $($file.FullName)" -ForegroundColor Green
    }
    else {
        try {
            Remove-Item -Path $file.FullName -Force
            $deletedCount++
            Write-Host "Deleted: $($file.FullName)" -ForegroundColor Red
        }
        catch {
            Write-Host "Error deleting $($file.FullName): $_" -ForegroundColor Yellow
        }
    }
}

# Display summary
Write-Host "`nOperation completed." -ForegroundColor Cyan
Write-Host "Files deleted: $deletedCount" -ForegroundColor Red
Write-Host "Image files preserved: $skippedCount" -ForegroundColor Green