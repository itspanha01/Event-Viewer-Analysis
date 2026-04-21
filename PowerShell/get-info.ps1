$keywords = "credentials", "passwords", "keys", "confidential"
$extensions = ".txt", ".xlsx", ".csv", ".pdf"
$found = @()
$count = 1
foreach ($word in $keywords) {
    foreach ($x in $extensions) {
        $item = "$word$x"
        $found += Get-ChildItem -Path ".\" -Filter $item -File -Recurse -ErrorAction SilentlyContinue
    }
}

foreach ($item in $found) {
    Write-Host "[$count] Items found : $item - path: $($item.Directory)"
    $count += 1
}
Write-Host "Total items scanned: $($count-1) items"
