# Teardown - Remove all containers and volumes
# WARNING: This will delete all WordPress and database data

Write-Host "Stopping and removing containers, networks and volumes..." -ForegroundColor Yellow
docker compose down -v
Write-Host "Done. All data has been removed." -ForegroundColor Green
