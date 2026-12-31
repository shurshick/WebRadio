@echo off
chcp 65001 >nul
echo =============================================
echo  Sonara Radio — Установщик таймера выключения
echo =============================================
echo.

set "APP_DIR=%LOCALAPPDATA%\SonaraRadio\"
if not exist "%APP_DIR%" mkdir "%APP_DIR%" || goto failed
set "VBS=%APP_DIR%shutdown-now.vbs"
set "UNI=%APP_DIR%uninstall-shutdown.bat"

:: Создаём VBS-helper с подтверждением и задержкой 30 сек
> "%VBS%" echo Set shell = CreateObject("WScript.Shell") || goto failed
>> "%VBS%" echo Dim res || goto failed
>> "%VBS%" echo res = shell.Popup("Sonara Radio: таймер сна завершён." ^& Chr(13) ^& Chr(10) ^& "Выключить компьютер через 30 секунд?" ^& Chr(13) ^& Chr(10) ^& "Windows может принудительно закрыть приложения. Сохраните работу." ^& Chr(13) ^& Chr(10) ^& "Нажмите ОК для подтверждения или Отмена.", 25, "Sonara Radio — Автовыключение", 1) || goto failed
>> "%VBS%" echo If res = 1 Then || goto failed
>> "%VBS%" echo     shell.Run "shutdown /s /t 30", 0, False || goto failed
>> "%VBS%" echo End If || goto failed

:: Создаём скрипт удаления
> "%UNI%" echo @echo off || goto failed
>> "%UNI%" echo reg delete "HKCU\Software\Classes\sonarashutdown" /f ^>nul 2^>^&1 ^|^| exit /b 1 || goto failed
>> "%UNI%" echo if exist "%VBS%" del /f /q "%VBS%" || goto failed
>> "%UNI%" echo if exist "%VBS%" exit /b 1 || goto failed
>> "%UNI%" echo echo Sonara Radio shutdown protocol removed. || goto failed
>> "%UNI%" echo pause || goto failed
>> "%UNI%" echo del /f /q "%%~f0" || goto failed

:: Регистрируем URI-протокол sonarashutdown:
reg add "HKCU\Software\Classes\sonarashutdown" /ve /d "URL:Sonara Shutdown" /f >nul || goto failed
reg add "HKCU\Software\Classes\sonarashutdown" /v "URL Protocol" /d "" /f >nul || goto failed
reg add "HKCU\Software\Classes\sonarashutdown\shell\open\command" /ve /t REG_SZ /d "\"wscript.exe\" \"%VBS%\"" /f >nul || goto failed

echo.
echo [OK] Установка завершена!
echo       Протокол sonarashutdown: зарегистрирован.
echo       VBS-helper: %VBS%
echo       Деинсталлятор: %UNI%
echo.
echo  Функция "Выключить ПК" в Sonara Radio теперь работает.
echo  Перед выключением появится окно подтверждения на 25 секунд.
echo  Для отмены установки запустите: %UNI%
echo.
pause
exit /b 0

:failed
echo [ОШИБКА] Установка не завершена. Проверьте доступ к папке SonaraRadio и реестру пользователя.
pause
exit /b 1
