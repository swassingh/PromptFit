# Generate a Test Workout
# This will create a workout for your account so you can see data in the dashboard

$baseUrl = "http://localhost:4000"

# ============================================
# ENTER YOUR EMAIL HERE
# ============================================
$yourEmail = "aum.singh2006@gmail.com"  # Your email address
# ============================================

Write-Host "Generating a test workout..." -ForegroundColor Green
Write-Host ""

# Check if server is running
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Get user by email to find user ID
try {
    Write-Host "Finding your account..." -ForegroundColor Yellow
    $encodedEmail = [Uri]::EscapeDataString($yourEmail)
    Write-Host "Searching for: $yourEmail" -ForegroundColor Gray
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$encodedEmail" -Method Get
    
    if (!$user) {
        Write-Host "[ERROR] User not found. Please create an account first using create-user.ps1" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "[OK] Found your account (User ID: $($user.id.Substring(0, 8))...)" -ForegroundColor Green
    Write-Host ""
    
    # Generate workout
    Write-Host "Generating workout with Gemini..." -ForegroundColor Yellow
    $workoutData = @{
        userId = $user.id
    } | ConvertTo-Json
    
    $workout = Invoke-RestMethod -Uri "$baseUrl/api/workouts/generate" -Method Post -Body $workoutData -ContentType "application/json"
    
    Write-Host ""
    Write-Host "[OK] Workout generated successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Workout Details:" -ForegroundColor Cyan
    Write-Host "  ID: $($workout.id)" -ForegroundColor White
    Write-Host "  Mode: $($workout.mode)" -ForegroundColor White
    Write-Host "  Category: $($workout.category)" -ForegroundColor White
    Write-Host "  Type: $($workout.workoutType)" -ForegroundColor White
    Write-Host "  Created: $($workout.createdAt)" -ForegroundColor White
    Write-Host ""
    Write-Host "Now refresh your dashboard and click 'Load My Data' to see it!" -ForegroundColor Green
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Error occurred:" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue
        if ($errorDetails) {
            Write-Host "  Details: $($errorDetails.error)" -ForegroundColor Red
            if ($errorDetails.details) {
                Write-Host "  $($errorDetails.details)" -ForegroundColor Red
            }
        } else {
            Write-Host "  $($_.ErrorDetails.Message)" -ForegroundColor Red
        }
    }
    exit 1
}

