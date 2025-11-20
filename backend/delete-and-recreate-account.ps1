# Delete Your Account and Create a New One
# WARNING: This will delete ALL your data (workouts, preferences, etc.)
# You'll get a NEW User ID after recreation

$baseUrl = "http://localhost:4000"
$yourEmail = "swastik.singh@gmail.com"

Write-Host "WARNING: This will delete your account and all associated data!" -ForegroundColor Red
Write-Host "Press Ctrl+C to cancel, or any key to continue..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

Write-Host ""
Write-Host "Deleting account..." -ForegroundColor Yellow

# Note: You'll need to manually delete from database or add a delete endpoint
# For now, this script shows you how to do it

Write-Host ""
Write-Host "To delete your account, you have two options:" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Delete via Database (pgAdmin)" -ForegroundColor Yellow
Write-Host "  1. Open pgAdmin" -ForegroundColor White
Write-Host "  2. Connect to your database" -ForegroundColor White
Write-Host "  3. Run this SQL:" -ForegroundColor White
Write-Host "     DELETE FROM ""User"" WHERE email = '$yourEmail';" -ForegroundColor Gray
Write-Host ""
Write-Host "Option 2: Create a new account with different email" -ForegroundColor Yellow
Write-Host "  Just edit create-user.ps1 with a new email address" -ForegroundColor White
Write-Host ""
Write-Host "After deletion, run create-user.ps1 to create a new account" -ForegroundColor Cyan

