# Update Your Account Information
# This updates your preferences and info (but not the User ID - that's permanent)

$baseUrl = "http://localhost:4000"
$yourEmail = "swastik.singh@gmail.com"

# ============================================
# UPDATE THESE VALUES AS NEEDED
# ============================================
$newPhone = "+14257863458"  # Leave empty string "" if you don't want to change
$newPassword = ""  # Leave empty if you don't want to change password

# Workout Preferences (update as needed)
$workoutMode = "DESK"  # Options: "DESK", "GYM", "AUTO"
$workoutType = "STRENGTH"  # Options: "STRENGTH", "CARDIO", "HYBRID"
$intensity = "INTERMEDIATE"  # Options: "BEGINNER", "INTERMEDIATE", "ADVANCED"
$workoutLength = 30  # Minutes

# Active Days
$activeDays = @("Mon", "Tue", "Wed", "Thu", "Fri")

# Delivery Windows
$weekdayStart = "12:00"
$weekdayEnd = "22:00"
$weekendStart = "12:00"
$weekendEnd = "22:00"

# Notifications
$emailEnabled = $true
$smsEnabled = $false
# ============================================

Write-Host "Updating your account..." -ForegroundColor Green
Write-Host ""

# Check server
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running" -ForegroundColor Red
    exit 1
}

# Get current user
try {
    $encodedEmail = [Uri]::EscapeDataString($yourEmail)
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$encodedEmail" -Method Get -ErrorAction Stop
    
    Write-Host "[OK] Found your account (User ID: $($user.id.Substring(0, 8))...)" -ForegroundColor Green
    Write-Host ""
    
    # Update preferences
    $prefData = @{
        mode = $workoutMode
        workoutType = $workoutType
        intensity = $intensity
        lengthMinutes = $workoutLength
        activeDays = $activeDays
        weekdayWindow = @{
            start = $weekdayStart
            end = $weekdayEnd
        }
        weekendWindow = @{
            start = $weekendStart
            end = $weekendEnd
        }
        emailEnabled = $emailEnabled
        smsEnabled = $smsEnabled
    } | ConvertTo-Json -Depth 10
    
    Write-Host "Updating preferences..." -ForegroundColor Yellow
    $updated = Invoke-RestMethod -Uri "$baseUrl/api/preferences/$($user.id)" -Method Put -Body $prefData -ContentType "application/json"
    
    Write-Host ""
    Write-Host "[OK] Account updated successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Updated Preferences:" -ForegroundColor Cyan
    Write-Host "  Mode: $($updated.mode)" -ForegroundColor White
    Write-Host "  Type: $($updated.workoutType)" -ForegroundColor White
    Write-Host "  Intensity: $($updated.intensity)" -ForegroundColor White
    Write-Host "  Length: $($updated.lengthMinutes) minutes" -ForegroundColor White
    Write-Host "  Active Days: $($updated.activeDays -join ', ')" -ForegroundColor White
    
} catch {
    Write-Host "[ERROR] Failed to update account:" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        Write-Host "  $($_.ErrorDetails.Message)" -ForegroundColor Red
    }
    exit 1
}

