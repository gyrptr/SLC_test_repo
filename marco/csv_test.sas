%macro csv_read(tabla=, fajl=, lib=source,
                mappa=/home/slcdata/shared/casir_dev/workflow/Data Prep,
                delim=comma);

    %local dbms;
    %if %upcase(&delim.) = SEMI %then %let dbms = dlm;
    %else %let dbms = csv;

    %if %sysfunc(exist(&lib..&tabla.)) %then %do;
        %put NOTE: &lib..&tabla. mar letezik, import kihagyva.;
        %return;
    %end;

    proc import datafile = "&mappa./&fajl..csv"
                out      = &lib..&tabla.
                dbms     = &dbms.
                replace;
        %if &dbms. = dlm %then %do;
            delimiter = ';';
        %end;
        getnames     = yes;
        guessingrows = max;
    run;

%mend csv_read;
