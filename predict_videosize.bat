@echo off
setlocal enabledelayedexpansion

REM === Custom parameters ===
set "INPUT=%~1"
set "SAMPLE_DURATION=120"
set "REF_CRF=23"
set "MODE=medium"

if "%INPUT%"=="" (
    echo Usage: %~nx0 "video.mp4"
    exit /b
)

REM === CRF mapping ===
set /a H264_CRF=%REF_CRF%
set /a H265_CRF=%REF_CRF%+5
set /a AV1_CRF=%REF_CRF%+8

REM === Preset and cpu-used mapping ===
if /i "%MODE%"=="fast" (
    set "PRESET=fast"
    set "AV1_CPU=8"
)
if /i "%MODE%"=="medium" (
    set "PRESET=medium"
    set "AV1_CPU=6"
)
if /i "%MODE%"=="slow" (
    set "PRESET=slow"
    set "AV1_CPU=4"
)
if /i "%MODE%"=="veryslow" (
    set "PRESET=slower"
    set "AV1_CPU=2"
)

REM === Get full video duration ===
for /f "usebackq tokens=*" %%A in (`ffprobe -v error -show_entries format^=duration -of default^=noprint_wrappers^=1:nokey^=1 "%INPUT%"`) do set "DURATION=%%A"
for /f "tokens=1 delims=." %%D in ("%DURATION%") do set "FULLDUR=%%D"
set /a START=%FULLDUR%/2
set /a FACTOR=%FULLDUR%/%SAMPLE_DURATION%

echo --- Extracting a %SAMPLE_DURATION%s sample at %START%s ---
ffmpeg -y -ss %START% -i "%INPUT%" -t %SAMPLE_DURATION% -c copy "sample.mp4"

REM === Comparison header ===
echo.
echo ====================================
echo ======= Encoding comparison ========
echo ------------------------------------
echo ==== Mode=%MODE% CRF="%H264_CRF%|%H265_CRF%|%AV1_CRF%" ====
echo ====================================
echo.

call :encode "H264" "h264_test.mp4" %H264_CRF% "-c:v libx264 -preset %PRESET%"
call :encode "H265" "h265_test.mp4" %H265_CRF% "-c:v libx265 -preset %PRESET% -x265-params log-level=quiet"
call :encode "AV1"  "av1_test.mkv" %AV1_CRF% "-c:v libaom-av1 -cpu-used %AV1_CPU%"

echo =====================================
exit /b

:encode
set "ENCODER=%~1"
set "OUTFILE=%~2"
set "CRF=%~3"
set "EXTRA=%~4"

echo =====================================
echo ----------- Encoding %ENCODER% -----------
echo =====================================
echo.

set STARTTIME=%time%
ffmpeg -y -i "sample.mp4" %EXTRA% -crf %CRF% -c:a copy "%OUTFILE%" -hide_banner -loglevel error
set ENDTIME=%time%

REM === Calculate encoding time ===
for /f "tokens=1-4 delims=:.," %%a in ("%STARTTIME%") do (
    set /a "startcs=(((%%a*60)+%%b)*60+%%c)*100+%%d"
)
for /f "tokens=1-4 delims=:.," %%a in ("%ENDTIME%") do (
    set /a "endcs=(((%%a*60)+%%b)*60+%%c)*100+%%d"
)
set /a elapsed=endcs-startcs
if !elapsed! lss 0 set /a elapsed+=24*60*60*100
set /a elapsed_s=elapsed/100
set /a eh=elapsed_s/3600
set /a em=(elapsed_s%%3600)/60
set /a es=elapsed_s%%60

REM === Get total encoded frames ===
for /f %%F in ('ffprobe -v error -select_streams v:0 -count_frames -show_entries stream^=nb_read_frames -of default^=noprint_wrappers^=1:nokey^=1 "%OUTFILE%"') do set "FRAMECOUNT=%%F"
if "!FRAMECOUNT!"=="" set "FRAMECOUNT=0"
if !elapsed_s! gtr 0 (
    if "!FRAMECOUNT!" NEQ "0" (
        set /a fps=!FRAMECOUNT!/elapsed_s
    ) else (
        set "fps=0"
    )
) else (
    set "fps=0"
)

REM === File size in MB and full estimation ===
for %%F in ("%OUTFILE%") do set SIZE=%%~zF
set /a SIZE_MB=!SIZE!/1024/1024
set /a final_size=!SIZE_MB!*FACTOR

REM === Full encode time estimation ===
set /a estimated_time=elapsed_s*FACTOR
set /a hh=estimated_time/3600
set /a mm=(estimated_time%%3600)/60
set /a ss=estimated_time%%60

REM === Get src size in bytes ===
for %%F in ("sample.mp4") do set "SRC_SIZE=%%~zF"
REM === Convert to MB (integer division) ===
set /a SRC_SIZE_MB=SRC_SIZE/1024/1024
REM === Convert % of original size ===
set /a percent=(SIZE_MB*100)/SRC_SIZE_MB

echo   Sample size      : !SIZE_MB! MB
echo   Estimated size   : !final_size! MB
echo   Average FPS      : !fps!
echo   Encode time      : !eh!h !em!m !es!s
echo   Estimated time   : !hh!h !mm!m !ss!s
echo   %% Source file   : !percent!%%
echo.
goto :eof
