# m.cov.cmake - submit the OpenCppCoverage results of m.r.bat to CDash, attached to
# the dashboard build m.r.bat submitted before the instrumented pass. Script mode with
# ctest_start(APPEND) reuses the existing Testing/TAG even after the UTC day rolled
# over; the command-line "ctest -T Coverage -T Submit" compares the tag's date with
# today's, starts a new tag, and the coverage then lands on a build row of its own.
# Run from m.r.bat:
#   ctest -S m.cov.cmake -DSRC=d:/hdf5 -DBUILDNAME=<name> [-DPARTS=Configure;Build;Test]
# COBERTURADIR in the environment names the folder holding coverage.xml (Cobertura).
cmake_minimum_required(VERSION 3.18)
if(NOT SRC)
  message(FATAL_ERROR "pass -DSRC=<source dir with forward slashes>")
endif()
if(NOT BUILDNAME)
  message(FATAL_ERROR "pass -DBUILDNAME=<CDash build name>")
endif()
set(CTEST_SOURCE_DIRECTORY "${SRC}")
set(CTEST_BINARY_DIRECTORY "${SRC}/msmpi")
set(CTEST_SITE "raven")
set(CTEST_BUILD_NAME "${BUILDNAME}")
set(CTEST_CMAKE_GENERATOR "Ninja")
set(CTEST_DROP_SITE_INIT "my.cdash.org")
if(NOT PARTS)
  set(PARTS Coverage)
endif()
ctest_start(Experimental GROUP MPI APPEND)
if("Coverage" IN_LIST PARTS)
  ctest_coverage(BUILD "${CTEST_BINARY_DIRECTORY}")
endif()
ctest_submit(PARTS ${PARTS} RETURN_VALUE submit_rv)
if(NOT submit_rv EQUAL 0)
  message(FATAL_ERROR "ctest_submit(PARTS ${PARTS}) failed: ${submit_rv}")
endif()
