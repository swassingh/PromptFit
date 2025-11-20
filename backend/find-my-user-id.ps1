# Find Your User ID by Email
# This will help you find your User ID if you forgot it

$baseUrl = "http://localhost:4000"

# ============================================
# ENTER YOUR EMAIL HERE
# ============================================
$yourEmail = "swastik.singh@gmail.com"  # Your email address
# ============================================

Write-Host "Finding your User ID..." -ForegroundColor Green
Write-Host ""

# Note: Since we don't have a GET /api/users endpoint yet,
# you'll need to check your database or the output from when you created your account.
# 
# For now, you can:
# 1. Check the terminal output from when you ran create-user.ps1
# 2. Or query the database directly

Write-Host "To find your User ID, you can:" -ForegroundColor Cyan
Write-Host ""
Write-Host "Option 1: Check your terminal" -ForegroundColor Yellow
Write-Host "  Look at the output from when you ran create-user.ps1" -ForegroundColor White
Write-Host "  Your User ID was displayed there." -ForegroundColor White
Write-Host ""
Write-Host "Option 2: Query the database" -ForegroundColor Yellow
Write-Host "  Connect to your PostgreSQL database and run:" -ForegroundColor White
Write-Host "  SELECT id, email FROM \"User\" WHERE email = '$yourEmail';" -ForegroundColor Gray
Write-Host ""
Write-Host "Option 3: Check pgAdmin" -ForegroundColor Yellow
Write-Host "  Open pgAdmin, connect to your database, and query the User table" -ForegroundColor White

