# Ensure your account exists, create it if it doesn't

$baseUrl = "http://localhost:4000"
$yourEmail = "swastik.singh@gmail.com"
$yourPhone = "+14257863458"
$yourPassword = "Kabhimanyu2003"

Write-Host "Checking if your account exists..." -ForegroundColor Green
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
try {
    $encodedEmail = [Uri]::EscapeDataString($yourEmail)
    $user = Invoke-RestMethod -Uri "$baseUrl/api/users/by-email?email=$encodedEmail" -Method Get -ErrorAction Stop
    
    Write-Host "[OK] Account found!" -ForegroundColor Green
    Write-Host "  User ID: $($user.id)" -ForegroundColor White
    Write-Host "  Email: $($user.email)" -ForegroundColor White
    Write-Host ""
    Write-Host "Your account is ready. You can now generate workouts!" -ForegroundColor Green
    
} catch {
    Write-Host "[INFO] Account not found. Creating it now..." -ForegroundColor Yellow
    Write-Host ""
    
    # Create user
    $userData = @{
        email = $yourEmail
        phone = $yourPhone
        password = $yourPassword
        preferences = @{
            mode = "DESK"
            workoutType = "STRENGTH"
            intensity = "INTERMEDIATE"
            lengthMinutes = 30
            activeDays = @("Mon", "Tue", "Wed", "Thu", "Fri")
            weekdayWindow = @{
                start = "12:00"
                end = "22:00"
            }
            weekendWindow = @{
                start = "12:00"
                end = "22:00"
            }
            emailEnabled = $true
            smsEnabled = $false
        }
    } | ConvertTo-Json -Depth 10
    
    try {
        $newUser = Invoke-RestMethod -Uri "$baseUrl/api/users" -Method Post -Body $userData -ContentType "application/json"
        
        Write-Host "[OK] Account created successfully!" -ForegroundColor Green
        Write-Host "  User ID: $($newUser.id)" -ForegroundColor White
        Write-Host "  Email: $($newUser.email)" -ForegroundColor White
        Write-Host ""
        Write-Host "Your account is ready. You can now generate workouts!" -ForegroundColor Green
        
    } catch {
        Write-Host "[ERROR] Failed to create account:" -ForegroundColor Red
        Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
        
        if ($_.Exception.Response) {
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            Write-Host "  Response: $responseBody" -ForegroundColor Red
        }
        exit 1
    }
}

