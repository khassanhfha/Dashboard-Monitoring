# 1. Define your URLs and output path
$Urls = @(
    "https://google.com",
    "https://github.com"
    
)
$ReportPath = "$env:USERPROFILE\Desktop\URL_Status_Report.html"

# 2. Check each URL
$Results = foreach ($Url in $Urls) {
    try {
        $Response = Invoke-WebRequest -Uri $Url -Method Head -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
        [PSCustomObject]@{
            URL        = $Url
            Status     = "UP"
            StatusCode = $Response.StatusCode
            Message    = $Response.StatusDescription
        }
    }
    catch {
        $StatusCode = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { "N/A" }
        [PSCustomObject]@{
            URL        = $Url
            Status     = "DOWN"
            StatusCode = $StatusCode
            Message    = $_.Exception.Message
        }
    }
}

# 3. Define clean CSS styling
$HtmlHead = @"
<style>
    body { font-family: 'Segoe UI', Arial, sans-serif; margin: 30px; background-color: #f9f9f9; }
    h2 { color: #333; }
    p { color: #666; font-size: 14px; }
    table { border-collapse: collapse; width: 100%; background: white; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
    th, td { padding: 12px 15px; text-align: left; border-bottom: 1px solid #ddd; }
    th { background-color: #2c3e50; color: white; }
    tr.up { background-color: #e8f8f5; color: #1e8449; font-weight: bold; }
    tr.down { background-color: #fdedec; color: #c0392b; font-weight: bold; }
</style>
"@

# 4. Convert results to HTML and apply row colors
$Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$HtmlBody = $Results | ConvertTo-Html -Head $HtmlHead -PreContent "<h2>Website Uptime Report</h2><p>Generated on: $Timestamp</p>"

# Add CSS classes to rows based on status
$HtmlBody = $HtmlBody -replace '<tr><td>(.*?)</td><td>UP</td>', '<tr class="up"><td>$1</td><td>UP</td>'
$HtmlBody = $HtmlBody -replace '<tr><td>(.*?)</td><td>DOWN</td>', '<tr class="down"><td>$1</td><td>DOWN</td>'

# 5. Save the file and open it
$HtmlBody | Out-File -FilePath $ReportPath -Encoding UTF8
Invoke-Item $ReportPath
