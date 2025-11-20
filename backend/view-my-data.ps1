# View Your PromptFit Data
# Enter your email address

$baseUrl = "http://localhost:4000"

# ============================================
# ENTER YOUR EMAIL HERE
# ============================================
$yourEmail = "swastik.singh@gmail.com"  # Your email address
# ============================================

if ([string]::IsNullOrWhiteSpace($yourEmail)) {
    Write-Host "Please edit this script and enter your email address at the top." -ForegroundColor Yellow
    exit 1
}

Write-Host "Fetching your PromptFit data..." -ForegroundColor Green
Write-Host ""

# Check if server is running
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Get user data
try {
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$yourEmail" -Method Get
    
    Write-Host "Account Information:" -ForegroundColor Cyan
    Write-Host "====================" -ForegroundColor Cyan
    Write-Host "  User ID: $($user.id)" -ForegroundColor White
    Write-Host "  Email: $($user.email)" -ForegroundColor White
    Write-Host "  Phone: $($user.phone)" -ForegroundColor White
    Write-Host "  Created: $($user.createdAt)" -ForegroundColor White
    Write-Host ""
    
    if ($user.preferences) {
        Write-Host "Preferences:" -ForegroundColor Cyan
        Write-Host "============" -ForegroundColor Cyan
        Write-Host "  Mode: $($user.preferences.mode)" -ForegroundColor White
        Write-Host "  Workout Type: $($user.preferences.workoutType)" -ForegroundColor White
        Write-Host "  Intensity: $($user.preferences.intensity)" -ForegroundColor White
        Write-Host "  Length: $($user.preferences.lengthMinutes) minutes" -ForegroundColor White
        Write-Host "  Active Days: $($user.preferences.activeDays -join ', ')" -ForegroundColor White
        Write-Host "  Email Enabled: $($user.preferences.emailEnabled)" -ForegroundColor White
        Write-Host "  SMS Enabled: $($user.preferences.smsEnabled)" -ForegroundColor White
        Write-Host ""
    }
    
    Write-Host "Workout History:" -ForegroundColor Cyan
    Write-Host "================" -ForegroundColor Cyan
    
    if ($user.workouts -and $user.workouts.Count -gt 0) {
        Write-Host "  Total workouts: $($user.workouts.Count)" -ForegroundColor White
        Write-Host ""
        foreach ($workout in $user.workouts) {
            Write-Host "  Workout #$($workout.id.Substring(0, 8))..." -ForegroundColor White
            Write-Host "    Mode: $($workout.mode)" -ForegroundColor Gray
            Write-Host "    Category: $($workout.category)" -ForegroundColor Gray
            Write-Host "    Type: $($workout.workoutType)" -ForegroundColor Gray
            Write-Host "    Created: $($workout.createdAt)" -ForegroundColor Gray
            if ($workout.deliveredAt) {
                Write-Host "    Delivered: $($workout.deliveredAt)" -ForegroundColor Green
            } else {
                Write-Host "    Status: Not yet delivered" -ForegroundColor Yellow
            }
            Write-Host ""
        }
    } else {
        Write-Host "  No workouts generated yet." -ForegroundColor Yellow
        Write-Host "  Generate one with: POST $baseUrl/api/workouts/generate" -ForegroundColor Gray
    }
    
    Write-Host ""
    Write-Host "To generate a new workout, use:" -ForegroundColor Cyan
    Write-Host "  POST $baseUrl/api/workouts/generate" -ForegroundColor White
    Write-Host "  Body: { `"userId`": `"$($user.id)`" }" -ForegroundColor Gray
    
} catch {
    Write-Host "[ERROR] Error fetching user data: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue
        if ($errorDetails) {
            Write-Host "  Details: $($errorDetails.error)" -ForegroundColor Red
        }
    }
}

Write-Host ""
Write-Host "To view analytics dashboard, open:" -ForegroundColor Cyan
Write-Host "  frontend/dashboard.html" -ForegroundColor White

