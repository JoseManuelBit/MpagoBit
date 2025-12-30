@echo off
REM Detener servicio MPagoBit
echo ================================================
echo    DETENIENDO SERVICIO - MPagoBit
echo ================================================
echo.

net stop MPagoBit

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ================================================
    echo    Servicio detenido exitosamente
    echo ================================================
) else (
    echo.
    echo ================================================
    echo    Error al detener el servicio
    echo ================================================
)

echo.
pause
