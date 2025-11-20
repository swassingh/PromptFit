# Test PromptFit API

$baseUrl = "http://localhost:4000"

Write-Host "Testing PromptFit API..." -ForegroundColor Green

# 1. Health check
Write-Host "`n1. Health Check:" -ForegroundColor Yellow
$health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get
Write-Host "Status: $($health.status)" -ForegroundColor Green

# 2. Create a test user
Write-Host "`n2. Creating test user..." -ForegroundColor Yellow
$userData = @{
    email = "test@example.com"
    phone = "+1234567890"
    password = "testpassword123"
    preferences = @{
        mode = "DESK"
        workoutType = "STRENGTH"
        intensity = "BEGINNER"
        lengthMinutes = 30
        activeDays = @("Mon", "Tue", "Wed", "Thu", "Fri")
        weekdayWindow = @{
            start = "07:00"
            end = "11:00"
        }
        weekendWindow = @{
            start = "08:00"
            end = "12:00"
        }
        emailEnabled = $true
        smsEnabled = $false
    }
} | ConvertTo-Json -Depth 10

try {
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users" -Method Post -Body $userData -ContentType "application/json"
    Write-Host "User created successfully!" -ForegroundColor Green
    Write-Host "User ID: $($user.id)" -ForegroundColor Cyan
    Write-Host "Email: $($user.email)" -ForegroundColor Cyan
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        Write-Host "Details: $($_.ErrorDetails.Message)" -ForegroundColor Red
    }
}

# 3. Generate a workout on demand
Write-Host "`n3. Generating workout..." -ForegroundColor Yellow
$workoutData = @{
    userId = $user.id
} | ConvertTo-Json

try {
    $workout = Invoke-RestMethod -Uri "$baseUrl/api/workouts/generate" -Method Post -Body $workoutData -ContentType "application/json"
    Write-Host "Workout generated!" -ForegroundColor Green
    Write-Host "Workout ID: $($workout.id)" -ForegroundColor Cyan
    Write-Host "Category: $($workout.category)" -ForegroundColor Cyan
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nDone!" -ForegroundColor Green

