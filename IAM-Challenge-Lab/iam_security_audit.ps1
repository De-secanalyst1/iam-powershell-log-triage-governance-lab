Write-Host "=== 1. HR LEAVERS REQUIRING IMMEDIATE OFFBOARDING ===" -ForegroundColor Cyan
Import-Csv "hr_jml_feed.csv" | Where-Object { $_.Action -eq "Leaver" } | Format-Table -AutoSize

Write-Host "=== 2. STANDING (PERMANENT) PRIVILEGED ROLES ===" -ForegroundColor Yellow
Import-Csv "rbac_assignments.csv" | Where-Object { $_.AssignmentType -eq "Permanent" } | Format-Table -AutoSize

Write-Host "=== 3. STALE ACCOUNTS (> 90 DAYS INACTIVE) ===" -ForegroundColor Magenta
Import-Csv "rbac_assignments.csv" | Where-Object { [int]$_.LastSignInDaysAgo -gt 90 } | Format-Table -AutoSize

Write-Host "=== 4. HIGH-RISK & LEGACY AUTH SIGN-INS ===" -ForegroundColor Red
Import-Csv "signin_logs.csv" | Where-Object { $_.RiskLevel -eq "High" -or ($_.ClientApp -ne "Browser" -and $_.ClientApp -ne "Mobile Apps") } | Format-Table -AutoSize
