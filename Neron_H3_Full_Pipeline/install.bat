@echo off
chcp 65001 >nul
setlocal
echo ============================================
echo   Neron H3 Full Pipeline - установка нод
echo ============================================
echo.
set "COMFY=%~1"
if "%COMFY%"=="" set /p "COMFY=Путь к папке ComfyUI (где лежит custom_nodes): "
if not exist "%COMFY%\custom_nodes" (
  echo [!] Не найдено: "%COMFY%\custom_nodes"
  pause
  exit /b 1
)

set "SRC=%~dp0custom_nodes"
for %%p in (neron_h3_engine_v2 neron_autoprompter_studio neron_clarity_studio neron_video_combine NeronTheme) do (
  echo - копирую %%p
  xcopy "%SRC%\%%p" "%COMFY%\custom_nodes\%%p\" /E /I /Y /Q >nul
)

set "HAS_CR="
for /d %%d in ("%COMFY%\custom_nodes\ComfyUI_Comfyroll_CustomNodes*") do set "HAS_CR=1"
if not defined HAS_CR (
  echo - скачиваю Comfyroll Custom Nodes (нужен для ноды "CR Prompt Text")
  git clone https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes "%COMFY%\custom_nodes\ComfyUI_Comfyroll_CustomNodes"
  if errorlevel 1 echo [!] git не найден - скачайте пак вручную: https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes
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
