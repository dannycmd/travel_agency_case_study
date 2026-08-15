/* Adapted from SAS/Programs/Section A.sas (dannycmd/travel_agency_case_study).
   Same import logic as the original: raw text/CSV rows are read into typed,
   labeled datasets, a value-label format is built from the destinations data,
   and holiday_cost/dates are parsed out of their raw text form. Differences
   from upstream: (1) &root\...\Input\*.csv / *.dat -> small inline DATALINES
   samples (the runner uploads only script text, not data files, so a shipped
   input/ directory would never actually reach the API) drawn from this repo's
   real SAS/Data/Input/*.csv and loyalty.dat, (2) proc printto log-to-file and
   the PDF report are dropped since this bundle runs headless, (3) row counts
   are a ~15-30 row sample instead of the full ~200k-row files. */

/* Import a sample of loyalty.dat (tab-delimited in the original) into raw.loyalty */
data raw.loyalty (drop=invested_date rename=(invested_date_new=invested_date));
    length account_id 6 loyalty_id $7 invested_date $9 initial_value 4 investor_type $10 current_value 5;
    infile datalines dlm='09'x dsd;
    input account_id loyalty_id $ invested_date $ initial_value investor_type $ current_value;
    invested_date_new = input(invested_date, date9.);
    format invested_date_new date9.
           initial_value current_value nlmnlgbp12.2;
    label account_id = "Customer Account Number"
          loyalty_id = "Loyalty Identification"
          invested_date = "Investment Date"
          initial_value = "Initial Share Value"
          investor_type = "Type of Investor"
          current_value = "Current Share Value";
    datalines;
029257	L22829	20AUG1985	100	Individual	129
000629	L147516	06FEB1971	50	Individual	1125
001535	L157911	13MAY1971	500	Individual	11250
162259	L133694	05AUG2012	100	Individual	60
040779	L75994	27MAR1988	200	Individual	252
199870	L27516	26DEC2020	1000	Individual	1000
057689	L134485	20JUN1992	200	Individual	244
080479	L28274	09DEC1998	50	Individual	42
029335	L118396	04NOV1985	100	Group	129
017885	L80019	14NOV1982	500	Individual	980
017752	L138124	18MAR1982	500	Group	980
020689	L53637	28DEC1982	50	Individual	98
010501	L22911	22AUG1980	100	Individual	202
029300	L50109	06MAY1985	100	Individual	129
162176	L94498	12MAY2013	200	Individual	160
;
run;

/* Import a sample of Households.csv into raw.households */
data raw.households (drop=dob customer_startdate contact_date rename=(dob_new=dob customer_startdate_new=customer_startdate contact_date_new=contact_date));
    length family_name $20 forename $20 dob $9 loyalty_id $20 address_1 $50 address_2 $50 address_3 $50 address_4 $50 postcode $10 email1 $50 contact_preference $7 interests $10 customer_startdate $9 contact_date $9;
    infile datalines dsd;
    input customer_id family_name $ forename $ title $ gender $ dob $ loyalty_id $ address_1 $ address_2 $ address_3 $ address_4 $ postcode $ email1 $ contact_preference $ interests $ customer_startdate $ contact_date $;
    dob_new = input(dob, date9.);
    customer_startdate_new = input(customer_startdate, date9.);
    contact_date_new = input(contact_date, date9.);
    format dob_new
           customer_startdate_new
           contact_date_new date9.;
    label customer_id = "Customer Identification"
          family_name = "Family Name"
          forename = "Forename"
          title = "Title"
          gender = "Gender"
          dob = "Date of Birth"
          loyalty_id = "Loyalty Identification"
          address_1 = "Address1"
          address_2 = "Address2"
          address_3 = "Address3"
          address_4 = "Address4"
          postcode = "Postcode"
          email1 = "Email Address"
          interests = "Customer Interests"
          contact_preference = "Customers Contact Preference"
          customer_startdate = "Customer Enrolment Date"
          contact_date = "Date Customer last Contacted";
    datalines;
8269,Causton,Harley,Mr,,,,51 Wesley Avenue,York,Yorkshire,England,YO1 9TR,harley.causton@sascasestudy.com,E-Mail,K,28FEB1997,09JAN2015
11039,Chowen,Sarah,Mrs,,,,87 Oxford Avenue Lane,Totnes,Devon,England,TQ9 7EU,sarah.chowen@sascasestudy.com,DNM,H A,14JUN1992,27OCT2014
12286,Pomfret,Franklin,Mr,,,,122 Stalmine Rd,Bradford,"Yorkshire, West",England,BD1 2RG,franklin.pomfret@sascasestudy.com,E-Mail,F,07AUG2000,10DEC2014
17927,Bisdu,Regan,,,,,34 Bath Lane,Northern Ireland,All counties,Northern Ireland,BT51 5JF,regan.bisdu@sascasestudy.com,Post,C,29FEB2000,30JAN2015
1370796,Opie,Stephany,Mrs.,F,24APR1977,L110904,113 Langstone Terrace,Goole,"Yorkshire, East (North Humberside)",England,DN14 5JL,stephany.opie@sascasestudy.com,E-Mail,A,30OCT2012,24DEC2014
1370874,Freestone,Isabela,MRS.,F,08JAN1923,,13 Pine Street,Preston,Merseyside,England,PR5 1UA,isabela.freestone@sascasestudy.com,DNM,C,30JUN1975,03APR1992
1601404,Bounds,Fidel,Dr.,M,02JUL1977,,19 White St,Buxton,Derbyshire,England,SK17 8PG,fidel.bounds@sascasestudy.com,E-Mail,J,03DEC2016,04MAR2017
1370892,Cumberledge,Karly,Miss,F,24MAY1920,L57684,10 Green Park Avenue,York,Yorkshire,England,YO6 5XX,karly.cumberledge@sascasestudy.com,DNM,G,13JUN1970,16APR1989
1601420,Charnock,Ramon,Mr,M,12JAN1962,,45 Houndiscombe Villas Lane,Docklands,London,England,E16 4AS,ramon.charnock@sascasestudy.com,E-Mail,T,03MAR2000,10JAN2015
1370762,Wicksted,Luz,Miss,F,26JUL1977,,12 Great Woodford Drive,Manchester,Lancashire,England,M26 0HU,luz.wicksted@sascasestudy.com,E-Mail,R,11MAY2014,31DEC2014
1388563,Warden,Tyler,Mrs,F,29OCT1960,,53 Devereux Terrace Spital,Leicester,Leicestershire,England,LE3 6DJ,tyler.warden@sascasestudy.com,E-Mail,,05OCT2000,21NOV2014
1370767,Brammall,Marcus,Dr,M,03JUL1974,,7 Eggbuckland Road,Gerrards Cross,Buckinghamshire,England,SL9 9NE,marcus.brammall@sascasestudy.com,E-Mail,M,16FEB2011,16DEC2014
1374460,Pottenger,Brooklyn,Mrs,F,21FEB1963,,28 Greenbank Avenue Lane East Sec 1,Ayr,Ayrshire,Scotland,KA7 2JQ,brooklyn.pottenger@sascasestudy.com,DNM,N,23JUN2009,15DEC2014
2695262,Selby,Jimena,Mrs,F,12MAY1951,,57 Carolina St,Ipswich,Suffolk,England,IP5 7EE,jimena.selby@sascasestudy.com,Post,T,08JUL1991,20DEC2014
1370907,Keast,Braxton,Mr,M,26AUG1947,,37 Whitby St,Northern Ireland,All counties,Northern Ireland,BT30 9GF,braxton.keast@sascasestudy.com,Post,F,06JUN1991,24DEC2014
2779180,Gorridge,Damon,Mr,M,12SEP1971,,60 Hoe Road,Norwich,Norfolk,England,NR11 6NX,damon.gorridge@sascasestudy.com,E-Mail,J,30JUN2011,16JAN2015
1601373,Gill,Luciano,Mr,M,22JUL1962,,67 Yeampstone Drive,Exmouth,Devon,England,EX8 4WG,luciano.gill@sascasestudy.com,E-Mail,K,26JUN2007,24JAN2015
1374457,Warr,Celine,Mrs,F,15OCT1960,,29 Wenham St,New Southgate,London,England,N11 1UW,celine.warr@sascasestudy.com,Post,Q,23DEC2005,09JUN2014
1601450,Netherway,Carson,Mr,M,07OCT1940,,108 Charnhill Close,Carr Bridge,Inverness,Scotland,PH23 3BH,carson.netherway@sascasestudy.com,DNM,,27APR1980,13SEP2013
2690811,Boddington,Pranav,Mr,M,21MAY1976,,107 Chard Road,Herne Bay,Kent,England,CT6 5JY,pranav.boddington@sascasestudy.com,Post,,13MAR2017,16MAR2017
;
run;

/* Import a sample of Destinations.csv into raw.destinations */
data raw.destinations;
    length description $50;
    infile datalines dsd;
    input code $ description $;
    datalines;
AB,Adelboden
AG,The Algarve
BM,Benimaurell
CK,Calella
CU,Cuba
CY,Conwy
DD,Danube
DL,Dublin
DU,Dubrovnik
GZ,Gozo
KN,Kerry & Cork
KP,Kaprun
LD,Les Diablerets
LL,Glen Coe
LM,La Palma
MG,Montenegro Coast
MK,Marrakesh
MR,Morocco - Atlas
NG,Niagara
PG,Patagonia
PT,Corsica
TG,Tegernsee
UL,Waterways towards Venic
UQ,Leisurely Danube
VA,Vienna
VS,Ulvik
WG,Northern France
XC,Corfu Trail
ZD,Offa's Dyke
ZK,Zakopane
;
run;

/* Create a SAS format called 'dest_code' from raw.destinations */
data destinations_fmt;
    set raw.destinations (rename=(description=label code=start));
    type = "C";
    fmtname = "dest_code";
run;

/* Store the 'dest_code' format in the shared library */
proc format lib=shared cntlin=destinations_fmt;
run;

/* Import a sample of Bookings.csv into raw.bookings
   Applying the new 'dest_code' format to the destination_code column */
data raw.bookings (drop=holiday_cost booked_date departure_date rename=(holiday_cost_new=holiday_cost booked_date_new=booked_date departure_date_new=departure_date));
    length family_name $30 brochure_code $2 room_type $20 booked_date $9 departure_date $9 holiday_cost $20;
    infile datalines dsd;
    input family_name $ brochure_code $ room_type $ booking_id $ customer_id booked_date $ departure_date $ duration pax insurance_code holiday_cost $ destination_code $;
    holiday_cost = substr(holiday_cost, 2);
    holiday_cost_new = input(holiday_cost, comma9.2);
    booked_date_new = input(booked_date, date9.);
    departure_date_new = input(departure_date, date9.);
    format holiday_cost_new nlmnlgbp9.2
           booked_date_new
           departure_date_new date9.
           destination_code $dest_code.;
    label booking_id = "Booking ID"
          customer_id = "Customer ID"
          family_name = "Family Name"
          brochure_code = "Brochure of Destination"
          booked_date = "Date Customer Booked Holiday"
          departure_date = "Holiday Departure Date"
          duration = "Number of Nights"
          pax = "Number of Passengers"
          insurance_code = "Customer Added Insurance"
          room_type = "Room Type"
          holiday_cost = "Total Cost of Holiday"
          destination_code = "Destination Code";
    datalines;
Pendell,C,Family,331696,368184,21JUL2013,27OCT2013,14,4,0,"£5,327.44",LD
Berrow,W,Tripple,710244,963880,07FEB2015,30APR2015,3,3,0,£549.78,CY
Bottomley,I,Double,1062948,1524431,31OCT2018,14MAY2019,14,2,0,"£1,684.22",DL
Routley,T,Tripple,1927656,2889867,10AUG2013,17OCT2013,14,3,0,"£3,997.92",DU
Plowden,B,Double,1081429,1553873,16OCT2017,20APR2018,7,2,0,£855.86,KP
Rainford,G,Family,1341697,1964344,14JAN2014,06AUG2014,12,5,1,"£5,718.98",ZK
Pearson,V,Double,1755894,2617208,06FEB2013,04NOV2013,7,2,0,"£1,338.20",UL
Kestle,K,Family,1930995,2894767,28SEP2019,14JUL2020,7,4,0,"£2,664.44",VA
Renshaw,X,Single,301571,318472,31JAN2014,31OCT2014,7,1,0,£430.16,KN
Sayer,E,Double,1800892,2690024,19OCT2012,02AUG2013,14,2,0,"£2,671.10",WG
Gooderston,K,Single,528325,679089,26JAN2015,14NOV2015,14,1,0,£857.50,LL
Chugg,M,Single,1821705,2721134,11FEB2013,19APR2013,14,1,0,"£1,341.14",PT
Morkam,Y,Dormitory,1257504,1829652,24DEC2020,20SEP2021,14,6,0,"£7,982.44",UQ
Dunstone,D,Tripple,1295572,1894955,05FEB2014,22APR2014,7,3,1,"£2,013.86",BM
Honess,O,Tripple,1168986,1690356,17OCT2013,25JUL2014,14,3,1,"£4,001.14",GZ
Gauntlett,O,Dormitory,910585,1280522,21AUG2013,05NOV2013,14,6,1,"£10,095.26",NG
Dorey,M,Family,1608188,2382175,27SEP2019,16OCT2019,12,5,0,"£7,216.98",MR
Hesketh,W,Single,1201535,1742794,11JAN2014,25MAR2014,7,1,0,£673.24,LM
Leadbeater,E,Single,1151284,1661908,03MAR2016,23MAY2016,14,1,1,"£1,334.32",MG
Cakebread,N,Tripple,1722973,2566912,04FEB2015,03AUG2015,12,3,0,"£3,430.84",TG
;
run;

proc contents data=raw._all_;
run;

proc print data=raw.bookings label noobs;
run;
