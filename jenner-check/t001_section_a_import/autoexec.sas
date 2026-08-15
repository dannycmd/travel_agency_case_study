/* cap input rows for the captured run */
options obs=100;

/* Upstream autoexec.sas assigns libnames under &root\SAS\Data\...; this bundle
   uses WORK-based librefs instead of a filesystem tree, since only raw.* and
   shared.* are exercised by Section A. fmtsearch mirrors upstream's autoexec.sas
   so the $dest_code. format (stored in shared) resolves during PROC PRINT. */
libname raw (work);
libname shared (work);
options fmtsearch=(shared);
