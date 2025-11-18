# AL File Organization Script
$sourceDir = "temp_extract"
$targetDir = "."

# Create folder structure if not exists
$folders = @("Codeunit", "Page", "PageExt", "Table", "TableExt", "Reports", "Enum", "PermissionSet", "XmlPort")
foreach ($folder in $folders) {
    if (!(Test-Path $folder)) {
        New-Item -ItemType Directory -Path $folder -Force
        Write-Host "Created folder: $folder"
    }
}

# Get all AL files from temp_extract
$alFiles = Get-ChildItem -Path $sourceDir -Filter "*.al" -File

Write-Host "Processing $($alFiles.Count) AL files..."

foreach ($file in $alFiles) {
    $content = Get-Content $file.FullName -Raw -ErrorAction SilentlyContinue
    if (!$content) { continue }
    
    $targetFolder = $null
    
    # Determine folder based on file content
    if ($content -match "^\s*(codeunit|Codeunit)\s+\d+") { $targetFolder = "Codeunit" }
    elseif ($content -match "^\s*(page|Page)\s+\d+") { $targetFolder = "Page" }
    elseif ($content -match "^\s*(pageextension|PageExtension)\s+\d+") { $targetFolder = "PageExt" }
    elseif ($content -match "^\s*(table|Table)\s+\d+") { $targetFolder = "Table" }
    elseif ($content -match "^\s*(tableextension|TableExtension)\s+\d+") { $targetFolder = "TableExt" }
    elseif ($content -match "^\s*(report|Report)\s+\d+") { $targetFolder = "Reports" }
    elseif ($content -match "^\s*(enum|Enum)\s+\d+") { $targetFolder = "Enum" }
    elseif ($content -match "^\s*(permissionset|PermissionSet)\s+") { $targetFolder = "PermissionSet" }
    elseif ($content -match "^\s*(xmlport|XmlPort)\s+\d+") { $targetFolder = "XmlPort" }
    
    if ($targetFolder) {
        $targetPath = Join-Path $targetFolder $file.Name
        
        # Check if file already exists in target
        if (Test-Path $targetPath) {
            Write-Host "File already exists, skipping: $($file.Name)" -ForegroundColor Yellow
        } else {
            Copy-Item $file.FullName $targetPath
            Write-Host "Moved $($file.Name) to $targetFolder/" -ForegroundColor Green
        }
    } else {
        Write-Host "Could not determine type for: $($file.Name)" -ForegroundColor Red
    }
}

# Handle RDL files
$rdlFiles = Get-ChildItem -Path $sourceDir -Filter "*.rdl" -File
foreach ($file in $rdlFiles) {
    $targetPath = Join-Path "Reports" $file.Name
    if (!(Test-Path $targetPath)) {
        Copy-Item $file.FullName $targetPath
        Write-Host "Moved $($file.Name) to Reports/" -ForegroundColor Green
    }
}

Write-Host "Organization complete!"
