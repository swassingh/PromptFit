# Create Your PromptFit User
# Edit the variables below with your information, then run this script

$baseUrl = "http://localhost:4000"

# ============================================
# EDIT THESE VALUES WITH YOUR INFORMATION
# ============================================
$yourEmail = "aum.singh2006@gmail.com"        # Your email address
$yourPhone = "+14254060131"                    # Your phone (optional, can be empty string "")
$yourPassword = "Kabhimanyu2003"           # Your password

# Workout Preferences
$workoutMode = "GYM"                         # Options: "DESK", "GYM", or "AUTO"
$workoutType = "STRENGTH"                     # Options: "STRENGTH", "CARDIO", or "HYBRID"
$intensity = "ADVANCED"                       # Options: "BEGINNER", "INTERMEDIATE", or "ADVANCED"
$workoutLength = 30                           # Minutes (e.g., 15, 30, 45)

# Active Days (which days to receive workouts)
$activeDays = @("Mon", "Tue", "Wed", "Thu", "Fri")  # Options: "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"

# Delivery Windows (24-hour format)
$weekdayStart = "12:00"                       # When to start sending on weekdays
$weekdayEnd = "22:00"                         # When to stop sending on weekdays
$weekendStart = "12:00"                       # When to start sending on weekends
$weekendEnd = "22:00"                         # When to stop sending on weekends

# Notification Preferences
$emailEnabled = $true                          # Receive workouts via email
$smsEnabled = $false                           # Receive workouts via SMS (requires Twilio setup)
# ============================================

Write-Host "Creating your PromptFit account..." -ForegroundColor Green
Write-Host ""

# Check if server is running
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
    Write-Host "[OK] Server is running" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# Create user data
$userData = @{
    email = $yourEmail
    phone = if ($yourPhone) { $yourPhone } else { $null }
    password = $yourPassword
    preferences = @{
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
    }
} | ConvertTo-Json -Depth 10

try {
    Write-Host "Creating account..." -ForegroundColor Yellow
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users" -Method Post -Body $userData -ContentType "application/json"
    
    Write-Host ""
    Write-Host "[OK] Account created successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your Account Details:" -ForegroundColor Cyan
    Write-Host "  User ID: $($user.id)" -ForegroundColor White
    Write-Host "  Email: $($user.email)" -ForegroundColor White
    Write-Host "  Phone: $($user.phone)" -ForegroundColor White
    Write-Host ""
    Write-Host "Preferences:" -ForegroundColor Cyan
    Write-Host "  Mode: $($user.preferences.mode)" -ForegroundColor White
    Write-Host "  Workout Type: $($user.preferences.workoutType)" -ForegroundColor White
    Write-Host "  Intensity: $($user.preferences.intensity)" -ForegroundColor White
    Write-Host "  Length: $($user.preferences.lengthMinutes) minutes" -ForegroundColor White
    Write-Host "  Active Days: $($user.preferences.activeDays -join ', ')" -ForegroundColor White
    Write-Host ""
    Write-Host "You're all set! Workouts will be generated and sent according to your preferences." -ForegroundColor Green
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Error creating account:" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "  Response: $responseBody" -ForegroundColor Red
        
        try {
            $errorDetails = $responseBody | ConvertFrom-Json -ErrorAction SilentlyContinue
            if ($errorDetails) {
                Write-Host ""
                Write-Host "  Error: $($errorDetails.error)" -ForegroundColor Red
                if ($errorDetails.details) {
                    Write-Host "  Details: $($errorDetails.details)" -ForegroundColor Red
                }
                
                # Check if it's a duplicate email error
                if ($errorDetails.details -like "*Unique constraint*" -or $errorDetails.details -like "*already exists*") {
                    Write-Host ""
                    Write-Host "  This email is already registered!" -ForegroundColor Yellow
                    Write-Host "  Try running: .\check-account.ps1 to see your account" -ForegroundColor Cyan
                }
            }
        } catch {
            # If JSON parsing fails, just show the raw response
        }
    } elseif ($_.ErrorDetails.Message) {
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
    
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "  1. Make sure the server is running (npm run dev)" -ForegroundColor White
    Write-Host "  2. Check that your database is connected" -ForegroundColor White
    Write-Host "  3. Run .\check-account.ps1 to see if account already exists" -ForegroundColor White
    
    exit 1
}

