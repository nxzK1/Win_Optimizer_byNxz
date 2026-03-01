@echo off
title Herramienta de mantenimiento y limpieza de Windows

:: Verificar que se ejecuta como Administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo  ERROR: Debe ejecutarse como ADMINISTRADOR
    echo  Clic derecho en el .bat ^> Ejecutar como administrador
    echo.
    pause
    exit /b 1
)

:: Verificar que el script .ps1 existe en la misma carpeta
set "psScript=%~dp0WMT_by_IAandNXZ.ps1"

if not exist "%psScript%" (
    echo.
    echo  ERROR: No se encuentra "%psScript%"
    echo  Coloca ambos archivos en la misma carpeta
    echo.
    pause
    exit /b 1
)

echo.
echo  Iniciando herramienta de mantenimiento...
echo.

:: Llamar PowerShell directamente (sin capa intermedia Start-Process)
powershell -NoProfile -ExecutionPolicy Bypass -File "%psScript%"

:: Si PowerShell termina con error, el codigo aparece aqui
if %errorLevel% neq 0 (
    echo.
    echo  El script termino con error. Codigo: %errorLevel%
    echo  Revisa el mensaje de error arriba.
    echo.
)

echo.
echo  Script finalizado. Presione cualquier tecla para cerrar.
pause >nul