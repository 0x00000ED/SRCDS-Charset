@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

for /f %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "C_RED=%ESC%[91m"
set "C_GREEN=%ESC%[92m"
set "C_YELLOW=%ESC%[93m"
set "C_LIGHTGRAY=%ESC%[37m"
set "C_DARKGRAY=%ESC%[90m"
set "C_RESET=%ESC%[0m"

set "UI_LANG="
for /f "tokens=3" %%a in ('reg query "HKCU\Control Panel\Desktop" /v PreferredUILanguages 2^>nul') do set "UI_LANG=%%a"
if not defined UI_LANG (
    for /f "tokens=3" %%a in ('reg query "HKCU\Control Panel\International" /v LocaleName 2^>nul') do set "UI_LANG=%%a"
)

if /i "%UI_LANG:~0,2%"=="ru" (
    goto SET_RU
) else (
    goto SET_EN
)

:SET_RU
title Кодировка SRCDS by 0x00000ED
set "MSG_ERR_NOT_FOUND=%C_RED%Файл запуска сервера не найден%C_RESET%"
set "MSG_SEL_1= %C_YELLOW%1:%C_LIGHTGRAY% srcds.exe%C_RESET%"
set "MSG_SEL_2= %C_YELLOW%2:%C_LIGHTGRAY% srcds_win64.exe%C_RESET%"
set "MSG_SEL_3= %C_YELLOW%3:%C_LIGHTGRAY% Оба%C_RESET%"
set "MSG_SEL_Q= %C_YELLOW%Q:%C_LIGHTGRAY% Выход%C_RESET%"
set "MSG_TARGET=%C_LIGHTGRAY%Файл:%C_RESET%"
set "MSG_REG=   %C_LIGHTGRAY%Путь:%C_RESET%"
set "MSG_OPT1= %C_YELLOW%1:%C_LIGHTGRAY% Включить UTF-8 и шрифт Consolas%C_RESET%"
set "MSG_OPT2= %C_YELLOW%2:%C_LIGHTGRAY% Выключить UTF-8 и удалить запись из реестра%C_RESET%"
set "MSG_OPTQ= %C_YELLOW%Q:%C_LIGHTGRAY% Назад%C_RESET%"
set "MSG_PROMPT=%C_GREEN%Выберите вариант:%C_RESET%"
set "MSG_OK_ON= %C_GREEN%Кодировка UTF-8 и шрифт Consolas применены.%C_RESET%"
set "MSG_OK_OFF= %C_GREEN%Раздел пути удален из реестра. Восстановлены настройки по умолчанию.%C_RESET%"
set "MSG_EXIT=%C_DARKGRAY%Нажмите любую клавишу для выхода...%C_RESET%"
goto DETECT_FILES

:SET_EN
title SRCDS Charset by 0x00000ED
set "MSG_ERR_NOT_FOUND=%C_RED%Server executable file not found%C_RESET%"
set "MSG_SEL_1= %C_YELLOW%1:%C_LIGHTGRAY% srcds.exe%C_RESET%"
set "MSG_SEL_2= %C_YELLOW%2:%C_LIGHTGRAY% srcds_win64.exe%C_RESET%"
set "MSG_SEL_3= %C_YELLOW%3:%C_LIGHTGRAY% Both%C_RESET%"
set "MSG_SEL_Q= %C_YELLOW%Q:%C_LIGHTGRAY% Quit%C_RESET%"
set "MSG_TARGET=%C_LIGHTGRAY%File:%C_RESET%"
set "MSG_REG=   %C_LIGHTGRAY%Path:%C_RESET%"
set "MSG_OPT1= %C_YELLOW%1:%C_LIGHTGRAY% Enable UTF-8 and Consolas font%C_RESET%"
set "MSG_OPT2= %C_YELLOW%2:%C_LIGHTGRAY% Disable UTF-8 and delete registry entry%C_RESET%"
set "MSG_OPTQ= %C_YELLOW%Q:%C_LIGHTGRAY% Back%C_RESET%"
set "MSG_PROMPT=%C_GREEN%Select option:%C_RESET%"
set "MSG_OK_ON= %C_GREEN%UTF-8 encoding and Consolas font applied.%C_RESET%"
set "MSG_OK_OFF= %C_GREEN%Registry path entry deleted. Default settings restored.%C_RESET%"
set "MSG_EXIT=%C_DARKGRAY%Press any key to exit...%C_RESET%"
goto DETECT_FILES

:DETECT_FILES
echo.
set "HAS_32=0"
set "HAS_64=0"

if exist "%~dp0srcds.exe" set "HAS_32=1"
if exist "%~dp0srcds_win64.exe" set "HAS_64=1"

if "%HAS_32%"=="0" if "%HAS_64%"=="0" (
    echo  %MSG_ERR_NOT_FOUND%
    echo.
    echo %MSG_EXIT%
    pause >nul
    exit /b
)

if "%HAS_32%"=="1" if "%HAS_64%"=="0" (
    set "TARGETS=srcds.exe"
    goto CHOOSE_ACTION
)

if "%HAS_32%"=="0" if "%HAS_64%"=="1" (
    set "TARGETS=srcds_win64.exe"
    goto CHOOSE_ACTION
)

echo %MSG_SEL_1%
echo %MSG_SEL_2%
echo %MSG_SEL_3%
echo %MSG_SEL_Q%
echo.
<nul set /p="%MSG_PROMPT%"
choice /c 123Q /n /m ""

if errorlevel 4 exit /b
if errorlevel 3 (
    set "TARGETS=srcds.exe srcds_win64.exe"
    echo.
    goto CHOOSE_ACTION
)
if errorlevel 2 (
    set "TARGETS=srcds_win64.exe"
    echo.
    goto CHOOSE_ACTION
)
if errorlevel 1 (
    set "TARGETS=srcds.exe"
    echo.
    goto CHOOSE_ACTION
)

:CHOOSE_ACTION
for %%F in (%TARGETS%) do (
    set "EXE_PATH=%~dp0%%F"
    set "REG_SUBKEY=!EXE_PATH:\=_!"
    echo  %C_YELLOW%*%C_RESET% %MSG_TARGET% %C_YELLOW%!EXE_PATH!%C_RESET%
    echo %MSG_REG% %C_DARKGRAY%HKCU\Console\!REG_SUBKEY!%C_RESET%
    echo.
)

echo %MSG_OPT1%
echo %MSG_OPT2%
if "%HAS_32%"=="1" if "%HAS_64%"=="1" (
    echo %MSG_OPTQ%
) else (
    echo %MSG_SEL_Q%
)
echo.

<nul set /p="%MSG_PROMPT%"
choice /c 12Q /n /m ""

if errorlevel 3 (
    if "%HAS_32%"=="1" if "%HAS_64%"=="1" goto DETECT_FILES
    exit /b
)
if errorlevel 2 goto DISABLE
if errorlevel 1 goto ENABLE

:ENABLE
echo.
for %%F in (%TARGETS%) do (
    set "EXE_PATH=%~dp0%%F"
    set "REG_SUBKEY=!EXE_PATH:\=_!"
    set "REG_PATH=HKCU\Console\!REG_SUBKEY!"
    reg add "!REG_PATH!" /v CodePage /t REG_DWORD /d 65001 /f >nul
    reg add "!REG_PATH!" /v FaceName /t REG_SZ /d "Consolas" /f >nul
)
echo %MSG_OK_ON%
goto DETECT_FILES

:DISABLE
echo.
for %%F in (%TARGETS%) do (
    set "EXE_PATH=%~dp0%%F"
    set "REG_SUBKEY=!EXE_PATH:\=_!"
    set "REG_PATH=HKCU\Console\!REG_SUBKEY!"
    reg delete "!REG_PATH!" /f >nul 2>&1
)
echo %MSG_OK_OFF%
goto DETECT_FILES
