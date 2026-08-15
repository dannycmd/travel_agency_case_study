/* Adapted from SAS/Programs/Section B.sas (dannycmd/travel_agency_case_study),
   the PROC SQL shareholders join (lines 199-207) and the deposit/balance
   booking split (lines 172-193) - two independent pieces of Section B logic
   that only need raw.loyalty / raw.households / raw.bookings, not the whole
   households_detail pipeline (covered separately in this PR's
   t002_section_b_households bundle). Differences from upstream: (1) raw.loyalty
   -> an 8-row inline DATALINES sample of this repo's real
   SAS/Data/Input/loyalty.dat, chosen so 4 of the 8 loyalty_ids genuinely match
   loyalty_ids carried by the households sample below (real relational overlap
   from this repo's own data, not invented keys) and 4 are orphaned (no
   matching household, exercising the loyalty side of the LEFT JOIN); (2)
   raw.households -> a 10-row inline DATALINES sample of real
   SAS/Data/Input/Households.csv (4 rows with a matching loyalty_id, 6 with
   none, exercising the household side); (3) raw.bookings -> a 10-row inline
   DATALINES sample of real SAS/Data/Input/Bookings.csv, deliberately including
   3 bookings with a genuine sub-42-day booked-to-departure gap (found by
   scanning the real Bookings.csv for date_diff <= 42) alongside 7 with a
   longer gap, so both branches of the deposit/balance split below actually
   fire; (4) the detail and marts librefs are replaced with WORK. */

data raw_loyalty;
    length loyalty_id $7 invested_date $9 investor_type $10;
    infile datalines dsd dlm='09'x;
    input account_id loyalty_id $ invested_date $ initial_value investor_type $ current_value;
    datalines;
150780	L46666	06MAY2011	1000	Individual	400
047698	L101933	24JAN1991	200	Individual	248
010122	L143814	07DEC1980	1000	Individual	2020
141530	L82035	26JAN2010	1000	Individual	0
137399	L126949	22NOV2008	200	Individual	-40
116669	L26374	02MAR2005	100	Individual	-80
099537	L74868	08DEC2001	500	Individual	435
066845	L139895	16JUN1995	100	Individual	81
;
run;

data raw_households;
    length family_name $20 forename $20 title $8 gender $1 dob $9 loyalty_id $20 address_1 $50 address_2 $50 address_3 $50 address_4 $50 postcode $10 email1 $50 contact_preference $7 interests $10 customer_startdate $9 contact_date $9;
    infile datalines dsd;
    input customer_id family_name $ forename $ title $ gender $ dob $ loyalty_id $ address_1 $ address_2 $ address_3 $ address_4 $ postcode $ email1 $ contact_preference $ interests $ customer_startdate $ contact_date $;
    datalines;
88968,File-S,Moses,Mr.,M,03JAN1938,L143814,65 Athenaeum Street Lane East,Redruth,Cornwall,England,TR16 4QA,moses.file-s@sascasestudy.com,DNM,D,09APR1980,08NOV2007
239725,Dommett,Sammy,Mr.,M,07DEC1961,L26374,80 Manadon Hill,Wellingborough,Northamptonshire,England,NN8 4EJ,sammy.dommett@sascasestudy.com,DNM,,17OCT2004,29JAN2015
514289,Syrett,Alexus,Mrs.,F,09OCT1968,L46666,71 Southwell Road,Thirsk,"Yorkshire, North",England,YO7 4EG,alexus.syrett@sascasestudy.com,DNM,M,20AUG2010,26AUG2014
1189345,Boughey,Alina,Mrs,F,28FEB1963,L126949,61 Freeland St,Kenilworth,Warwickshire,England,CV8 2GP,alina.boughey@sascasestudy.com,E-Mail,K,10SEP2008,05NOV2014
2940358,Calcutt,Wesley,Dr,M,11SEP1963,,77 Ernesettle Road Lane West,Tonbridge,Kent,England,TN9 2SD,wesley.calcutt@sascasestudy.com,Post,P,18APR2005,11DEC2014
144778,Hollier,Iliana,Mrs,F,26JUL1980,,97 Linkadells,Cambridge,Cambridgeshire,England,CB3 0BP,iliana.hollier@sascasestudy.com,Post,M,31DEC2017,01JUN2018
2797612,Braund,Tyra,Mrs,F,13OCT1955,,"62 Albert Rd, Tuebrook",Lancing,Sussex,England,BN15 8UT,tyra.braund@sascasestudy.com,Post,S,31MAY2001,22DEC2014
940375,Boyle,Kaila,Mrs.,F,22JUN1957,,7 Victoria Bridge Frogmore/Home Park,Loughborough,Leicestershire,England,LE11 1PG,kaila.boyle@sascasestudy.com,Post,,14DEC1999,16DEC2014
930926,Rawsthorne,Jazmin,Mrs,F,,,67 Northampton Close,Fareham,Hampshire,England,PO16 9AT,jazmin.rawsthorne@sascasestudy.com,E-Mail,A,23DEC2008,14DEC2014
2841231,Hartop,Pablo,Mr.,M,17JAN1953,,107 Admiralty Street Ope South,Salisbury,Wiltshire,England,SP1 1NP,pablo.hartop@sascasestudy.com,E-Mail,Z,29DEC1999,13DEC2014
;
run;

data raw_bookings;
    length family_name $30 brochure_code $2 room_type $20 booked_date $9 departure_date $9 holiday_cost $20 destination_code $8;
    infile datalines dsd;
    input family_name $ brochure_code $ room_type $ booking_id $ customer_id booked_date $ departure_date $ duration pax insurance_code holiday_cost $ destination_code $;
    booked_date_n = input(booked_date, date9.);
    departure_date_n = input(departure_date, date9.);
    format booked_date_n departure_date_n date9.;
    datalines;
Littler,M,Single,1599839,2368009,29SEP2013,26JUN2014,14,1,0,"£1,337.50",UT
Miller,V,Family,436206,534751,28NOV2012,15MAR2013,7,4,0,"£1,681.42",ZD
Sealey,P,Single,538633,694076,16OCT2014,17APR2015,14,1,1,£848.50,XA
Clancy,D,Double,1911974,2863313,24DEC2013,20SEP2014,7,2,0,£842.98,TH
Weller,A,Tripple,1904271,2851435,15JAN2015,30APR2015,7,3,0,"£1,995.72",MO
Cuber,Y,Family,517621,659823,17JUN2011,31MAR2012,7,5,0,"£3,337.90",LW
Wilkins,B,Family,327116,360358,09JUL2019,10SEP2019,14,5,1,"£6,659.92",ZK
Dexter,P,Double,1993468,2990115,23JUL2014,25AUG2014,14,2,0,"£2,663.52",QK
Griffiths,L,Tripple,148112,77097,10NOV2014,04DEC2014,7,3,0,"£2,013.96",GA
Prettyjohn,K,Family,1759474,2622467,28NOV2013,08DEC2013,7,4,0,"£2,677.20",DO
;
run;

/* Create a dataset containing only the customers that are shareholders and details from the households dataset about these customers */
proc sql;
    CREATE TABLE shareholders (drop=l_id h_id) AS
        SELECT COALESCE(l_id, h_id) as loyalty_id,
               *
        FROM raw_loyalty (rename=(loyalty_id=l_id)) l
        LEFT JOIN raw_households (rename=(loyalty_id=h_id)) h
            ON l_id = h_id;
quit;

title "Shareholders (loyalty LEFT JOIN households, COALESCE'd loyalty_id)";
proc print data=shareholders noobs;
    var loyalty_id account_id customer_id family_name forename investor_type;
run;

/* Customers pay for their holiday through payment of a deposit of 20% at point of booking
   The remaining balance of 80% is paid within the six week period preceding the holiday departure date
   If a holiday is booked within six weeks of departure a single invoice for the full balance is issued */
data bookings_deposit bookings_balance (drop=deposit balance);
    set raw_bookings;
    /* Number of days between the date the holiday was booked and the departure date */
    date_diff = intck('DAY', booked_date_n, departure_date_n);

    /* Six weeks = 42 days
       Calculate deposit and balance if date_diff < 42 days */
    if date_diff > 42 then do;
        deposit = 0.2 * 100;
        balance = 0.8 * 100;
        output bookings_deposit;
    end;

    else output bookings_balance;

    drop date_diff;
run;

title "Bookings needing a deposit + balance invoice (booked more than 6 weeks ahead)";
proc print data=bookings_deposit noobs;
    var family_name booked_date departure_date deposit balance;
run;

title "Bookings needing a single full-balance invoice (booked within 6 weeks)";
proc print data=bookings_balance noobs;
    var family_name booked_date departure_date;
run;
title;
