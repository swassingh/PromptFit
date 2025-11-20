# Get Your User ID by Email
# This will find your User ID and show you how to use it

$baseUrl = "http://localhost:4000"
$yourEmail = "swastik.singh@gmail.com"

Write-Host "Finding your User ID..." -ForegroundColor Green
Write-Host ""

# Check server
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Find user
try {
    $encodedEmail = [Uri]::EscapeDataString($yourEmail)
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$encodedEmail" -Method Get -ErrorAction Stop
    
    Write-Host "[OK] Account found!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your User ID:" -ForegroundColor Cyan
    Write-Host "  $($user.id)" -ForegroundColor White
    Write-Host ""
    Write-Host "Account Details:" -ForegroundColor Cyan
    Write-Host "  Email: $($user.email)" -ForegroundColor White
    Write-Host "  Phone: $($user.phone)" -ForegroundColor White
    Write-Host "  Created: $($user.createdAt)" -ForegroundColor White
    
    if ($user.preferences) {
        Write-Host ""
        Write-Host "Preferences:" -ForegroundColor Cyan
        Write-Host "  Mode: $($user.preferences.mode)" -ForegroundColor White
        Write-Host "  Type: $($user.preferences.workoutType)" -ForegroundColor White
        Write-Host "  Intensity: $($user.preferences.intensity)" -ForegroundColor White
    }
    
    $workoutCount = if ($user.workouts) { $user.workouts.Count } else { 0 }
    Write-Host ""
    Write-Host "Workouts: $workoutCount" -ForegroundColor Cyan
    Write-Host ""
    
    # Copy to clipboard if possible
    try {
        $user.id | Set-Clipboard
        Write-Host "[INFO] User ID copied to clipboard!" -ForegroundColor Green
    } catch {
        Write-Host "[INFO] Could not copy to clipboard automatically" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "To use this User ID in scripts, set:" -ForegroundColor Cyan
    Write-Host '  $userId = "' + $user.id + '"' -ForegroundColor White
    
} catch {
    Write-Host "[ERROR] Account not found" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Run .\ensure-account-exists.ps1 to create your account" -ForegroundColor Yellow
    exit 1
}

