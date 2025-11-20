# Send an existing workout via email

param(
    [string]$workoutId = "",
    [string]$email = ""
)

$baseUrl = "http://localhost:4000"

# Check if server is running
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -ErrorAction Stop
} catch {
    Write-Host "[ERROR] Server is not running. Please start it with: npm run dev" -ForegroundColor Red
    exit 1
}

if (-not $workoutId) {
    Write-Host "Usage: .\send-existing-workout.ps1 -workoutId <workout-id> [-email <email>]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "If email is not provided, it will be fetched from the workout's user." -ForegroundColor Gray
    exit 1
}

Write-Host "Sending workout $workoutId via email..." -ForegroundColor Yellow
Write-Host ""

try {
    $body = @{
        workoutId = $workoutId
    }
    
    if ($email) {
        $body.email = $email
    }
    
    $response = Invoke-RestMethod -Uri "$baseUrl/api/workouts/send" -Method Post -Body ($body | ConvertTo-Json) -ContentType "application/json"
    
    Write-Host "[OK] Workout sent successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Check your inbox for the workout email." -ForegroundColor Cyan
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Failed to send workout" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.ErrorDetails.Message) {
        $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue
        if ($errorDetails) {
            Write-Host ""
            Write-Host "Error Details:" -ForegroundColor Yellow
            Write-Host "  Error: $($errorDetails.error)" -ForegroundColor White
            if ($errorDetails.details) {
                Write-Host "  Details: $($errorDetails.details)" -ForegroundColor White
            }
        }
    }
}

