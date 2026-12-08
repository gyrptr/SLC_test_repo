/*
Megjegyzések:
%include "/home/slcdata/shared/casir_dev/code/csv_test.sas";

%csv_read(tabla=Jan);
%csv_read(tabla=Feb);
%csv_read(tabla=Mar, fajl=Marc);
%csv_read(tabla=Demographics_);

%if %sysfunc(exist(&outfile.)) %then %do;
	proc datasets lib = work nolist;
		delete &outfile.;
	quit;
%end;
*/

/*Teszt program SLC futtatásra*/

%let datum = %sysfunc(date(), yymmddn8.);

/*kimeneti keeplist*/
%let outset_keeplist = MONTH
					   NUM_PRODUCTS
					   TOTAL_PRICE
					   ID
					   MARITAL_STATUS
					   SEX
					   AGE
					   OCCUPATION
					   PURCH_CATEG
					   NUM_PURCH
					   PURCH_TYPE
					   CUST_TYPE		   
					   ;

/*kimeneti hossz beállítás*/
%let outset_length =   MONTH $3.
					   NUM_PRODUCTS 8.
					   TOTAL_PRICE 8.
					   ID $10.
					   MARITAL_STATUS $20.
					   SEX $10.
					   AGE 8.
					   OCCUPATION $20.
					   PURCH_CATEG $3.
					   NUM_PURCH 8.
					   PURCH_TYPE $30.
					   CUST_TYPE $20.
					   ;

/*kimeneti format beállítás*/
%let outset_format =   MONTH $3.
					   NUM_PRODUCS 8.
					   TOTAL_PRICE 8.
					   ID $10.
					   MARITAL_STATUS $20.
					   SEX $10.
					   AGE 8.
					   OCCUPATION $20.
					   PURCH_CATEG $3.
					   NUM_PURCH 8.
					   PURCH_TYPE $30.
					   CUST_TYPE $20.
					   ;

/*kimeneti label beállítás*/
%let outset_label =   MONTH = "Hónap"
					  NUM_PRODUCTS = "Termékek száma"
					  TOTAL_PRICE = "Vásárlás teljes összege"
					  ID = "Azonosító"
					  MARITAL_STATUS = "Családi állapot"
					  SEX = "Nem"
					  AGE = "Életkor"
					  OCCUPATION = "Foglalkozás"
					  PURCH_CATEG = "Vásárlás kategóriája"
					  NUM_PURCH = "Vásárlás száma"
					  PURCH_TYPE = "Vásárlás típusa"
					  CUST_TYPE = "Vásárló típusa"
					  ;
					  
/*Feltételek*/
%let worker = (Occupation not in ('Unemployed' 'Retired'));


%macro linux_scl_teszt;

	/*kimeneti tábla*/
	%let outfile = test2.slc_kod_teszt_&datum.;
	
	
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
		create table tmp_joined as
		select m.*,
		       d.Marital_status, d.Sex, d.age, d.Occupation,
		       c.NUM_PURCH
		from tmp_months_sorted as m
			inner join tmp_demogr as d
			on m.ID = d.ID
			inner join tmp_num_purch as c
			on m.ID = c.ID;
	quit;
	
	
	data categ_forg(index=(PURCH_CATEG));
        set &categ_forg.;
    run;
    

	data tmp_outset (keep = &outset_keeplist.);
		length &outset_length.;
        format &outset_format.;
        label  &outset_label.;
        
        set tmp_joined (
		        where = (&worker.)
		        rename = (ID = ID_N)
		     );
         		
		ID = strip(put(ID_N, best10.));
		drop ID_N;
		
		TOTAL_PRICE = tot_price;
		
		select;
			when (num_products = 1)  PURCH_CATEG = 'B1';
			when (num_products >= 2 
			  and num_products <= 3)  PURCH_CATEG = 'B2';
			when (num_products >= 4 
			  and num_products <= 6)  PURCH_CATEG = 'B3';
			when (num_products >= 7 
			  and num_products <= 10) PURCH_CATEG = 'B4';
			otherwise do;
				call missing(PURCH_CATEG);
			end;
		end;
		
		CUST_TYPE 	= catx('-', ID, PURCH_CATEG);
		
		/*set - key teszt map-ból*/
		set categ_forg key = PURCH_CATEG /unique;
			if  _error_ then do;
                _error_ = 0;
                call missing(PURCH_TYPE);
	        end;
		
	run;
	

	/*kimenet*/
	data &outfile.;
	    set tmp_outset;
	run;

%mend;

%linux_scl_teszt;
