%macro autoexec_analysis;
	/* Check AUTOEXEC configuration */
	proc options option=autoexec;
	run;
	
	/* Check whether the library is assigned */
	%put NOTE: test1 LIBREF STATUS = %sysfunc(libref(test1));
	
	/* List currently assigned libraries */
	libname _all_ list;
%mend;
