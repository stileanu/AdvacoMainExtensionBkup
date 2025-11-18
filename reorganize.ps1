# AL Project Reorganization Script
$sourcePath = "C:\Development\AdvacoMainExt\AdvacoExtension"
$targetPath = "C:\Development\AdvacoExt"

# Create target folders if they don't exist
$folders = @("Codeunit", "Page", "PageExt", "Table", "TablesExt", "Report", "Enum", "PermissionSet", "Xmlport", "Query", "Interface")
foreach ($folder in $folders) {
    New-Item -ItemType Directory -Force -Path "$targetPath\$folder" | Out-Null
}

# Get all AL files from source
$alFiles = Get-ChildItem -Path $sourcePath -Filter "*.al" -Recurse

Write-Host "Found $($alFiles.Count) AL files to process..."

foreach ($file in $alFiles) {
    # Read first few lines to determine object type
    $content = Get-Content $file.FullName -First 5 -ErrorAction SilentlyContinue
    $objectType = ""
    
    foreach ($line in $content) {
        if ($line -match "^\s*(codeunit|page|pageextension|table|tableextension|report|enum|permissionset|xmlport|query|interface)\s+", "IgnoreCase") {
            $objectType = $matches[1].ToLower()
            break
        }
    }
    
    # Determine target folder
    $targetFolder = switch ($objectType) {
        "codeunit" { "Codeunit" }
        "page" { "Page" }
        "pageextension" { "PageExt" }
        "table" { "Table" }
        "tableextension" { "TablesExt" }
        "report" { "Reports" }
        "enum" { "Enum" }
        "permissionset" { "PermissionSet" }
        "xmlport" { "Xmlport" }
        "query" { "Query" }
        "interface" { "Interface" }
        default { "Misc" }
    }
    
    if ($targetFolder -eq "Misc") {
        Write-Host "Unknown object type in: $($file.Name)"
        continue
    }
    
    # Create target directory
    $targetDir = Join-Path $targetPath $targetFolder
    New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
    
    # Copy file to target
    $targetFile = Join-Path $targetDir $file.Name
    Copy-Item $file.FullName $targetFile -Force
    Write-Host "Moved: $($file.Name) -> $targetFolder\"
}

Write-Host "Reorganization complete!"
