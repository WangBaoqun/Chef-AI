@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo.
echo ===============================================
echo       Chef-AI - AI Food Recommendation Assistant
echo ===============================================
echo.

REM Check Docker environment
echo [STEP] Checking Docker environment...
docker info >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not running. Please start Docker Desktop first.
    pause
    exit /b 1
)

echo [SUCCESS] Docker environment check passed

REM Check environment configuration
echo [STEP] Checking environment configuration...
if not exist ".env" (
    echo [WARNING] .env file not found, creating from example...
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo [INFO] Created .env from .env.example
    )
)

REM Create necessary directories
if not exist "data\cypher" mkdir "data\cypher"
if not exist "nginx" mkdir "nginx"
if not exist "logs" mkdir "logs"

REM Start services
echo [STEP] Starting all services...
echo [INFO] Pulling Docker images...
docker-compose pull

echo [INFO] Building application images...
docker-compose build

echo [INFO] Starting service containers...
docker-compose up -d

echo [SUCCESS] Service startup command completed

REM Wait for Docker healthcheck to pass (simplified)
echo [STEP] Waiting for services to be ready...
echo [INFO] Services will report healthy status automatically...
timeout /t 30 /nobreak >nul

REM Check final status
docker-compose ps

echo.
echo ===============================================
echo            Deployment Complete!
echo ===============================================
echo.

echo Service URLs:
echo    Web App:      http://localhost
echo    Frontend:     http://localhost:3000
echo    Backend API:  http://localhost:8000
echo    Neo4j:        http://localhost:7474 (neo4j/all-in-rag)
echo    Milvus Attu:  http://localhost:8001
echo.

echo Management Commands:
echo    Status:  docker-compose ps
echo    Logs:    docker-compose logs -f [service]
echo    Stop:    docker-compose down
echo    Clean:   docker-compose down -v
echo.

echo [SUCCESS] System startup complete!
timeout /t 3 /nobreak >nul
start http://localhost

echo.
pause