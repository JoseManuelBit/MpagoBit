@echo off
:inicio
echo Iniciando servidor...
node --openssl-legacy-provider server.js
echo.
echo El servidor se detuvo. Reiniciando en 3 segundos...
timeout /t 3 /nobreak >nul
goto inicio
