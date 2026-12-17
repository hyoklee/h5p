REM m.r.bat - HDF5 parallel Release build + MPI tests with MS-MPI v10.1.3 on D:.
REM Mirrors the msmpi job (Build_parallel_windows, matrix.mpi=msmpi) in
REM d:\hdf5\.github\workflows\par-script.yml: MSVC + Ninja, Release, the same
REM HDF5options.cmake -D options, MODEL/GROUP "MPI", tests INCLUDE MPI_TEST, timeout 300.
REM Usage: m.r.bat [source_dir]    default d:\hdf5; builds in <source_dir>\msmpi
setlocal
set SRC=%~1
if "%SRC%"=="" set SRC=d:\hdf5
set BUILD_MODE=Release

REM MS-MPI v10.1.3 (runtime + SDK installed on D:). Set explicitly so a shell opened
REM before the install still finds it; FindMPI reads MSMPI_INC / MSMPI_LIB64.
set MSMPI_BIN=D:\Program Files\Microsoft MPI\Bin\
set MSMPI_INC=D:\Program Files\Microsoft SDKs\MPI\Include\
set MSMPI_LIB32=D:\Program Files\Microsoft SDKs\MPI\Lib\x86\
set MSMPI_LIB64=D:\Program Files\Microsoft SDKs\MPI\Lib\x64\

REM MSVC 14.44 + Windows SDK 10.0.26100 environment, set by hand (the workflow uses
REM ilammy/msvc-dev-cmd, but vcvars64.bat on this machine fails: vswhere.exe is missing
REM from the VS Installer folder, so like f.r.bat / i.r.bat we set the paths directly).
set VS2022INSTALLDIR=D:\VS\
set MSVC=D:\VS\VC\Tools\MSVC\14.44.35207
set WSDK=C:\Program Files (x86)\Windows Kits\10
set WSDKVER=10.0.26100.0
set INCLUDE=%MSVC%\include;%WSDK%\Include\%WSDKVER%\ucrt;%WSDK%\Include\%WSDKVER%\um;%WSDK%\Include\%WSDKVER%\shared
set LIB=%MSVC%\lib\x64;%WSDK%\Lib\%WSDKVER%\ucrt\x64;%WSDK%\Lib\%WSDKVER%\um\x64
set LIBPATH=%LIB%
set PATH=%MSMPI_BIN%;%MSVC%\bin\Hostx64\x64;%WSDK%\bin\%WSDKVER%\x64;D:\VS\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\;D:\VS\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;%PATH%
set CMAKE_EXE=D:\VS\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe
set CTEST_EXE=D:\VS\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\ctest.exe
if not exist "%MSVC%\bin\Hostx64\x64\cl.exe" (
  echo cl.exe not found under %MSVC%
  exit /b 1
)

REM Code coverage for CDash. With a portable OpenCppCoverage at %OCC% and COVERAGE not
REM set to 0, the Release build also gets PDBs (/Zi, /DEBUG) and, after the dashboard
REM test step, the MPI tests run a second time under OpenCppCoverage (plain ctest, not a
REM dashboard step, so CDash keeps the real test timings). Library sources only, like the
REM fork's coverage workflow. The Cobertura report goes to <build>\cov\coverage.xml, which
REM m.cov.cmake (ctest -S, ctest_start APPEND so the tag survives the UTC day rollover)
REM reads through COBERTURADIR and submits as the Coverage part of the same build. It must
REM not sit in the build root: ctest resolves the relative name Coverage.xml there first on
REM a case-insensitive filesystem and uploads the wrong file. The instrumented pass is about
REM ten times slower, so it uses COV_TIMEOUT instead of 300 s and skips t_2Gio, which
REM still timed out at 3600 s under the debugger (its >2 GiB split path stays uncovered).
set BUILDNAME=hk/x86_64/win-10/msvc-14.44/msmpi-10.1/p
set OCC=D:\tools\OpenCppCoverage\OpenCppCoverage.exe
if "%COVERAGE%"=="" set COVERAGE=1
if not exist "%OCC%" set COVERAGE=0
if "%COV_TIMEOUT%"=="" set COV_TIMEOUT=3600
set COBERTURADIR=%SRC%\msmpi\cov
set COV_CFLAGS=
set COV_LFLAGS=
if "%COVERAGE%"=="1" (
  set COV_CFLAGS="-DCMAKE_C_FLAGS_RELEASE=/O2 /Ob2 /DNDEBUG /Zi"
  set COV_LFLAGS=-DCMAKE_EXE_LINKER_FLAGS=/DEBUG -DCMAKE_SHARED_LINKER_FLAGS=/DEBUG
)

cd /d %SRC%
if exist msmpi rmdir /q /s msmpi
mkdir msmpi
cd msmpi
%CMAKE_EXE% -G Ninja --log-level=VERBOSE ^
  -DCMAKE_BUILD_TYPE=%BUILD_MODE% ^
  -DCMAKE_C_COMPILER="%MSVC:\=/%/bin/Hostx64/x64/cl.exe" ^
  -DCMAKE_CXX_COMPILER="%MSVC:\=/%/bin/Hostx64/x64/cl.exe" ^
  -DMPIEXEC_EXECUTABLE:FILEPATH="D:/Program Files/Microsoft MPI/Bin/mpiexec.exe" ^
  -DMPIEXEC_NUMPROC_FLAG:STRING=-n ^
  -DMPIEXEC_MAX_NUMPROCS:STRING=2 ^
  -DHDF5_ENABLE_PARALLEL:BOOL=ON ^
  -DHDF5_ENABLE_SUBFILING_VFD:BOOL=OFF ^
  -DHDF5_BUILD_JAVA:BOOL=OFF ^
  -DHDF5_BUILD_CPP_LIB:BOOL=OFF ^
  -DHDF5_BUILD_FORTRAN:BOOL=OFF ^
  -DHDF5_ENABLE_ZLIB_SUPPORT:BOOL=OFF ^
  -DHDF5_ENABLE_SZIP_SUPPORT:BOOL=OFF ^
  -DHDF5_ENABLE_SZIP_ENCODING:BOOL=OFF ^
  -DHDF5_ENABLE_PLUGIN_SUPPORT:BOOL=OFF ^
  -DLIBAEC_USE_LOCALCONTENT:BOOL=OFF ^
  -DZLIB_USE_LOCALCONTENT:BOOL=OFF ^
  -DPLUGIN_USE_LOCALCONTENT:BOOL=OFF ^
  -DCTEST_TEST_TIMEOUT=300 ^
  -DDART_TESTING_TIMEOUT=300 ^
  -DCTEST_DROP_SITE_INIT:STRING="my.cdash.org" ^
  -DSITE="raven" ^
  -DBUILDNAME="%BUILDNAME%" ^
  %COV_CFLAGS% %COV_LFLAGS% ^
  ..
if errorlevel 1 (
  echo CMake configure failed, skipping ctest.
  cd ..
  exit /b 1
)
REM Same dashboard shape as the workflow's HDF5options.cmake: MODEL "MPI" / GROUP "MPI",
REM ctest_test_args INCLUDE MPI_TEST, CTEST_TEST_TIMEOUT 300, output to hdf5.log.
set CTEST_ARGS=-M Experimental --group MPI -C %BUILD_MODE%
%CTEST_EXE% %CTEST_ARGS% -T Start -T Configure -T Build -T Test -T Submit -R MPI_TEST --timeout 300 -O hdf5.log
if "%COVERAGE%"=="1" (
  mkdir cov
  "%OCC%" --quiet --cover_children --sources %SRC%\src --modules %SRC%\msmpi\bin --export_type cobertura:%COBERTURADIR%\coverage.xml -- %CTEST_EXE% -C %BUILD_MODE% -R MPI_TEST -E t_2Gio --timeout %COV_TIMEOUT% -O hdf5.cov.log
  %CTEST_EXE% -S D:\h5p\bin\m.cov.cmake -DSRC=%SRC:\=/% -DBUILDNAME=%BUILDNAME% -V
)
cd ..
endlocal
