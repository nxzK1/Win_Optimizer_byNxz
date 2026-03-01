# =============================================================================
# HERRAMIENTA de MANTENIMIENTO y LIMPIEZA de WINDOWS
# Version 2.0 - Corregida y mejorada
# =============================================================================

if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "`n❌ ERROR: Debe ejecutarse como ADMINISTRADOR" -ForegroundColor Red
    Write-Host "→ Clic derecho → 'Ejecutar con PowerShell'" -ForegroundColor Yellow
    Read-Host "`nPresione ENTER para salir"
    exit
}

# Cargar ensamblados necesarios para ventanas de diálogo
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationCore

# =============================================================================
# FUNCIÓN DE ALERTA (ventana emergente)
# Tipos: Info, Warning, Error, Question
# Retorna $true si el usuario confirmó (Sí/OK), $false si canceló
# =============================================================================
function Show-Alert {
    param(
        [string]$Titulo,
        [string]$Mensaje,
        [string]$Tipo = "Info"   # Info | Warning | Error | Confirm
    )

    switch ($Tipo) {
        "Info" {
            [System.Windows.Forms.MessageBox]::Show(
                $Mensaje, $Titulo,
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            ) | Out-Null
            return $true
        }
        "Warning" {
            [System.Windows.Forms.MessageBox]::Show(
                $Mensaje, $Titulo,
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
            return $true
        }
        "Error" {
            [System.Windows.Forms.MessageBox]::Show(
                $Mensaje, $Titulo,
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            ) | Out-Null
            return $true
        }
        "Confirm" {
            $resultado = [System.Windows.Forms.MessageBox]::Show(
                $Mensaje, $Titulo,
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            )
            return ($resultado -eq [System.Windows.Forms.DialogResult]::Yes)
        }
    }
}

# =============================================================================
# MANUAL DE USUARIO
# =============================================================================
function Show-UserManual {
    Clear-Host
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host "         MANUAL DE USUARIO - HERRAMIENTA de MANTENIMIENTO y LIMPIEZA" -ForegroundColor Cyan
    Write-Host ("=" * 70) -ForegroundColor Cyan
    Write-Host ""
    Write-Host "✅ Esta herramienta fue creada con IA, bajo los prompts del usuario nxz" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "🎯  ¿PARA QUÉ SIRVE ESTE SCRIPT?" -ForegroundColor Green
    Write-Host "    • Limpiar y optimizar Windows 10/11 de forma profesional" -ForegroundColor White
    Write-Host "    • 18 opciones de mantenimiento 100% seguro y oficial" -ForegroundColor White
    Write-Host "    • Libera GBs de espacio y mejora rendimiento" -ForegroundColor White
    Write-Host ""
    Write-Host "📱  CÓMO USARLO:" -ForegroundColor Green
    Write-Host "    • Flechas ↑↓ para navegar" -ForegroundColor Yellow
    Write-Host "    • ENTER para seleccionar opción" -ForegroundColor Yellow
    Write-Host "    • S para confirmar ejecución" -ForegroundColor Yellow
    Write-Host "    • ESC para salir del menú" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚠️  ANTES DE EMPEZAR:" -ForegroundColor Red
    Write-Host "    • Guarda tus trabajos abiertos" -ForegroundColor White
    Write-Host "    • Algunas opciones reinician Explorer o tardan varios minutos" -ForegroundColor White
    Write-Host "    • Las alertas emergentes te avisarán antes de cada acción importante" -ForegroundColor White
    Write-Host ""
    Write-Host "✅ Usa herramientas oficiales Microsoft" -ForegroundColor Green
    Write-Host ""
    Write-Host "Presiona ENTER para continuar al MENÚ PRINCIPAL..." -ForegroundColor Cyan
    Read-Host | Out-Null
}

# =============================================================================
# DEFINICIÓN DE OPCIONES DEL MENÚ
# =============================================================================
$menuOptions = @(
    @{Name="1.  Crear Punto de Restauracion";                        Desc="✅ Crea backup del sistema antes de optimizaciones"},
    @{Name="2.  Limpiar archivos temporales (%temp%, temp, prefetch)"; Desc="🧹 Libera archivos temporales con reporte detallado"},
    @{Name="3.  Limpiar caché de iconos";                            Desc="🎨 Corrige iconos corruptos/lentos (reinicia Explorer)"},
    @{Name="4.  Limpiar caché de fuentes";                           Desc="📝 Evita errores visuales de tipografías"},
    @{Name="5.  Eliminar archivos temporales Windows Update";        Desc="🔄 Libera memoria de descargas obsoletas"},
    @{Name="6.  Eliminar archivos instalación temporales";           Desc="📦 Borra .exe/.msi de Descargas/Temp (>7 días)"},
    @{Name="7.  Limpiar caché Tienda Microsoft";                     Desc="🏪 Limpia caché de apps y tienda"},
    @{Name="8.  Liberador de espacio en disco";                      Desc="🗑️  Limpieza clásica con selección manual"},
    @{Name="9.  Reparar archivos del sistema (DISM + SFC)";          Desc="🔧 Corrige archivos corruptos de Windows (10-30 min)"},
    @{Name="10. Chequeo disco (CHKDSK)";                             Desc="💿 Detecta y repara errores de disco"},
    @{Name="11. Optimizar WIM (Componentes)";                        Desc="📦 Libera espacio de actualizaciones viejas (5-20 min)"},
    @{Name="12. Eliminar logs antiguos";                             Desc="📋 Limpia registros >30 días"},
    @{Name="13. Limpiar historial y portapapeles";                   Desc="🗂️  Borra recientes y privacidad"},
    @{Name="14. Liberar tareas inactivas del sistema";               Desc="🧠 Ejecuta tareas pendientes del sistema en segundo plano"},
    @{Name="15. Plan energía Alto rendimiento";                      Desc="⚡ Máxima potencia del procesador"},
    @{Name="16. Limpiar caché DNS";                                  Desc="🌐 Soluciona problemas de conexión"},
    @{Name="17. Desfragmentar/optimizar discos";                     Desc="🛠️  Desfragmenta HDD / TRIM en SSD (automático)"},
    @{Name="18. Escaneo virus (Malware Removal Tool)";               Desc="🛡️  Antivirus oficial Microsoft (30-60 min)"},
    @{Name="🔙  SALIR";                                              Desc="Cerrar script de mantenimiento"}
)

# =============================================================================
# MENÚ INTERACTIVO CON FLECHAS
# =============================================================================
function Show-InteractiveMenu {
    param([array]$Options)
    $pos = 0
    $max = $Options.Count - 1

    while ($true) {
        Clear-Host
        Write-Host ("=" * 70) -ForegroundColor Cyan
        Write-Host "         HERRAMIENTA de MANTENIMIENTO y LIMPIEZA de WINDOWS 10/11" -ForegroundColor Cyan
        Write-Host ("=" * 70) -ForegroundColor Cyan
        Write-Host ""

        for ($i = 0; $i -lt $Options.Count; $i++) {
            if ($i -eq $pos) {
                Write-Host " > $($Options[$i].Name)" -ForegroundColor Black -BackgroundColor Yellow
            } else {
                Write-Host "   $($Options[$i].Name)"
            }
        }

        Write-Host ""
        Write-Host "📖 DESCRIPCIÓN: $($Options[$pos].Desc)" -ForegroundColor Green
        Write-Host "👆 ↑↓ = Navegar  |  ⏎ ENTER = Seleccionar  |  ESC = Salir" -ForegroundColor Cyan

        $key = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        switch ($key.VirtualKeyCode) {
            38 { if ($pos -gt 0) { $pos-- } else { $pos = $max } }
            40 { if ($pos -lt $max) { $pos++ } else { $pos = 0 } }
            13 { return $pos }
            27 { return -1 }
        }
    }
}

# =============================================================================
# CONFIRMACIÓN Y EJECUCIÓN
# =============================================================================
function ConfirmAndRun([string]$name, [scriptblock]$func) {
    Write-Host "`n¿Desea ejecutar '$name'? (S/N)" -ForegroundColor Cyan
    $confirm = Read-Host
    if ($confirm.ToUpper() -eq 'S') {
        try {
            & $func
        }
        catch {
            Write-Host "❌ Error inesperado: $_" -ForegroundColor Red
        }
        Write-Host "`n✅ '$name' COMPLETADO" -ForegroundColor Green
        Write-Host "Presione ENTER para continuar..." -ForegroundColor Cyan
        Read-Host | Out-Null
    } else {
        Write-Host "   Operación cancelada." -ForegroundColor Yellow
        Start-Sleep -Seconds 1
    }
}

# =============================================================================
# FUNCIONES DE MANTENIMIENTO
# =============================================================================

# --- 1. Crear Punto de Restauración -------------------------------------------
function CrearPuntoRestauracion {
    Show-Alert -Tipo "Info" `
        -Titulo "Crear Punto de Restauración" `
        -Mensaje "Se creará un punto de restauración del sistema.`n`nEsto puede tardar hasta 1 minuto.`nNo cierre la ventana durante el proceso."

    Write-Host "📍 Creando punto de restauración..."
    try {
        Checkpoint-Computer -Description "Mantenimiento_$(Get-Date -Format 'yyyy-MM-dd_HH-mm')" -RestorePointType "MODIFY_SETTINGS"
        Write-Host "✅ Punto de restauración creado correctamente." -ForegroundColor Green
        Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Punto de restauración creado correctamente."
    }
    catch {
        Write-Host "⚠️ No se pudo crear el punto. Verifica que la Restauración del sistema está habilitada." -ForegroundColor Yellow
        Show-Alert -Tipo "Warning" -Titulo "Advertencia" `
            -Mensaje "No se pudo crear el punto de restauración.`n`nVerifica que la Restauración del sistema esté habilitada en:`nPanel de control → Sistema → Protección del sistema"
    }
}

# --- 2. Limpiar Archivos Temporales -------------------------------------------
function LimpiarArchivosTemporales {
    Show-Alert -Tipo "Info" `
        -Titulo "Limpiar Archivos Temporales" `
        -Mensaje "Se eliminarán archivos de las carpetas:`n`n  • %LOCALAPPDATA%\Temp`n  • C:\Windows\Temp`n  • C:\Windows\Prefetch`n`nLos archivos en uso por el sistema serán omitidos automáticamente.`nEsto es normal y no indica un error."

    Write-Host "🧹 Limpiando archivos temporales..."

    # Resolver la ruta del usuario real (GetFolderPath falla al elevar permisos)
    $userTemp = "$env:LOCALAPPDATA\Temp"

    # Definir cada ruta por separado para evitar que el array colapse en un string
    $folder1 = $userTemp
    $folder2 = "C:\Windows\Temp"
    $folder3 = "C:\Windows\Prefetch"
    $folders  = @($folder1, $folder2, $folder3)

    Write-Host "   Rutas a limpiar:"
    foreach ($f in $folders) { Write-Host "   → $f" -ForegroundColor Gray }

    $totalBorrados = 0
    $totalEnUso    = 0
    $totalErrores  = 0

    foreach ($folder in $folders) {
        Write-Host "`n   📁 Procesando: $folder"

        if (-not (Test-Path $folder)) {
            Write-Host "   ⚠️  Carpeta no encontrada, omitiendo." -ForegroundColor Yellow
            continue
        }

        $borrados = 0
        $enUso    = 0
        $errores  = 0

        # Ordenar de más profundo a más superficial para borrar hijos antes que padres
        $items = Get-ChildItem -Path $folder -Recurse -Force -ErrorAction SilentlyContinue |
                 Sort-Object { $_.FullName.Length } -Descending

        foreach ($item in $items) {
            try {
                Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                $borrados++
            }
            catch [System.IO.IOException] {
                $enUso++   # Archivo bloqueado por otro proceso — comportamiento normal
            }
            catch {
                $errores++
            }
        }

        $totalBorrados += $borrados
        $totalEnUso    += $enUso
        $totalErrores  += $errores

        Write-Host "   ✅ Borrados: $borrados  |  🔒 En uso (omitidos): $enUso  |  ❌ Errores: $errores" -ForegroundColor Green
    }

    Write-Host "`n📊 RESUMEN TOTAL:" -ForegroundColor Cyan
    Write-Host "   ✅ Archivos borrados : $totalBorrados" -ForegroundColor Green
    Write-Host "   🔒 En uso (omitidos) : $totalEnUso  ← Normal, Windows los tiene activos" -ForegroundColor Yellow
    Write-Host "   ❌ Errores           : $totalErrores" -ForegroundColor Red

    Show-Alert -Tipo "Info" -Titulo "Limpieza Completada" `
        -Mensaje "Limpieza de archivos temporales finalizada.`n`n✅ Borrados : $totalBorrados archivos`n🔒 En uso   : $totalEnUso archivos (omitidos, es normal)`n❌ Errores  : $totalErrores`n`nLos archivos 'en uso' se limpiarán al reiniciar el equipo."
}

# --- 3. Limpiar Caché de Iconos -----------------------------------------------
function LimpiarCacheIconos {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Limpiar Caché de Iconos" `
        -Mensaje "Esta operación reiniciará el Explorador de Windows (explorer.exe).`n`nEfecto: La barra de tareas y el escritorio desaparecerán momentáneamente y se restaurarán solos en 3-5 segundos.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "🎨 Limpiando caché de iconos (Windows 10/11)..."
    try {
        # Ruta correcta para Windows 10/11 (no la de Windows 7)
        $iconCachePath = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"

        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2

        # Eliminar todos los archivos iconcache_*.db
        Get-ChildItem -Path $iconCachePath -Filter "iconcache_*.db" -Force -ErrorAction SilentlyContinue |
            Remove-Item -Force -ErrorAction SilentlyContinue

        # Eliminar también thumbcache para miniaturas
        Get-ChildItem -Path $iconCachePath -Filter "thumbcache_*.db" -Force -ErrorAction SilentlyContinue |
            Remove-Item -Force -ErrorAction SilentlyContinue

        Start-Sleep -Seconds 1
        Start-Process explorer
        Write-Host "✅ Caché de iconos limpiada. Explorer reiniciado." -ForegroundColor Green
        Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Caché de iconos limpiada correctamente.`n`nSi algunos iconos aún se ven mal, reinicia el equipo para aplicar por completo."
    }
    catch {
        Write-Host "⚠️ Error al limpiar caché de iconos: $_" -ForegroundColor Yellow
        # Asegurarse de que Explorer vuelva a iniciar si algo falló
        if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) {
            Start-Process explorer
        }
    }
}

# --- 4. Limpiar Caché de Fuentes ----------------------------------------------
function LimpiarCacheFuentes {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Limpiar Caché de Fuentes" `
        -Mensaje "Esta operación detendrá temporalmente el servicio 'FontCache' de Windows para poder eliminar los archivos bloqueados.`n`nEl servicio se reiniciará automáticamente al terminar.`n`nPuede ser necesario reiniciar el equipo para que los cambios surtan efecto completo.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "📝 Limpiando caché de fuentes..."

    # Detener el servicio FontCache antes de borrar (evita archivos bloqueados)
    Write-Host "   Deteniendo servicio FontCache..."
    Stop-Service -Name "FontCache" -Force -ErrorAction SilentlyContinue
    Stop-Service -Name "FontCache3.0.0.0" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2

    $paths = @(
        "$env:LOCALAPPDATA\Microsoft\Windows\FontCache",
        "$env:WINDIR\ServiceProfiles\LocalService\AppData\Local\FontCache",
        "$env:WINDIR\System32\FNTCACHE.DAT"
    )

    foreach ($path in $paths) {
        Write-Host "   Limpiando: $path"
        if (Test-Path $path) {
            try {
                Remove-Item $path -Recurse -Force -ErrorAction Stop
                Write-Host "   ✅ OK" -ForegroundColor Green
            }
            catch {
                Write-Host "   ⚠️ No se pudo eliminar (puede requerir reinicio): $($_.Exception.Message)" -ForegroundColor Yellow
            }
        } else {
            Write-Host "   — No existe, omitiendo." -ForegroundColor Gray
        }
    }

    # Reiniciar el servicio FontCache
    Write-Host "   Reiniciando servicio FontCache..."
    Start-Service -Name "FontCache" -ErrorAction SilentlyContinue

    Write-Host "✅ Caché de fuentes limpiada." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Caché de fuentes limpiada.`n`nSe recomienda reiniciar el equipo para aplicar los cambios completamente."
}

# --- 5. Eliminar Temporales Windows Update ------------------------------------
function EliminarTemporalesWinUpdate {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Temporales de Windows Update" `
        -Mensaje "Esta operación detendrá momentáneamente el servicio de Windows Update para poder borrar los archivos de descarga en caché.`n`nEl servicio se reiniciará automáticamente al terminar.`n`nNinguna actualización instalada será afectada.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "🔄 Limpiando archivos temporales de Windows Update..."
    try {
        Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
        Write-Host "   Servicio detenido. Eliminando archivos..."
        Remove-Item "$env:WINDIR\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
        Start-Service -Name wuauserv -ErrorAction SilentlyContinue
        Write-Host "✅ Archivos temporales de Windows Update eliminados." -ForegroundColor Green
        Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Archivos temporales de Windows Update eliminados correctamente.`n`nLas próximas actualizaciones se descargarán nuevamente de forma automática."
    }
    catch {
        Write-Host "⚠️ Error: $_" -ForegroundColor Yellow
        Start-Service -Name wuauserv -ErrorAction SilentlyContinue
    }
}

# --- 6. Eliminar Instaladores Temporales --------------------------------------
function EliminarInstaladoresTemporales {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Eliminar Instaladores Temporales" `
        -Mensaje "Se eliminarán archivos .EXE y .MSI con más de 7 días de antigüedad de:`n`n  • Tu carpeta Descargas`n  • La carpeta Temp del sistema`n`n⚠️ IMPORTANTE: Si tienes instaladores que guardaste intencionalmente en Descargas, guárdalos en otro lugar ANTES de continuar.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "📦 Eliminando instaladores temporales (>7 días)..."
    $patterns = @(
        "$env:USERPROFILE\Downloads\*.exe",
        "$env:USERPROFILE\Downloads\*.msi",
        "$env:TEMP\*.exe",
        "$env:TEMP\*.msi"
    )
    $count = 0
    foreach ($pattern in $patterns) {
        $files = Get-ChildItem -Path $pattern -ErrorAction SilentlyContinue |
                 Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) }
        foreach ($file in $files) {
            try {
                Remove-Item $file.FullName -Force -ErrorAction Stop
                Write-Host "   🗑️ Eliminado: $($file.Name)" -ForegroundColor Gray
                $count++
            }
            catch {
                Write-Host "   ⚠️ No se pudo eliminar: $($file.Name)" -ForegroundColor Yellow
            }
        }
    }
    Write-Host "✅ $count archivos de instalación eliminados." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Completado" -Mensaje "✅ Se eliminaron $count archivos de instalación antiguos (>7 días)."
}

# --- 7. Limpiar Caché Tienda Microsoft ----------------------------------------
function LimpiarCacheTiendaMicrosoft {
    Show-Alert -Tipo "Info" `
        -Titulo "Limpiar Caché Tienda Microsoft" `
        -Mensaje "Se limpiará el caché de la Tienda Microsoft.`n`nSi la tienda está abierta, se cerrará automáticamente."

    Write-Host "🏪 Limpiando caché de la Tienda Microsoft..."
    try {
        Stop-Process -Name "WinStore.App" -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        # Limpiar caché INetCache del paquete de la tienda
        Get-ChildItem "$env:LOCALAPPDATA\Packages" -Filter "Microsoft.WindowsStore_*" -ErrorAction SilentlyContinue |
            ForEach-Object {
                Remove-Item "$($_.FullName)\AC\INetCache\*" -Recurse -Force -ErrorAction SilentlyContinue
            }
        # Resetear la tienda (método oficial Microsoft)
        Start-Process "wsreset.exe" -Wait -ErrorAction SilentlyContinue
        Write-Host "✅ Caché de Tienda Microsoft limpiada." -ForegroundColor Green
        Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Caché de la Tienda Microsoft limpiada correctamente."
    }
    catch {
        Write-Host "⚠️ Error: $_" -ForegroundColor Yellow
    }
}

# --- 8. Liberador de Espacio en Disco -----------------------------------------
function EjecutarLiberadorDisco {
    Show-Alert -Tipo "Info" `
        -Titulo "Liberador de Espacio en Disco" `
        -Mensaje "Se abrirá el Liberador de espacio en disco de Windows (cleanmgr).`n`nPaso 1: Selecciona las categorías que deseas limpiar y haz clic en OK.`nPaso 2: La limpieza se ejecutará automáticamente.`n`nEsto puede tardar varios minutos según el espacio a liberar."

    Write-Host "🗑️ Ejecutando Liberador de espacio en disco..."
    Start-Process cleanmgr -ArgumentList "/sageset:1" -Wait
    Start-Process cleanmgr -ArgumentList "/sagerun:1" -Wait
    Write-Host "✅ Liberador de espacio completado." -ForegroundColor Green
}

# --- 9. Reparar Sistema DISM + SFC --------------------------------------------
function RepararSistemaDISMsfc {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Reparar Archivos del Sistema" `
        -Mensaje "Esta operación ejecutará DISM y SFC para reparar archivos corruptos de Windows.`n`n⏱️ Tiempo estimado: 10 a 30 minutos`n🌐 DISM requiere conexión a Internet`n⚠️ No cierres la ventana durante el proceso`n`nEl progreso se mostrará en pantalla en tiempo real.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "🔧 Paso 1/2 — Ejecutando DISM (restaurar imagen del sistema)..." -ForegroundColor Cyan
    Write-Host "   Esto puede tardar 10-20 minutos. Por favor espere...`n"
    # Sin Out-Null para mostrar progreso real al usuario
    DISM.exe /Online /Cleanup-Image /RestoreHealth

    Write-Host "`n🔧 Paso 2/2 — Ejecutando SFC (verificar archivos del sistema)..." -ForegroundColor Cyan
    Write-Host "   Esto puede tardar 5-10 minutos. Por favor espere...`n"
    sfc /scannow

    Write-Host "`n✅ Reparación de sistema completada." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Reparación Completada" `
        -Mensaje "✅ DISM y SFC han finalizado.`n`nSe recomienda reiniciar el equipo para aplicar todas las reparaciones."
}

# --- 10. Chequeo de Disco CHKDSK ----------------------------------------------
function ChequeoDiscoCHKDSK {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Chequeo de Disco (CHKDSK)" `
        -Mensaje "Se realizará un escaneo del disco C: en busca de errores.`n`n⏱️ Tiempo estimado: 5 a 20 minutos según el tamaño del disco`n⚠️ No cierres la ventana durante el proceso`n`nEl progreso se mostrará en pantalla en tiempo real.`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "💿 Ejecutando CHKDSK en C: — por favor espere..."
    # Sin Out-Null para mostrar progreso real al usuario
    chkdsk C: /scan
    Write-Host "✅ Chequeo de disco completado." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "CHKDSK Completado" `
        -Mensaje "✅ Chequeo de disco finalizado.`n`nSi se detectaron errores que requieren reparación, ejecuta CHKDSK /f en el próximo reinicio."
}

# --- 11. Optimizar WIM --------------------------------------------------------
function OptimizarWIM {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Optimizar Componentes WIM" `
        -Mensaje "Esta operación limpiará componentes obsoletos y actualizaciones antiguas de Windows para liberar espacio.`n`n⏱️ Tiempo estimado: 5 a 20 minutos`n⚠️ No cierres la ventana durante el proceso`n⚠️ Una vez ejecutado, no se puede deshacer la eliminación de actualizaciones antiguas`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "📦 Paso 1/2 — Limpiando componentes obsoletos..." -ForegroundColor Cyan
    DISM.exe /Online /Cleanup-Image /StartComponentCleanup
    Write-Host "`n📦 Paso 2/2 — Eliminando actualizaciones superseded..." -ForegroundColor Cyan
    DISM.exe /Online /Cleanup-Image /SPSuperseded
    Write-Host "✅ Optimización WIM completada." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Optimización Completada" -Mensaje "✅ Optimización de componentes WIM completada correctamente."
}

# --- 12. Eliminar Logs Antiguos -----------------------------------------------
function EliminarLogsAntiguos {
    Show-Alert -Tipo "Info" `
        -Titulo "Eliminar Logs Antiguos" `
        -Mensaje "Se eliminarán archivos de registro (.log, .evtx) con más de 30 días de antigüedad de las carpetas de sistema.`n`nEsto no afecta al funcionamiento de Windows."

    Write-Host "📋 Eliminando logs con más de 30 días de antigüedad..."
    $folders = @(
        "C:\Windows\Logs",
        "C:\Windows\System32\winevt\Logs",
        "$env:ProgramData\Microsoft\Windows\WER",
        "C:\Windows\Minidump"
    )
    $totalBorrados = 0
    foreach ($folder in $folders) {
        if (Test-Path $folder) {
            $archivos = Get-ChildItem -Path $folder -Recurse -File -ErrorAction SilentlyContinue |
                        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) }
            foreach ($archivo in $archivos) {
                try {
                    Remove-Item $archivo.FullName -Force -ErrorAction Stop
                    $totalBorrados++
                }
                catch { }
            }
            Write-Host "   ✅ $folder procesado." -ForegroundColor Green
        }
    }
    Write-Host "✅ $totalBorrados logs antiguos eliminados." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Completado" -Mensaje "✅ Se eliminaron $totalBorrados archivos de log con más de 30 días de antigüedad."
}

# --- 13. Limpiar Historial y Portapapeles -------------------------------------
function LimpiarHistorialPortapapeles {
    Show-Alert -Tipo "Info" `
        -Titulo "Limpiar Historial y Portapapeles" `
        -Mensaje "Se eliminarán:`n`n  • Historial de archivos recientes del sistema`n  • Contenido actual del portapapeles`n`nEsto es útil para privacidad y no afecta tus archivos."

    Write-Host "🗂️ Limpiando historial y portapapeles..."
    Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\AutomaticDestinations\*" -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\CustomDestinations\*" -Force -ErrorAction SilentlyContinue
    [System.Windows.Clipboard]::Clear()
    Write-Host "✅ Historial y portapapeles limpiados." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Historial de recientes y portapapeles limpiados correctamente."
}

# --- 14. Liberar Tareas Inactivas del Sistema ---------------------------------
function OptimizarRAM {
    Show-Alert -Tipo "Info" `
        -Titulo "Liberar Tareas Inactivas del Sistema" `
        -Mensaje "Esta opción ejecutará las tareas diferidas del sistema operativo que están pendientes en segundo plano (ProcessIdleTasks).`n`nEfecto real: Puede liberar recursos al forzar que Windows complete tareas de mantenimiento postergadas.`n`n⏱️ Puede tardar unos segundos."

    Write-Host "🧠 Ejecutando tareas inactivas del sistema..."
    rundll32 advapi32.dll,ProcessIdleTasks
    Write-Host "✅ Tareas inactivas completadas." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Completado" -Mensaje "✅ Tareas diferidas del sistema ejecutadas correctamente."
}

# --- 15. Plan de Energía Alto Rendimiento -------------------------------------
function PlanEnergiaAltoRendimiento {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Plan de Energía" `
        -Mensaje "Se activará el plan de energía 'Alto rendimiento'.`n`nEfectos:`n  ✅ Mayor rendimiento del procesador`n  ⚠️ Mayor consumo eléctrico`n  ⚠️ En laptops: reduce la duración de la batería`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "⚡ Aplicando plan de energía Alto rendimiento..."
    # Intentar primero el GUID estándar de Alto rendimiento
    $resultado = powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>&1
    if ($LASTEXITCODE -ne 0) {
        # Si no existe, crearlo desde la plantilla
        Write-Host "   Plan no encontrado, creando desde plantilla..." -ForegroundColor Yellow
        powercfg -duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
        powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    }
    Write-Host "✅ Plan de energía 'Alto rendimiento' activado." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Plan de energía 'Alto rendimiento' activado correctamente."
}

# --- 16. Limpiar Caché DNS ----------------------------------------------------
function LimpiarCacheDNS {
    Show-Alert -Tipo "Info" `
        -Titulo "Limpiar Caché DNS" `
        -Mensaje "Se limpiará el caché de resolución DNS.`n`nÚtil para solucionar problemas de conexión a sitios web o cuando un sitio muestra una IP desactualizada.`n`nLas primeras cargas de páginas web pueden ser ligeramente más lentas hasta que el caché se regenere."

    Write-Host "🌐 Limpiando caché DNS..."
    ipconfig /flushdns
    Write-Host "✅ Caché DNS limpiada." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Éxito" -Mensaje "✅ Caché DNS limpiada correctamente."
}

# --- 17. Desfragmentar / Optimizar Discos -------------------------------------
function DesfragmentarOptimizarDiscos {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Optimizar Discos" `
        -Mensaje "Esta operación detectará automáticamente el tipo de cada disco:`n`n  💿 HDD (disco duro)  → Desfragmentación`n  ⚡ SSD (unidad sólida) → TRIM (no desfragmenta para no dañar el SSD)`n`n⏱️ Tiempo estimado: 5 minutos (SSD) a 1 hora (HDD muy fragmentado)`n⚠️ No apagues el equipo durante el proceso`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "🛠️ Detectando y optimizando discos..."
    $discos = Get-PhysicalDisk -ErrorAction SilentlyContinue
    $volumes = Get-Volume | Where-Object { $_.DriveLetter -ne $null -and $_.DriveType -eq 'Fixed' }

    foreach ($vol in $volumes) {
        $letra = $vol.DriveLetter
        Write-Host "`n   💽 Disco $letra — Detectando tipo..."

        # Detectar si es SSD
        $esSSD = $false
        try {
            $partition = Get-Partition -DriveLetter $letra -ErrorAction SilentlyContinue
            if ($partition) {
                $disk = Get-Disk -Number $partition.DiskNumber -ErrorAction SilentlyContinue
                if ($disk) {
                    $physical = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq $disk.Number } -ErrorAction SilentlyContinue
                    if ($physical -and $physical.MediaType -eq 'SSD') { $esSSD = $true }
                }
            }
        }
        catch { }

        if ($esSSD) {
            Write-Host "   ⚡ SSD detectado — Ejecutando TRIM (no desfragmenta)..." -ForegroundColor Cyan
            Optimize-Volume -DriveLetter $letra -ReTrim -Verbose
        } else {
            Write-Host "   💿 HDD detectado — Desfragmentando..." -ForegroundColor Cyan
            Optimize-Volume -DriveLetter $letra -Defrag -Verbose
        }
        Write-Host "   ✅ Disco $letra optimizado." -ForegroundColor Green
    }

    Write-Host "`n✅ Todos los discos optimizados." -ForegroundColor Green
    Show-Alert -Tipo "Info" -Titulo "Optimización Completada" -Mensaje "✅ Todos los discos han sido optimizados correctamente."
}

# --- 18. Escaneo de Virus con MSRT --------------------------------------------
function EscaneoVirusMRST {
    $continuar = Show-Alert -Tipo "Confirm" `
        -Titulo "⚠️ Atención — Escaneo de Virus (MSRT)" `
        -Mensaje "Se descargará y ejecutará la Herramienta de Eliminación de Software Malintencionado de Microsoft (MSRT).`n`n🌐 Requiere conexión a Internet para descargar (~25 MB)`n⏱️ Tiempo estimado: 30 a 60 minutos`n🛡️ Herramienta oficial y gratuita de Microsoft`n⚠️ No cierres la ventana durante el escaneo`n`n¿Deseas continuar?"

    if (-not $continuar) {
        Write-Host "   Operación cancelada por el usuario." -ForegroundColor Yellow
        return
    }

    Write-Host "🛡️ Descargando e iniciando Malicious Software Removal Tool..."
    try {
        $url  = "https://go.microsoft.com/fwlink/?LinkID=99195&arch=x64"
        $path = "$env:TEMP\MSRT.exe"

        if (-not (Test-Path $path)) {
            Write-Host "   Descargando MSRT (~25 MB)..."
            Invoke-WebRequest -Uri $url -OutFile $path -UseBasicParsing
            Write-Host "   Descarga completada." -ForegroundColor Green
        } else {
            Write-Host "   Archivo ya descargado, usando versión en caché." -ForegroundColor Gray
        }

        Write-Host "   Iniciando escaneo... (puede tardar 30-60 minutos)"
        # /F = escaneo completo | /Q = modo silencioso sin UI visible
        Start-Process -FilePath $path -ArgumentList "/F /Q" -Wait
        Write-Host "✅ Escaneo antivirus finalizado." -ForegroundColor Green
        Show-Alert -Tipo "Info" -Titulo "Escaneo Completado" `
            -Mensaje "✅ El escaneo de MSRT ha finalizado.`n`nPara ver el reporte detallado:`nC:\Windows\debug\mrt.log"
    }
    catch {
        Write-Host "⚠️ Error al ejecutar el escaneo: $_" -ForegroundColor Yellow
        Show-Alert -Tipo "Warning" -Titulo "Error" `
            -Mensaje "No se pudo completar el escaneo.`n`nVerifica tu conexión a Internet e inténtalo nuevamente."
    }
}

# =============================================================================
# MENÚ PRINCIPAL — BUCLE
# =============================================================================
Show-UserManual

while ($true) {
    $selected = Show-InteractiveMenu -Options $menuOptions

    if ($selected -eq -1 -or $menuOptions[$selected].Name -like "*SALIR*") {
        Write-Host "`nGracias por usar el script. ¡Hasta luego!" -ForegroundColor Cyan
        break
    }

    $funcMap = @{
        0  = { CrearPuntoRestauracion }
        1  = { LimpiarArchivosTemporales }
        2  = { LimpiarCacheIconos }
        3  = { LimpiarCacheFuentes }
        4  = { EliminarTemporalesWinUpdate }
        5  = { EliminarInstaladoresTemporales }
        6  = { LimpiarCacheTiendaMicrosoft }
        7  = { EjecutarLiberadorDisco }
        8  = { RepararSistemaDISMsfc }
        9  = { ChequeoDiscoCHKDSK }
        10 = { OptimizarWIM }
        11 = { EliminarLogsAntiguos }
        12 = { LimpiarHistorialPortapapeles }
        13 = { OptimizarRAM }
        14 = { PlanEnergiaAltoRendimiento }
        15 = { LimpiarCacheDNS }
        16 = { DesfragmentarOptimizarDiscos }
        17 = { EscaneoVirusMRST }
    }

    $name = $menuOptions[$selected].Name
    ConfirmAndRun $name $funcMap[$selected]
}
