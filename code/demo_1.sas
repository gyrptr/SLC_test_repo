%macro linux_scl_teszt;

	/*Bemeneti táblák*/
	%let inset_jan		 = workflow.JAN;
	%let inset_feb 		 = workflow.FEB;
	%let inset_mar		 = workflow.MAR;
	%let inset_demogr 	 = workflow.DEMOGRAPHICS;
	
	%let categ_forg		 = map.CATEG_FORG;
	
	/*keeplist-ek*/
	%let keeplist_demogr 	 = ID Marital_status Sex age Occupation;
	
	%let keeplist_demogr_comma = %sysfunc(tranwrd(%sysfunc(compbl(&keeplist_demogr.)),%str(),%str(,)));
	
	
	/*temp táblák workbe*/


	data tmp_months;
		set &inset_jan. &inset_feb. &inset_mar.;
	run;
	
	proc sort data = tmp_months
			  out  = tmp_months_sorted;
		by ID;
	run;
	
	data tmp_demogr;
		set &inset_demogr.(keep = &keeplist_demogr.);
	run;
	
	
	proc sql;
		create table tmp_num_purch as
		select ID, count(*) as NUM_PURCH
		from tmp_months
		group by ID;
	quit;


	proc sql;
		create table test1.tmp_joined as
		select m.*,
		       d.Marital_status, d.Sex, d.age, d.Occupation,
		       c.NUM_PURCH
		from tmp_months_sorted as m
			inner join tmp_demogr as d
			on m.ID = d.ID
			inner join tmp_num_purch as c
			on m.ID = c.ID;
	quit;
	
	
	data test1.categ_forg(index=(PURCH_CATEG));
        set &categ_forg.;
    run;
    

%mend;

%linux_scl_teszt;
