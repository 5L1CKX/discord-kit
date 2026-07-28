@echo off
chcp 65001 > nul
title Discord Kit - Strategy Selector

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
set "BIN=%~dp0bin\"
set "LISTS=%~dp0lists\"
set "GF=1024-65535"

set "STATE=%~dp0system-state.json"

tasklist /FI "IMAGENAME eq winws.exe" | find /I "winws.exe" >nul
if %errorlevel%==0 ( taskkill /IM winws.exe /F >nul 2>&1 & timeout /t 1 /nobreak >nul )

if not exist "%BIN%winws.exe" ( echo [ERROR] bin\winws.exe not found & pause & goto end )
if not exist "%BIN%WinDivert64.sys" ( echo [ERROR] bin\WinDivert64.sys not found & pause & goto end )
if not exist "%LISTS%ipset-all.txt" ( echo [ERROR] lists\ipset-all.txt not found & pause & goto end )
if not exist "%LISTS%ipset-games-exclude.txt" echo 240.0.0.0/4>"%LISTS%ipset-games-exclude.txt"

set "SAVED="
if exist "%~dp0strategy.txt" for /f "delims=" %%i in (%~dp0strategy.txt) do set "SAVED=%%i"

set "GAMEFILTER=off"
if exist "%~dp0gamefilter.txt" for /f "delims=" %%i in (%~dp0gamefilter.txt) do set "GAMEFILTER=%%i"

set EXC=--ipset-exclude="%LISTS%ipset-exclude.txt" --ipset-exclude="%LISTS%ipset-games-exclude.txt"
set HEXC=--hostlist-exclude="%LISTS%list-exclude.txt"
set FTLS_G=--dpi-desync-fake-tls="%BIN%tls_clienthello_www_google_com.bin"
set FTLS_MIX=--dpi-desync-fake-tls="%BIN%stun.bin" --dpi-desync-fake-tls="%BIN%tls_clienthello_www_google_com.bin" --dpi-desync-fake-http="%BIN%tls_clienthello_max_ru.bin"
set FTLS_4PDA=--dpi-desync-fake-tls="%BIN%stun.bin" --dpi-desync-fake-tls="%BIN%tls_clienthello_4pda_to.bin" --dpi-desync-fake-http="%BIN%tls_clienthello_max_ru.bin"
set FTLS_MAX=--dpi-desync-fake-tls="%BIN%stun.bin" --dpi-desync-fake-tls="%BIN%tls_clienthello_max_ru.bin"
set FHTTP_MAX=--dpi-desync-fake-http="%BIN%tls_clienthello_max_ru.bin"
set VOICE_STD=--dpi-desync=fake --dpi-desync-fake-discord="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-fake-stun="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-repeats=6
set VOICE_SOFT=--dpi-desync=fake --dpi-desync-fake-discord="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-fake-stun="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-repeats=2 --dpi-desync-autottl=2
set VOICE_MIX=--dpi-desync=fake --dpi-desync-fake-discord="%BIN%stun.bin" --dpi-desync-fake-discord="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-fake-stun="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-repeats=3

:menu
cls
echo ============================================
echo   Discord Kit  ^|  zapret strategy selector
echo ============================================
echo.
if not "%SAVED%"=="" echo   [Last: %SAVED%]  ^<-- press ENTER to reuse
echo.
echo   [1]  ALT1   fake,fakedsplit + ts
echo   [2]  ALT2   multisplit seqovl=652
echo   [3]  ALT3   hostfakesplit + rnd/dupsid   ^<-- try for DNR
echo   [4]  ALT4   fake,multisplit + badseq      ^<-- try for DNR
echo   [5]  ALT5   syndata,multidisoreder
echo   [6]  ALT6   multisplit seqovl=681         ^<-- try for DNR
echo   [7]  ALT7   multisplit sniext + syndata
echo   [8]  ALT8   fake + badseq increment=2     ^<-- try for DNR
echo   [9]  ALT9   hostfakesplit + ts            ^<-- RU working
echo   [10] ALT10  fake + ts + 4pda payload
echo   [11] ALT11  fake,multisplit seqovl=681/664
echo   [12] ALT12  mixed hostfakesplit+multisplit
echo   [13] ALT13  seqovl=675 + soft voice autottl  ^<-- DNR 2025
echo   [14] ALT14  fakedsplit rnd/dupsid sni=vk.me   ^<-- newest fix
echo   [S]  SIMPLE FAKE  basic fake only
echo.
echo   [G]  STOP winws  kill the bypass entirely
echo.
echo   --- advanced, you normally don't need this ---
echo   [F]  Extra ports %GF%: %GAMEFILTER%  (ON breaks online games)
echo   [N]  Pin a game's servers to the exclude list
echo.
set /p CHOICE=Choose [1-14, S, G, or ENTER for last]:

if "%CHOICE%"=="" (
    if not "%SAVED%"=="" ( set CHOICE=%SAVED% ) else ( goto menu )
)

if /i "%CHOICE%"=="f" goto toggle
if /i "%CHOICE%"=="n" goto excluder
if /i "%CHOICE%"=="g" goto stop

echo.%CHOICE%>"%~dp0strategy.txt"

set WFGF_T=,%GF%
set WFGF_U=,%GF%
if /i "%GAMEFILTER%"=="off" ( set "WFGF_T=" & set "WFGF_U=" )

cd /d "%BIN%"

if /i "%CHOICE%"=="1"  goto s1
if /i "%CHOICE%"=="2"  goto s2
if /i "%CHOICE%"=="3"  goto s3
if /i "%CHOICE%"=="4"  goto s4
if /i "%CHOICE%"=="5"  goto s5
if /i "%CHOICE%"=="6"  goto s6
if /i "%CHOICE%"=="7"  goto s7
if /i "%CHOICE%"=="8"  goto s8
if /i "%CHOICE%"=="9"  goto s9
if /i "%CHOICE%"=="10" goto s10
if /i "%CHOICE%"=="11" goto s11
if /i "%CHOICE%"=="12" goto s12
if /i "%CHOICE%"=="13" goto s13
if /i "%CHOICE%"=="14" goto s14
if /i "%CHOICE%"=="s"  goto sS
echo Unknown choice.
timeout /t 1 /nobreak >nul
goto menu

:toggle
if /i "%GAMEFILTER%"=="on" ( set "GAMEFILTER=off" ) else ( set "GAMEFILTER=on" )
echo.%GAMEFILTER%>"%~dp0gamefilter.txt"
goto menu

:excluder
powershell -ExecutionPolicy Bypass -File "%~dp0game_excluder.ps1" -ListPath "%LISTS%ipset-games-exclude.txt"
goto menu

:s1
set NAME=ALT1 (fake,fakedsplit + ts)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake,fakedsplit --dpi-desync-repeats=6 --dpi-desync-fooling=ts --dpi-desync-fakedsplit-pattern=0x00 %FTLS_G%
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake,fakedsplit --dpi-desync-repeats=6 --dpi-desync-fooling=ts --dpi-desync-fakedsplit-pattern=0x00 %FTLS_MIX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,fakedsplit --dpi-desync-repeats=6 --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4 --dpi-desync-fooling=ts --dpi-desync-fakedsplit-pattern=0x00 %FTLS_MIX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n3
goto run

:s2
set NAME=ALT2 (multisplit seqovl=652)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=multisplit --dpi-desync-split-seqovl=652 --dpi-desync-split-pos=2 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set DGOOG=%DMEDIA%
set DGEN=%DMEDIA%
set DIPSET=%DMEDIA%
set GFTCP=--dpi-desync=multisplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-split-seqovl=652 --dpi-desync-split-pos=2 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s3
set NAME=ALT3 (hostfakesplit rnd/dupsid - DNR/UA)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake,hostfakesplit --dpi-desync-fake-tls-mod=rnd,dupsid,sni=www.google.com --dpi-desync-hostfakesplit-mod=host=www.google.com,altorder=1 --dpi-desync-fooling=ts
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake,hostfakesplit --dpi-desync-fake-tls-mod=rnd,dupsid,sni=ya.ru --dpi-desync-hostfakesplit-mod=host=ya.ru,altorder=1 --dpi-desync-fooling=ts %FHTTP_MAX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,hostfakesplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4 --dpi-desync-fake-tls-mod=rnd,dupsid,sni=ya.ru --dpi-desync-hostfakesplit-mod=host=ya.ru,altorder=1 --dpi-desync-fooling=ts %FHTTP_MAX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n4
goto run

:s4
set NAME=ALT4 (fake,multisplit + badseq - DNR/UA)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake,multisplit --dpi-desync-repeats=6 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=1000 %FTLS_G%
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake,multisplit --dpi-desync-repeats=6 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=1000 %FTLS_MIX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,multisplit --dpi-desync-repeats=6 --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=1000 %FTLS_MIX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s5
call :prep
set NAME=ALT5 (syndata,multidisoreder)
set GFPART=
if /i not "%GAMEFILTER%"=="off" set GFPART=--new --filter-tcp=%GF% --ipset="%LISTS%ipset-all.txt" %EXC% --dpi-desync=syndata,multidisoreder --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4
set GFPART2=
if /i not "%GAMEFILTER%"=="off" set GFPART2=--new --filter-udp=%GF% --ipset="%LISTS%ipset-all.txt" %EXC% --dpi-desync=fake --dpi-desync-repeats=14 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n3
echo Starting %NAME%...
start "zapret: s5" /min "winws.exe" --wf-tcp=80,443,2053,2083,2087,2096,8443%WFGF_T% --wf-udp=443,19294-19344,50000-50100%WFGF_U% --filter-udp=443 --hostlist="%LISTS%list-general.txt" %HEXC% %EXC% --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%BIN%quic_initial_www_google_com.bin" --new --filter-udp=19294-19344,50000-50100 --filter-l7=discord,stun %VOICE_STD% --new --filter-l3=ipv4 --filter-tcp=80,443,2053,2083,2087,2096,8443 %EXC% --dpi-desync=syndata,multidisoreder %GFPART% --new --filter-udp=443 --ipset="%LISTS%ipset-all.txt" %EXC% --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%BIN%quic_initial_www_google_com.bin" %GFPART2%
goto done

:s6
set NAME=ALT6 (multisplit seqovl=681 - DNR/UA)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=multisplit --dpi-desync-split-seqovl=681 --dpi-desync-split-pos=1 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set DGOOG=%DMEDIA%
set DGEN=%DMEDIA%
set DIPSET=%DMEDIA%
set GFTCP=--dpi-desync=multisplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-split-seqovl=681 --dpi-desync-split-pos=1 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s7
set NAME=ALT7 (multisplit sniext + syndata)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=multisplit --dpi-desync-split-pos=2,sniext+1 --dpi-desync-split-seqovl=679 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set DGOOG=%DMEDIA%
set DGEN=%DMEDIA%
set DIPSET=--dpi-desync=syndata
set GFTCP=--dpi-desync=syndata --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s8
set NAME=ALT8 (fake + badseq increment=2 - DNR/UA)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake --dpi-desync-fake-tls-mod=none --dpi-desync-repeats=6 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=2
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake --dpi-desync-fake-tls-mod=none --dpi-desync-repeats=6 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=2 %FHTTP_MAX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-fake-tls-mod=none --dpi-desync-repeats=6 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=2 %FHTTP_MAX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s9
set NAME=ALT9 (hostfakesplit - RU working)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=hostfakesplit --dpi-desync-repeats=4 --dpi-desync-fooling=ts --dpi-desync-hostfakesplit-mod=host=www.google.com
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=hostfakesplit --dpi-desync-repeats=4 --dpi-desync-fooling=ts,md5sig --dpi-desync-hostfakesplit-mod=host=ozon.ru
set DIPSET=--dpi-desync=hostfakesplit --dpi-desync-repeats=4 --dpi-desync-fooling=ts --dpi-desync-hostfakesplit-mod=host=ozon.ru
set GFTCP=--dpi-desync=hostfakesplit --dpi-desync-repeats=4 --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-fooling=ts --dpi-desync-hostfakesplit-mod=host=ozon.ru
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s10
set NAME=ALT10 (fake + ts + 4pda payload)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fooling=ts %FTLS_G% --dpi-desync-fake-tls-mod=none
set DGOOG=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fooling=ts %FTLS_G%
set DGEN=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fooling=ts %FTLS_4PDA%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-fooling=ts %FTLS_4PDA%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s11
set NAME=ALT11 (fake,multisplit seqovl=681/664)
set QR=11
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=681 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin" %FTLS_G%
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=664 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_max_ru.bin" %FTLS_MAX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,multisplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4 --dpi-desync-split-seqovl=664 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_max_ru.bin" %FTLS_MAX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n4
goto run

:s12
set NAME=ALT12 (mixed hostfakesplit+multisplit)
set QR=11
set VOICE=%VOICE_MIX%
set DMEDIA=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=681 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin" %FTLS_G%
set DGOOG=--dpi-desync=hostfakesplit --dpi-desync-fooling=ts --dpi-desync-hostfakesplit-mod=host=www.google.com
set DGEN=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=664 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_max_ru.bin" %FTLS_MAX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,multisplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4 --dpi-desync-split-seqovl=664 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_max_ru.bin" %FTLS_MAX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n4
goto run

:s13
set NAME=ALT13 (seqovl=675 + soft voice autottl - DNR 2025)
set QR=6
set VOICE=%VOICE_SOFT%
set DMEDIA=--dpi-desync=multisplit --dpi-desync-split-seqovl=675 --dpi-desync-split-pos=1 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set DGOOG=%DMEDIA%
set DGEN=%DMEDIA%
set DIPSET=%DMEDIA%
set GFTCP=--dpi-desync=multisplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-split-seqovl=675 --dpi-desync-split-pos=1 --dpi-desync-split-seqovl-pattern="%BIN%tls_clienthello_www_google_com.bin"
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-autottl=2 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:s14
set NAME=ALT14 (fakedsplit rnd/dupsid sni=vk.me - newest fix)
set QR=6
set VOICE=%VOICE_SOFT%
set DMEDIA=--dpi-desync=fake,fakedsplit --dpi-desync-split-pos=1 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=0 --dpi-desync-badack-increment=1 --dpi-desync-repeats=8 --dpi-desync-fakedsplit-pattern=0x00 --dpi-desync-fake-tls-mod=rnd,dupsid,sni=vk.me
set DGOOG=%DMEDIA%
set DGEN=%DMEDIA% %FHTTP_MAX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake,fakedsplit --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n3 --dpi-desync-split-pos=1 --dpi-desync-fooling=badseq --dpi-desync-badseq-increment=0 --dpi-desync-badack-increment=1 --dpi-desync-repeats=8 --dpi-desync-fakedsplit-pattern=0x00 --dpi-desync-fake-tls-mod=rnd,dupsid,sni=vk.me %FHTTP_MAX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=10 --dpi-desync-autottl=2 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n2
goto run

:sS
set NAME=SIMPLE FAKE (basic fake+ts)
set QR=6
set VOICE=%VOICE_STD%
set DMEDIA=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fooling=ts %FTLS_G%
set DGOOG=%DMEDIA%
set DGEN=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fooling=ts %FTLS_MIX%
set DIPSET=%DGEN%
set GFTCP=--dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n4 --dpi-desync-fooling=ts %FTLS_MIX%
set GFUDP=--dpi-desync=fake --dpi-desync-repeats=12 --dpi-desync-any-protocol=1 --dpi-desync-fake-unknown-udp="%BIN%quic_initial_dbankcloud_ru.bin" --dpi-desync-cutoff=n3
goto run

:prep
powershell -ExecutionPolicy Bypass -File "%~dp0system_state.ps1" -Action save -StatePath "%STATE%"
powershell -ExecutionPolicy Bypass -File "%~dp0dns_picker.ps1"
netsh interface tcp set global timestamps=enabled >nul 2>&1
goto :eof

:run
call :prep
set GFSECT=
if /i not "%GAMEFILTER%"=="off" set GFSECT=--new --filter-tcp=%GF% --ipset="%LISTS%ipset-all.txt" %EXC% %GFTCP% --new --filter-udp=%GF% --ipset="%LISTS%ipset-all.txt" %EXC% %GFUDP%
echo Starting %NAME%...
start "zapret: %CHOICE%" /min "winws.exe" --wf-tcp=80,443,2053,2083,2087,2096,8443%WFGF_T% --wf-udp=443,19294-19344,50000-50100%WFGF_U% --filter-udp=443 --hostlist="%LISTS%list-general.txt" %HEXC% %EXC% --dpi-desync=fake --dpi-desync-repeats=%QR% --dpi-desync-fake-quic="%BIN%quic_initial_www_google_com.bin" --new --filter-udp=19294-19344,50000-50100 --filter-l7=discord,stun %VOICE% --new --filter-tcp=2053,2083,2087,2096,8443 --hostlist-domains=discord.media %DMEDIA% --new --filter-tcp=443 --hostlist="%LISTS%list-google.txt" --ip-id=zero %DGOOG% --new --filter-tcp=80,443 --hostlist="%LISTS%list-general.txt" %HEXC% %EXC% %DGEN% --new --filter-udp=443 --ipset="%LISTS%ipset-all.txt" %EXC% --dpi-desync=fake --dpi-desync-repeats=%QR% --dpi-desync-fake-quic="%BIN%quic_initial_www_google_com.bin" --new --filter-tcp=80,443,8443 --ipset="%LISTS%ipset-all.txt" %EXC% %DIPSET% %GFSECT%
goto done

:stop
echo.
echo Stopping winws / WinDivert...
taskkill /IM winws.exe /F >nul 2>&1
sc stop WinDivert >nul 2>&1
sc stop WinDivert64 >nul 2>&1
sc delete WinDivert >nul 2>&1
sc delete WinDivert64 >nul 2>&1
timeout /t 1 /nobreak >nul
powershell -ExecutionPolicy Bypass -File "%~dp0system_state.ps1" -Action restore -StatePath "%STATE%"
tasklist /FI "IMAGENAME eq winws.exe" | find /I "winws.exe" >nul
if %errorlevel%==0 (
    echo [ERROR] winws.exe still running.
) else (
    echo [OK] bypass stopped, DNS and TCP settings rolled back.
)
echo.
echo If the game launches now but not with the bypass on, check [F]: extra
echo ports %GF% must be off. It is off by default - if you turned it
echo on, that is what mangles the game traffic.
echo.
pause
goto end

:done
timeout /t 2 /nobreak >nul
tasklist /FI "IMAGENAME eq winws.exe" | find /I "winws.exe" >nul
if %errorlevel%==0 (
    echo.
    echo [OK] zapret running: strategy %CHOICE%  ^(extra ports: %GAMEFILTER%^)
    echo Window closing in 4 seconds...
    timeout /t 4 /nobreak >nul
) else (
    echo [ERROR] winws.exe failed to start.
    pause
)
:end
