git -C C:\src\hdf5\cyg\src checkout -q .; git -C C:\src\hdf5\cyg\src pull -q; git -C C:\src\hdf5\cyg\src log --oneline -1; C:\cygwin64\bin\bash.exe -l /cygdrive/c/src/hdf5/cyg/buildp.sh
REM git -c core.autocrlf=input -c core.eol=lf checkout <branch-name>
REM git clone -c core.eol=lf -c core.autocrlf=input https://github.com/hyoklee/hdf5
