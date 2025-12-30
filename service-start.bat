@echo off
REM Iniciar servicio MPagoBit
echo ================================================
echo    INICIANDO SERVICIO - MPagoBit
echo ================================================
echo.

net start MPagoBit

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ================================================
    echo    Servicio iniciado exitosamente
    echo ================================================
) else (
    echo.
    echo ================================================
    echo    Error al iniciar el servicio
    echo ================================================
)

echo.
pause
