REM m.r.bat - HDF5 parallel Release build + MPI tests with MS-MPI v10.1.3 on D:.
REM Mirrors the msmpi job (Build_parallel_windows, matrix.mpi=msmpi) in
REM d:\hdf5\.github\workflows\par-script.yml: MSVC + Ninja, Release, the same
REM HDF5options.cmake -D options, MODEL/GROUP "MPI", tests INCLUDE MPI_TEST, timeout 300.
REM Usage: m.r.bat [source_dir]    default d:\hdf5.HDFGroup; builds in <source_dir>\msmpi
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

cd /d %SRC%
if exist msmpi rmdir /q /s msmpi
mkdir msmpi
cd msmpi
%CMAKE_EXE% -G Ninja --log-level=VERBOSE ^
  -DCMAKE_BUILD_TYPE=%BUILD_MODE% ^
  -DCMAKE_C_COMPILER="%MSVC:\=/%/bin/Hostx64/x64/cl.exe" ^
  -DCMAKE_CXX_COMPILER="%MSVC:\=/%/bin/Hostx64/x64/cl.exe" ^
  -DCMAKE_TOOLCHAIN_FILE="D:/vcpkg/scripts/buildsystems/vcpkg.cmake" ^
  -DMPIEXEC_EXECUTABLE:FILEPATH="D:/Program Files/Microsoft MPI/Bin/mpiexec.exe" ^
  -DMPIEXEC_NUMPROC_FLAG:STRING=-n ^
  -DMPIEXEC_MAX_NUMPROCS:STRING=2 ^
  -DHDF5_ENABLE_PARALLEL:BOOL=ON ^
  -DHDF5_ENABLE_SUBFILING_VFD:BOOL=OFF ^
  -DHDF5_BUILD_JAVA:BOOL=OFF ^
  -DHDF5_BUILD_CPP_LIB:BOOL=OFF ^
  -DHDF5_BUILD_FORTRAN:BOOL=OFF ^
  -DHDF5_ENABLE_ZLIB_SUPPORT:BOOL=ON ^
  -DHDF5_ENABLE_SZIP_SUPPORT:BOOL=ON ^
  -DHDF5_ENABLE_SZIP_ENCODING:BOOL=OFF ^
  -DHDF5_ENABLE_PLUGIN_SUPPORT:BOOL=OFF ^
  -DLIBAEC_USE_LOCALCONTENT:BOOL=OFF ^
  -DZLIB_USE_LOCALCONTENT:BOOL=OFF ^
  -DPLUGIN_USE_LOCALCONTENT:BOOL=OFF ^
  -DCTEST_TEST_TIMEOUT=300 ^
  -DDART_TESTING_TIMEOUT=300 ^
  -DCTEST_DROP_SITE_INIT:STRING="my.cdash.org" ^
  -DSITE="raven" ^
  -DBUILDNAME="msvc-14.44/msmpi-10.1/sz/zl/p" ^
  ..
if errorlevel 1 (
  echo CMake configure failed, skipping ctest.
  cd ..
  exit /b 1
)
REM Same dashboard shape as the workflow's HDF5options.cmake: MODEL "MPI" / GROUP "MPI",
REM ctest_test_args INCLUDE MPI_TEST, CTEST_TEST_TIMEOUT 300, output to hdf5.log.
%CTEST_EXE% -M Experimental --group MPI -T Start -T Configure -T Build -T Test -T Submit -C %BUILD_MODE% -R MPI_TEST --timeout 300 -O hdf5.log
cd ..
endlocal
