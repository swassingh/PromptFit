# Test Email Sending
# This will test if your SendGrid configuration works

$baseUrl = "http://localhost:4000"
$testEmail = "swastik.singh@gmail.com"  # Your email address

Write-Host "Testing email sending..." -ForegroundColor Green
Write-Host ""

# Check server
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

Write-Host "Sending test email to: $testEmail" -ForegroundColor Yellow
Write-Host ""

try {
    $testData = @{
        email = $testEmail
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri "$baseUrl/api/test-email" -Method Post -Body $testData -ContentType "application/json"
    
    Write-Host "[OK] Test email sent!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Check your inbox at: $testEmail" -ForegroundColor Cyan
    Write-Host "  - Check spam/junk folder if not in inbox" -ForegroundColor Yellow
    Write-Host "  - Wait 1-2 minutes for delivery" -ForegroundColor Yellow
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Failed to send test email" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.ErrorDetails.Message) {
        $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue
        if ($errorDetails) {
            Write-Host ""
            Write-Host "Error Details:" -ForegroundColor Yellow
            Write-Host "  Error: $($errorDetails.error)" -ForegroundColor White
            if ($errorDetails.details) {
                Write-Host "  Details: $($errorDetails.details)" -ForegroundColor White
            }
            if ($errorDetails.fix) {
                Write-Host "  Fix: $($errorDetails.fix)" -ForegroundColor Green
            }
            if ($errorDetails.sendgridErrors) {
                Write-Host ""
                Write-Host "SendGrid Specific Errors:" -ForegroundColor Red
                Write-Host "  $($errorDetails.sendgridErrors)" -ForegroundColor White
            }
            if ($errorDetails.sendgridError) {
                Write-Host ""
                Write-Host "SendGrid Full Error Response:" -ForegroundColor Yellow
                $sendgridErr = $errorDetails.sendgridError | ConvertTo-Json -Depth 5 -ErrorAction SilentlyContinue
                if ($sendgridErr) {
                    Write-Host $sendgridErr -ForegroundColor Gray
                } else {
                    Write-Host "  $($errorDetails.sendgridError)" -ForegroundColor Gray
                }
            }
            if ($errorDetails.troubleshooting) {
                Write-Host ""
                Write-Host "Troubleshooting Steps:" -ForegroundColor Cyan
                Write-Host "  $($errorDetails.troubleshooting.step1)" -ForegroundColor White
                Write-Host "  $($errorDetails.troubleshooting.step2)" -ForegroundColor White
                Write-Host "  $($errorDetails.troubleshooting.step3)" -ForegroundColor White
            }
        } else {
            Write-Host "  $($_.ErrorDetails.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "Common issues and fixes:" -ForegroundColor Cyan
    Write-Host "  1. SENDGRID_API_KEY not set in backend/.env" -ForegroundColor White
    Write-Host "     Fix: Add SENDGRID_API_KEY='your-key-here' to .env" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  2. SENDGRID_FROM email not verified in SendGrid" -ForegroundColor White
    Write-Host "     Fix: Go to SendGrid dashboard > Settings > Sender Authentication" -ForegroundColor Gray
    Write-Host "          Verify your sender email address" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  3. SendGrid account not activated" -ForegroundColor White
    Write-Host "     Fix: Check your SendGrid account status" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  4. Email going to spam" -ForegroundColor White
    Write-Host "     Fix: Check spam/junk folder, add sender to contacts" -ForegroundColor Gray
}

