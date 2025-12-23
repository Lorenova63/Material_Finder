@echo off
setlocal enabledelayedexpansion

REM Definizione della destinazione
set "DEST_DIR=c:\Users\NVL\AppData\Roaming\SketchUp\SketchUp 2026\SketchUp\Plugins"
set "APP_DIR=App"

REM Definizione delle esclusioni (array facilmente modificabile)
rem set "exclusions[0]=NVL_Material_Finder.rb"
set "exclusions[0]=deploy.bat"
set "exclusions[1]=Develop"
REM Aggiungi altre esclusioni qui se necessario
REM set "exclusions[3]=altro_file_o_cartella"

REM Directory sorgente App con slash finale
set "SOURCE_DIR=%~dp0"
REM Directory sorgente corrente senza slash finale
rem set "SOURCE_DIR=%SOURCE_DIR:~0,-1%"

REM Costruisci le opzioni di esclusione per robocopy
set "EXCLUDE_FILES="
set "EXCLUDE_DIRS="
for /L %%i in (0,1,100) do (
    if defined exclusions[%%i] (
        set "item=!exclusions[%%i]!"
        echo !item! | findstr "\." >nul
        if errorlevel 1 (
            set "EXCLUDE_DIRS=!EXCLUDE_DIRS! !item!"
        ) else (
            set "EXCLUDE_FILES=!EXCLUDE_FILES! !item!"
        )
    ) else (
        goto :endloop
    )
)
:endloop


set "XF_OPT="
if defined EXCLUDE_FILES set "XF_OPT=/XF %EXCLUDE_FILES%"
set "XD_OPT="
if defined EXCLUDE_DIRS set "XD_OPT=/XD %EXCLUDE_DIRS%"

REM Verifica directory destinazione
if not exist "%DEST_DIR%" (
    echo Directory destinazione non esiste. Creandola.
    mkdir "%DEST_DIR%"
    if errorlevel 1 (
        echo Fallito nella creazione della directory destinazione.
        pause
        exit /b 1
    )
)

echo.
echo ****************************
echo Copio tutti i file e cartelle
echo da %SOURCE_DIR%
echo a %DEST_DIR%
echo ESCLUDENDO
echo File: %EXCLUDE_FILES%
echo Cartelle: %EXCLUDE_DIRS% 
echo ****************************
pause

robocopy "%SOURCE_DIR%%APP_DIR%" "%DEST_DIR%" /E /NJH /NJS /NP %XF_OPT% %XD_OPT%

if errorlevel 8 (
    echo Fallito nella copia dei file e cartelle.
) else (
    echo File e cartelle copiati con successo.
)