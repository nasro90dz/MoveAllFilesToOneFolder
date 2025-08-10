<#
.SYNOPSIS
    Moves all files to one folder AND removes empty subfolders
#>

# [Previous code remains the same until the summary section]

# Add this AFTER the move operation completes (before the summary):
Write-Host "`nCleaning up empty folders..." -ForegroundColor Cyan
$emptyFolders = Get-ChildItem -Path $sourceFolder -Directory -Recurse | 
                Where-Object { $_.GetFiles().Count -eq 0 -and $_.GetDirectories().Count -eq 0 }

$emptyFolders | ForEach-Object {
    try {
        Remove-Item -Path $_.FullName -Force
        Write-Host "Deleted empty folder: $($_.FullName)" -ForegroundColor DarkGray
    } catch {
        Write-Host "Failed to delete folder $($_.FullName): $_" -ForegroundColor Red
    }
}

# [Continue with original summary]