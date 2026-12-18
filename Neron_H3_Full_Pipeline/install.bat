@echo off
chcp 65001 >nul
setlocal
echo ============================================
echo   Neron H3 Full Pipeline - установка
echo ============================================
echo.
set "COMFY=%~1"
if "%COMFY%"=="" set /p "COMFY=Путь к папке ComfyUI (где лежит custom_nodes): "
if not exist "%COMFY%\custom_nodes" (
  echo [!] Не найдено: "%COMFY%\custom_nodes"
  pause
  exit /b 1
)

set "DST=%COMFY%\custom_nodes\Neron_H3_Full_Pipeline"
echo - копирую Neron_H3_Full_Pipeline в custom_nodes
robocopy "%~dp0." "%DST%" /E /XD __pycache__ vendor sessions /XF last_selection.json *.part /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 (
  echo [!] Не удалось скопировать файлы
  pause
  exit /b 1
)

echo - ставлю Python-зависимости
set "PY="
if exist "%COMFY%\.venv\Scripts\python.exe" set "PY=%COMFY%\.venv\Scripts\python.exe"
if not defined PY if exist "%COMFY%\..\python_embeded\python.exe" set "PY=%COMFY%\..\python_embeded\python.exe"
if not defined PY set "PY=python"
"%PY%" -m pip install -r "%~dp0requirements.txt"

if not exist "%COMFY%\models\LLM" mkdir "%COMFY%\models\LLM"

echo.
echo Готово. Перезапустите ComfyUI и перетащите workflows\Neron_H3_Full_Pipeline.json на холст.
echo Модели - см. README.md
pause
