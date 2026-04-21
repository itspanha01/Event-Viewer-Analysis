$keywords = "credentials", "passwords", "keys", "confidential"
$extensions = ".txt", ".xlsx", ".csv", ".pdf"
$found = @()
$count = 1
foreach ($word in $keywords) {
    foreach ($x in $extensions) {
        $item = "$word$x"
        if (Test-Path ".\$item") {
                $found += "$item"
        }
    }
}

foreach ($item in $found) {
    Write-Host "[$count] Items found : $item "
    $count += 1
}
Write-Host "Total items scanned: $count items"
