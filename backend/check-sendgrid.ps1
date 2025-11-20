# Check SendGrid Configuration

Write-Host "Checking SendGrid Configuration..." -ForegroundColor Green
Write-Host ""

$envFile = ".env"

if (Test-Path $envFile) {
    Write-Host "[OK] .env file found" -ForegroundColor Green
    
    $envContent = Get-Content $envFile
    $hasApiKey = $false
    $hasFrom = $false
    
    foreach ($line in $envContent) {
        if ($line -match "^SENDGRID_API_KEY=") {
            $hasApiKey = $true
            $keyValue = $line -replace "^SENDGRID_API_KEY=", "" -replace '"', '' -replace "'", ''
            if ($keyValue -and $keyValue -ne "your-sendgrid-key") {
                Write-Host "[OK] SENDGRID_API_KEY is set" -ForegroundColor Green
                Write-Host "      Key starts with: $($keyValue.Substring(0, [Math]::Min(10, $keyValue.Length)))..." -ForegroundColor Gray
            } else {
                Write-Host "[ERROR] SENDGRID_API_KEY is not set or is placeholder" -ForegroundColor Red
            }
        }
        if ($line -match "^SENDGRID_FROM=") {
            $hasFrom = $true
            $fromValue = $line -replace "^SENDGRID_FROM=", "" -replace '"', '' -replace "'", ''
            if ($fromValue -and $fromValue -ne "workouts@promptfit.ai") {
                Write-Host "[OK] SENDGRID_FROM is set: $fromValue" -ForegroundColor Green
            } else {
                Write-Host "[WARNING] SENDGRID_FROM not set, using default" -ForegroundColor Yellow
            }
        }
    }
    
    if (-not $hasApiKey) {
        Write-Host "[ERROR] SENDGRID_API_KEY not found in .env" -ForegroundColor Red
    }
    if (-not $hasFrom) {
        Write-Host "[WARNING] SENDGRID_FROM not found in .env" -ForegroundColor Yellow
    }
    
} else {
    Write-Host "[ERROR] .env file not found at $envFile" -ForegroundColor Red
    Write-Host "       Create it from env.example" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Common 'Forbidden' Error Fixes:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Verify your API key has 'Mail Send' permissions:" -ForegroundColor Yellow
Write-Host "   - Go to SendGrid Dashboard > Settings > API Keys" -ForegroundColor White
Write-Host "   - Edit your API key" -ForegroundColor White
Write-Host "   - Ensure 'Mail Send' permission is enabled" -ForegroundColor White
Write-Host ""
Write-Host "2. Verify your sender email:" -ForegroundColor Yellow
Write-Host "   - Go to SendGrid Dashboard > Settings > Sender Authentication" -ForegroundColor White
Write-Host "   - Verify the email in SENDGRID_FROM is authenticated" -ForegroundColor White
Write-Host "   - For free tier, you must verify a single sender" -ForegroundColor White
Write-Host ""
Write-Host "3. Check API key is correct:" -ForegroundColor Yellow
Write-Host "   - Make sure you copied the FULL API key (starts with SG.)" -ForegroundColor White
Write-Host "   - No extra spaces or quotes in .env file" -ForegroundColor White
Write-Host ""
Write-Host "4. Free tier limitations:" -ForegroundColor Yellow
Write-Host "   - Free tier requires sender verification" -ForegroundColor White
Write-Host "   - Can only send from verified email addresses" -ForegroundColor White
Write-Host "   - Daily limit: 100 emails" -ForegroundColor White

