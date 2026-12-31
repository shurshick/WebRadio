@echo off
chcp 65001 >nul
echo ==============================================
echo  Sonara Radio — Удаление таймера выключения
echo ==============================================
echo.

reg delete "HKCU\Software\Classes\sonarashutdown" /f >nul 2>&1
if exist "%LOCALAPPDATA%\SonaraRadio\shutdown-now.vbs" del /f /q "%LOCALAPPDATA%\SonaraRadio\shutdown-now.vbs"
if exist "%LOCALAPPDATA%\SonaraRadio\uninstall-shutdown.bat" del /f /q "%LOCALAPPDATA%\SonaraRadio\uninstall-shutdown.bat"

reg query "HKCU\Software\Classes\sonarashutdown" >nul 2>&1 && goto failed
if exist "%LOCALAPPDATA%\SonaraRadio\shutdown-now.vbs" goto failed
if exist "%LOCALAPPDATA%\SonaraRadio\uninstall-shutdown.bat" goto failed

echo.
echo [OK] Протокол sonarashutdown: и связанные файлы успешно удалены.
echo.
pause
exit /b 0

:failed
echo [ОШИБКА] Не удалось удалить все компоненты Sonara Radio.
pause
exit /b 1
