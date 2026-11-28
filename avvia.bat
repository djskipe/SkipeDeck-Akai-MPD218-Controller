@echo off
setlocal
cd /d "%~dp0"
title SkipeDeck - Avvio

echo ========================================
echo       SkipeDeck - Akai MPD218
echo ========================================
echo.

if not exist "%~dp0midi_streamdeck.py" (
    echo [ERRORE] midi_streamdeck.py non trovato nella cartella del launcher.
    pause
    exit /b 1
)

where python >nul 2>&1
if errorlevel 1 (
    echo [ERRORE] Python non e' installato o non e' nel PATH.
    echo Installa Python 3.8 o superiore da https://www.python.org/downloads/windows/
    echo Durante l'installazione abilita "Add Python to PATH" e Tkinter.
    pause
    exit /b 1
)

python --version
python -m pip --version >nul 2>&1
if errorlevel 1 (
    echo [ERRORE] pip non disponibile. Esegui: python -m ensurepip --upgrade
    pause
    exit /b 1
)

rem Il marker contiene l'hash del manifest: reinstallare solo se cambia.
python -c "import hashlib,pathlib,sys; p=pathlib.Path(r'%~dp0requirements.txt'); m=pathlib.Path(r'%~dp0.deps_ok'); sys.exit(0 if p.exists() and m.exists() and m.read_text().strip()==hashlib.sha256(p.read_bytes()).hexdigest() else 1)" >nul 2>&1
if errorlevel 1 goto INSTALL_DEPS
echo Dipendenze gia' verificate; salto pip.
goto START_APP

:INSTALL_DEPS
echo.
echo Installazione/verifica dipendenze da requirements.txt...
python -m pip install -r "%~dp0requirements.txt"
if errorlevel 1 (
    echo.
    echo [ERRORE] Installazione delle dipendenze non riuscita.
    pause
    exit /b 1
)
python -c "import hashlib,pathlib; p=pathlib.Path(r'%~dp0requirements.txt'); pathlib.Path(r'%~dp0.deps_ok').write_text(hashlib.sha256(p.read_bytes()).hexdigest(), encoding='ascii')" >nul 2>&1
if errorlevel 1 echo [AVVISO] Impossibile creare il marker dipendenze; pip verra' ricontrollato al prossimo avvio.

:START_APP
echo.
echo Avvio SkipeDeck senza console...
rem Preferisci pythonw accoppiato allo stesso interprete usato da pip.
for /f "delims=" %%I in ('python -c "import sys; print(sys.executable)" 2^>nul') do set "PYTHON_EXE=%%I"
if defined PYTHON_EXE for %%I in ("%PYTHON_EXE%") do set "PYTHONW_EXE=%%~dpIpythonw.exe"
if defined PYTHONW_EXE if exist "%PYTHONW_EXE%" (
    start "" /b "%PYTHONW_EXE%" "%~dp0midi_streamdeck.py"
    exit /b 0
)

where pyw >nul 2>&1
if not errorlevel 1 (
    start "" /b pyw "%~dp0midi_streamdeck.py"
    exit /b 0
)
where py >nul 2>&1
if not errorlevel 1 (
    start "" /b py -w "%~dp0midi_streamdeck.py"
    exit /b 0
)

echo [ERRORE] pythonw.exe, pyw e py -w non sono disponibili per avviare l'app senza console.
pause
exit /b 1
