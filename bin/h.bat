rmdir /q /s build
mkdir build
cd build
cmake -DHDF5_ENABLE_ZLIB_SUPPORT:BOOL=OFF  -DCMAKE_C_COMPILER="C:\Program Files (x86)\Intel\oneAPI\compiler\latest\windows\bin\icx.exe" -DCMAKE_CXX_COMPILER="C:\Program Files (x86)\Intel\oneAPI\compiler\latest\windows\bin\icx.exe" -DHDF5_ENABLE_PARALLEL:BOOL=ON -DHDF5_ENABLE_SUBFILING_VFD:BOOL=OFF -DMPIEXEC_EXECUTABLE:FILEPATH="C:\Program Files (x86)\Intel\oneAPI\mpi\latest\bin\mpiexec.exe" ..
cmake --build . --config Release
ctest -C Release -VV

