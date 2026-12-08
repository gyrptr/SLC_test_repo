/* HUB_CONFIG_START
configVersion: 1.3.0
endpoint: autoexec_analysis
type: standard
useDefaultForm: true
HUB_CONFIG_END */

/* Check AUTOEXEC configuration */
proc options option=autoexec;
run;

/* Check whether the library is assigned */
%put NOTE: test1 LIBREF STATUS = %sysfunc(libref(test1));

/* List currently assigned libraries */
libname _all_ list;
