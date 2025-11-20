# Check if your account exists and diagnose issues

$baseUrl = "http://localhost:4000"
$yourEmail = "aum.singh2006@gmail.com"

Write-Host "Checking your PromptFit account..." -ForegroundColor Green
Write-Host ""

# Check server
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running" -ForegroundColor Red
    exit 1
}

# Try to find user
Write-Host "Looking for account with email: $yourEmail" -ForegroundColor Yellow
try {
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$yourEmail" -Method Get -ErrorAction Stop
    
    Write-Host ""
    Write-Host "[OK] Account found!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Account Details:" -ForegroundColor Cyan
    Write-Host "  User ID: $($user.id)" -ForegroundColor White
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
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Account not found" -ForegroundColor Red
    Write-Host ""
    Write-Host "This means:" -ForegroundColor Yellow
    Write-Host "  1. The account creation failed, OR" -ForegroundColor White
    Write-Host "  2. The email doesn't match what was used" -ForegroundColor White
    Write-Host ""
    Write-Host "To create your account, run:" -ForegroundColor Cyan
    Write-Host "  .\create-user.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "Error details:" -ForegroundColor Yellow
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
}

