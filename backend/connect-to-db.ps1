# Connect to PostgreSQL Database
# This shows you how to connect and run SQL commands

Write-Host "PostgreSQL Connection Guide" -ForegroundColor Green
Write-Host ""

Write-Host "Method 1: Using pgAdmin (Easiest)" -ForegroundColor Cyan
Write-Host "  1. Open pgAdmin" -ForegroundColor White
Write-Host "  2. Expand 'Servers' in left sidebar" -ForegroundColor White
Write-Host "  3. Expand your server (e.g., 'PostgreSQL 16')" -ForegroundColor White
Write-Host "  4. Expand 'Databases'" -ForegroundColor White
Write-Host "  5. Right-click 'promptfit' database" -ForegroundColor White
Write-Host "  6. Select 'Query Tool'" -ForegroundColor White
Write-Host "  7. Type your SQL and press F5 to execute" -ForegroundColor White
Write-Host ""

Write-Host "Method 2: Using psql Command Line" -ForegroundColor Cyan
Write-Host "  Run this command:" -ForegroundColor White
Write-Host '  psql -U postgres -d promptfit' -ForegroundColor Gray
Write-Host ""
Write-Host "  Or if you need to specify host/port:" -ForegroundColor White
Write-Host '  psql -h localhost -p 5432 -U postgres -d promptfit' -ForegroundColor Gray
Write-Host ""

Write-Host "Method 3: Using Connection String" -ForegroundColor Cyan
Write-Host "  Your connection string (from .env):" -ForegroundColor White
Write-Host "  Check backend/.env file for DATABASE_URL" -ForegroundColor Gray
Write-Host ""

Write-Host "Common SQL Commands:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  View all users:" -ForegroundColor White
Write-Host '    SELECT id, email, "createdAt" FROM "User";' -ForegroundColor Gray
Write-Host ""
Write-Host "  Find your user:" -ForegroundColor White
Write-Host '    SELECT id, email FROM "User" WHERE email = ''swastik.singh@gmail.com'';' -ForegroundColor Gray
Write-Host ""
Write-Host "  Delete your user (WARNING: Deletes all data):" -ForegroundColor White
Write-Host '    DELETE FROM "User" WHERE email = ''swastik.singh@gmail.com'';' -ForegroundColor Gray
Write-Host ""
Write-Host "  View all workouts:" -ForegroundColor White
Write-Host '    SELECT id, "userId", category, mode FROM "Workout";' -ForegroundColor Gray
Write-Host ""

Write-Host "To delete your account and get a new User ID:" -ForegroundColor Cyan
Write-Host "  1. Connect using one of the methods above" -ForegroundColor White
Write-Host "  2. Run: DELETE FROM ""User"" WHERE email = 'swastik.singh@gmail.com';" -ForegroundColor Yellow
Write-Host "  3. Then run: .\create-user.ps1 to create a new account" -ForegroundColor White
Write-Host ""

