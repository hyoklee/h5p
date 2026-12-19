! Replacement "mpi" module for MS-MPI + Intel Fortran.
!
! The MS-MPI SDK mpi.f90 has no interfaces for MPI_FINALIZE or for the
! choice-buffer routines, so calls to them draw ifx warning #8889 under
! /warn:all.  Compile the SDK mpi.f90 first, then this file into the same
! module directory: it re-exports the SDK modules and adds the interfaces.
      MODULE MPI
      USE MPI_CONSTANTS
      USE MPI_SIZEOFS
      USE MPI_BASE
      INTERFACE
        SUBROUTINE MPI_FINALIZE(ierror)
        INTEGER ierror
        END SUBROUTINE MPI_FINALIZE

        SUBROUTINE MPI_REDUCE(sendbuf,recvbuf,count,datatype,op,root,   &
     &                        comm,ierror)
        !DIR$ ATTRIBUTES NO_ARG_CHECK :: sendbuf, recvbuf
        INTEGER sendbuf(*), recvbuf(*)
        INTEGER count, datatype, op, root, comm
        INTEGER ierror
        END SUBROUTINE MPI_REDUCE

        SUBROUTINE MPI_ALLREDUCE(sendbuf,recvbuf,count,datatype,op,     &
     &                           comm,ierror)
        !DIR$ ATTRIBUTES NO_ARG_CHECK :: sendbuf, recvbuf
        INTEGER sendbuf(*), recvbuf(*)
        INTEGER count, datatype, op, comm
        INTEGER ierror
        END SUBROUTINE MPI_ALLREDUCE
      END INTERFACE
      END MODULE MPI
