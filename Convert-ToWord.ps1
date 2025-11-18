# PowerShell script to convert Markdown to Word document
try {
    Write-Host "Starting Word application..."
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    
    Write-Host "Creating new document..."
    $doc = $word.Documents.Add()
    
    Write-Host "Reading markdown content..."
    $content = Get-Content 'USER_GUIDE.md' -Raw -Encoding UTF8
    
    # Clean up markdown formatting for better Word compatibility
    $content = $content -replace '# ', ''
    $content = $content -replace '## ', ''
    $content = $content -replace '### ', ''
    $content = $content -replace '\*\*(.*?)\*\*', '$1'
    $content = $content -replace '\*(.*?)\*', '$1'
    $content = $content -replace '`(.*?)`', '$1'
    
    Write-Host "Adding content to document..."
    $doc.Content.Text = $content
    
    # Apply some basic formatting
    $doc.Range().Font.Name = "Calibri"
    $doc.Range().Font.Size = 11
    
    $docPath = Join-Path (Get-Location) "USER_GUIDE.docx"
    Write-Host "Saving document to: $docPath"
    $doc.SaveAs2($docPath)
    
    Write-Host "Closing document..."
    $doc.Close()
    $word.Quit()
    
    Write-Host "Word document created successfully: USER_GUIDE.docx"
    
}
catch {
    Write-Error "Error creating Word document: $($_.Exception.Message)"
    if ($doc) { $doc.Close() }
    if ($word) { $word.Quit() }
}
finally {
    # Clean up COM objects
    if ($doc) { [System.Runtime.Interopservices.Marshal]::ReleaseComObject($doc) | Out-Null }
    if ($word) { [System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null }
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
}
