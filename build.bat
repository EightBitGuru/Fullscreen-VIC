@echo off
rem Build Full Screen Text, Full Screen Bitmap and the disk image that holds them both.
rem Makes fst.prg and fsb.prg (with their .vs symbol files) and FULLSCRN.d64 in this folder.
rem Set the KICKASS environment variable if KickAss.jar is somewhere else.

setlocal
if not defined KICKASS set "KICKASS=C:\6502\Tools\KickAssembler-5.25\KickAss.jar"

pushd "%~dp0"
java -jar "%KICKASS%" fst.asm -vicesymbols && java -jar "%KICKASS%" fsb.asm -vicesymbols && java -jar "%KICKASS%" fullscrn.asm
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%
