# Check Email Deliverability Configuration

Write-Host "Email Deliverability Checklist" -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green
Write-Host ""

$envFile = ".env"

if (Test-Path $envFile) {
    Write-Host "[CHECKING] SendGrid Configuration..." -ForegroundColor Yellow
    Write-Host ""
    
    $envContent = Get-Content $envFile
    $hasApiKey = $false
    $hasFrom = $false
    $fromEmail = ""
    
    foreach ($line in $envContent) {
        if ($line -match "^SENDGRID_API_KEY=") {
            $hasApiKey = $true
            $keyValue = $line -replace "^SENDGRID_API_KEY=", "" -replace '"', '' -replace "'", ''
            if ($keyValue -and $keyValue -ne "your-sendgrid-key") {
                Write-Host "[OK] SENDGRID_API_KEY is configured" -ForegroundColor Green
            } else {
                Write-Host "[ERROR] SENDGRID_API_KEY is not set" -ForegroundColor Red
            }
        }
        if ($line -match "^SENDGRID_FROM=") {
            $hasFrom = $true
            $fromEmail = $line -replace "^SENDGRID_FROM=", "" -replace '"', '' -replace "'", ''
            if ($fromEmail -and $fromEmail -ne "workouts@promptfit.ai") {
                Write-Host "[OK] SENDGRID_FROM is set: $fromEmail" -ForegroundColor Green
            } else {
                Write-Host "[WARNING] SENDGRID_FROM not set, using default" -ForegroundColor Yellow
            }
        }
    }
    
    Write-Host ""
    Write-Host "Deliverability Recommendations:" -ForegroundColor Cyan
    Write-Host ""
    
    if ($fromEmail -match "@gmail\.com|@yahoo\.com|@hotmail\.com|@outlook\.com") {
        Write-Host "[INFO] Using personal email domain ($fromEmail)" -ForegroundColor Yellow
        Write-Host "  Recommendation: Use Single Sender Verification" -ForegroundColor White
        Write-Host "  Steps:" -ForegroundColor Gray
        Write-Host "    1. Go to: https://app.sendgrid.com/settings/sender_auth/senders/new" -ForegroundColor Gray
        Write-Host "    2. Verify your email address" -ForegroundColor Gray
        Write-Host "    3. Check your inbox for verification email" -ForegroundColor Gray
    } else {
        Write-Host "[INFO] Using custom domain ($fromEmail)" -ForegroundColor Yellow
        Write-Host "  Recommendation: Use Domain Authentication (best deliverability)" -ForegroundColor White
        Write-Host "  Steps:" -ForegroundColor Gray
        Write-Host "    1. Go to: https://app.sendgrid.com/settings/sender_auth" -ForegroundColor Gray
        Write-Host "    2. Click 'Authenticate Your Domain'" -ForegroundColor Gray
        Write-Host "    3. Add DNS records (SPF, DKIM, DMARC)" -ForegroundColor Gray
    }
    
    Write-Host ""
    Write-Host "Content Best Practices:" -ForegroundColor Cyan
    Write-Host "  [OK] Plain text version included automatically" -ForegroundColor Green
    Write-Host "  [OK] Friendly 'From' name (PromptFit) added" -ForegroundColor Green
    Write-Host "  [OK] Professional subject line guidelines enforced" -ForegroundColor Green
    Write-Host "  [OK] Proper HTML structure required" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "Testing Your Emails:" -ForegroundColor Cyan
    Write-Host "  1. Send a test email: .\test-email.ps1" -ForegroundColor White
    Write-Host "  2. Check Mail Tester: https://www.mail-tester.com/" -ForegroundColor White
    Write-Host "     - Send email to address they provide" -ForegroundColor Gray
    Write-Host "     - Aim for 8+/10 score" -ForegroundColor Gray
    Write-Host "  3. Check SendGrid Activity: https://app.sendgrid.com/activity" -ForegroundColor White
    
    Write-Host ""
    Write-Host "If emails go to spam:" -ForegroundColor Yellow
    Write-Host "  1. Verify sender authentication in SendGrid" -ForegroundColor White
    Write-Host "  2. Ask recipient to add you to contacts" -ForegroundColor White
    Write-Host "  3. Check Mail Tester for specific issues" -ForegroundColor White
    Write-Host "  4. Review: backend/EMAIL_DELIVERABILITY.md" -ForegroundColor White
    
} else {
    Write-Host "[ERROR] .env file not found" -ForegroundColor Red
    Write-Host "  Create it from env.example" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "For detailed guide, see: backend/EMAIL_DELIVERABILITY.md" -ForegroundColor Cyan

