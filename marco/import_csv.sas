filename in "/home/slcdata/casir_dev/test1/ZIPCODE.csv" encoding="wlatin2";
proc import datafile=in out=test1.zipcode01 dbms=csv replace;
	getnames=no;
run;
