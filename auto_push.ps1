$file = "New9sectokenrefreshscenario.jmx"
$lastWrite = (Get-Item $file).LastWriteTime

Write-Host "Watching $file for changes... Press Ctrl+C to stop."

while ($true) {
    Start-Sleep -Seconds 3
    $currentWrite = (Get-Item $file).LastWriteTime
    if ($currentWrite -ne $lastWrite) {
        $lastWrite = $currentWrite
        Write-Host "Change detected! Pushing to GitHub..."
        git add $file
        git commit -m "Auto-update JMX script at $(Get-Date -Format 'HH:mm:ss')"
        git push origin main
        Write-Host "Pushed! Jenkins will auto-trigger within 1 minute."
    }
}