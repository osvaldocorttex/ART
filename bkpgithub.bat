@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

rem --- Localiza o git (PATH ou instalacoes padrao) ---
set "GIT=git"
where git >nul 2>nul
if errorlevel 1 (
    set "GIT="
    if exist "%ProgramFiles%\Git\cmd\git.exe" set "GIT=%ProgramFiles%\Git\cmd\git.exe"
    if exist "%ProgramFiles(x86)%\Git\cmd\git.exe" set "GIT=%ProgramFiles(x86)%\Git\cmd\git.exe"
    if exist "%LOCALAPPDATA%\Programs\Git\cmd\git.exe" set "GIT=%LOCALAPPDATA%\Programs\Git\cmd\git.exe"
)
if not defined GIT (
    echo.
    echo ERRO: Git nao encontrado neste computador.
    echo Instale em https://git-scm.com/download/win e rode este script de novo.
    echo.
    pause
    exit /b 1
)

rem --- Mensagem do commit com data e hora ---
for /f "delims=" %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm'"') do set "DATAHORA=%%i"

echo ==== git add ====
"%GIT%" add .

echo.
echo ==== git commit ====
"%GIT%" commit -m "Backup %DATAHORA%"

echo.
echo ==== git pull (traz alteracoes do GitHub) ====
"%GIT%" pull --no-rebase --no-edit origin main
if errorlevel 1 (
    "%GIT%" merge --abort >nul 2>nul
    echo.
    echo *** CONFLITO: o GitHub tem alteracoes que conflitam com este PC. ***
    echo *** Nada foi enviado. Peca ajuda antes de continuar.           ***
    echo.
    pause
    exit /b 1
)

echo.
echo ==== git push ====
"%GIT%" push
if errorlevel 1 (
    echo.
    echo *** ERRO no push - o backup NAO foi enviado ao GitHub. ***
    echo.
    pause
    exit /b 1
)

echo.
echo ==== git status ====
"%GIT%" status

echo.
echo Se aparecer "nothing to commit, working tree clean"
echo e "up to date with 'origin/...'", o backup foi feito corretamente.
echo.
pause
endlocal
