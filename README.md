# 🛠️ Herramienta de Mantenimiento y Limpieza de Windows
**WMT by IA & NXZ** — Script de mantenimiento y optimización para Windows 10/11, creado con IA bajo los prompts del usuario **nxz**.

---

## ⚡ Inicio rápido

1. Descarga los dos archivos del repositorio:
   - `Ejecuta_script.bat`
   - `WMT_by_IAandNXZ.ps1`
2. Colócalos en la **misma carpeta**
3. Clic derecho en `Ejecuta_script.bat` → **Ejecutar como administrador**

> ⚠️ El script **requiere permisos de administrador**. Sin ellos no podrá ejecutarse.

---

## 📋 Requisitos

| Requisito | Detalle |
|---|---|
| Sistema operativo | Windows 10 o Windows 11 |
| Permisos | Administrador |
| PowerShell | 5.1 (incluido en Windows 10/11 por defecto) |
| Conexión a Internet | Solo para las opciones 9 (DISM), 11 (WIM) y 18 (Antivirus) |

---

## 🎯 ¿Qué hace este script?

Un menú interactivo con 18 opciones de mantenimiento usando exclusivamente herramientas oficiales de Microsoft. Navega con las flechas ↑↓ y confirma con ENTER.

| # | Función | Descripción |
|---|---|---|
| 1 | Crear Punto de Restauración | Crea un backup del sistema antes de optimizar |
| 2 | Limpiar archivos temporales | Limpia `%temp%`, `C:\Windows\Temp` y `Prefetch` |
| 3 | Limpiar caché de iconos | Corrige iconos corruptos o lentos (reinicia Explorer) |
| 4 | Limpiar caché de fuentes | Evita errores visuales de tipografías |
| 5 | Temporales Windows Update | Libera espacio de descargas obsoletas de actualizaciones |
| 6 | Instaladores temporales | Borra `.exe` y `.msi` antiguos (>7 días) de Descargas y Temp |
| 7 | Caché Tienda Microsoft | Limpia caché de la Microsoft Store |
| 8 | Liberador de espacio en disco | Abre `cleanmgr` con selección manual de categorías |
| 9 | Reparar sistema (DISM + SFC) | Repara archivos corruptos de Windows (10–30 min) |
| 10 | Chequeo de disco (CHKDSK) | Detecta y repara errores en el disco C: |
| 11 | Optimizar WIM | Elimina actualizaciones antiguas para liberar espacio (5–20 min) |
| 12 | Eliminar logs antiguos | Borra registros del sistema con más de 30 días |
| 13 | Historial y portapapeles | Limpia archivos recientes y portapapeles (privacidad) |
| 14 | Liberar tareas inactivas | Ejecuta tareas diferidas del sistema en segundo plano |
| 15 | Plan energía Alto rendimiento | Activa el perfil de máximo rendimiento del procesador |
| 16 | Limpiar caché DNS | Soluciona problemas de conexión a sitios web |
| 17 | Desfragmentar / Optimizar discos | Defrag en HDD · TRIM en SSD (detección automática) |
| 18 | Escaneo de virus (MSRT) | Descarga y ejecuta la herramienta antivirus oficial de Microsoft |

---

## 🖥️ Cómo usar el menú

```
↑ ↓       Navegar entre opciones
ENTER     Seleccionar opción
S / N     Confirmar o cancelar la ejecución
ESC       Salir al menú principal
```

Cada opción muestra una **ventana de alerta** antes de ejecutarse explicando qué hará y cuánto puede tardar. Las operaciones más delicadas piden confirmación explícita con **Sí / No**.

---

## ⚠️ Antes de usar

- **Guarda** todos tus documentos y trabajos abiertos antes de comenzar
- Se recomienda empezar siempre por la **opción 1** (Punto de Restauración) como medida de seguridad
- Las opciones 3 y 4 reinician el Explorador de Windows momentáneamente — el escritorio parpadeará y se restaurará solo
- Las opciones 9, 10, 11 y 18 pueden tardar entre 10 minutos y 1 hora dependiendo del equipo
- La opción 6 elimina `.exe` y `.msi` de tu carpeta **Descargas** — mueve los que quieras conservar antes de ejecutarla

---

## 🔧 Solución de problemas

**La ventana se cierra inmediatamente al abrir**
> Verifica que el archivo `.ps1` esté guardado con codificación **UTF-8 BOM**. En VS Code: esquina inferior derecha → click en la codificación → "Save with encoding" → `UTF-8 with BOM`. En Notepad++: menú Codificación → `UTF-8 con BOM`.

**"No se puede ejecutar scripts en este sistema"**
> PowerShell tiene restricciones de ejecución. El `.bat` las omite automáticamente con `-ExecutionPolicy Bypass`. Si ejecutas el `.ps1` directamente, abre PowerShell como administrador y ejecuta:
> ```powershell
> Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
> ```

**"Debe ejecutarse como ADMINISTRADOR"**
> Clic derecho en `Ejecuta_script.bat` → **Ejecutar como administrador**. No hagas doble clic normal.

**Algunos archivos temporales no se borraron**
> Los archivos marcados como 🔒 *En uso* están siendo usados activamente por Windows o alguna aplicación. Es comportamiento normal — se liberarán al reiniciar el equipo.

---

## 📁 Estructura del repositorio

```
📦 repositorio
 ├── Ejecuta_script.bat       ← Punto de entrada, ejecutar este archivo
 ├── WMT_by_IAandNXZ.ps1      ← Script principal con toda la lógica
 ├── LICENSE
 └── README.md
```

---

## 📄 Licencia

Uso personal libre. Creado con fines de mantenimiento doméstico y educativo.
