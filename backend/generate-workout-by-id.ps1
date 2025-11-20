# Generate a Workout by User ID
# Use this if you know your User ID (faster than looking up by email)

$baseUrl = "http://localhost:4000"

# ============================================
# OPTION 1: Use your User ID directly (fastest)
# ============================================
$userId = ""  # Paste your User ID here (get it by running .\get-user-id.ps1)

# ============================================
# OPTION 2: Or use your email (will look up User ID first)
# ============================================
$yourEmail = "swastik.singh@gmail.com"  # Leave empty if using User ID above
# ============================================

Write-Host "Generating a workout..." -ForegroundColor Green
Write-Host ""

# Check server
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Get User ID if not provided
if ([string]::IsNullOrWhiteSpace($userId)) {
    if ([string]::IsNullOrWhiteSpace($yourEmail)) {
        Write-Host "[ERROR] Please provide either a User ID or Email address" -ForegroundColor Red
        Write-Host "  Run .\get-user-id.ps1 to get your User ID" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "Looking up User ID by email..." -ForegroundColor Yellow
    try {
        $encodedEmail = [Uri]::EscapeDataString($yourEmail)
        $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$encodedEmail" -Method Get -ErrorAction Stop
        $userId = $user.id
        Write-Host "[OK] Found User ID: $($userId.Substring(0, 8))..." -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Could not find user with email: $yourEmail" -ForegroundColor Red
        Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Using provided User ID: $($userId.Substring(0, 8))..." -ForegroundColor Green
}

Write-Host ""

# Generate workout
try {
    Write-Host "Generating workout with Gemini..." -ForegroundColor Yellow
    $workoutData = @{
        userId = $userId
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
    Write-Host "[ERROR] Error generating workout:" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue
        if ($errorDetails) {
            Write-Host "  Details: $($errorDetails.error)" -ForegroundColor Red
            if ($errorDetails.details) {
                Write-Host "  $($errorDetails.details)" -ForegroundColor Red
            }
        }
    }
    exit 1
}

