/* Adapted from SAS/Macros/print_ds.sas (dannycmd/travel_agency_case_study).
   print_ds.sas has no caller anywhere in this repo (it's an autocall macro
   library, meant to be invoked from the SAS/Programs/*.sas scripts, e.g.
   Section B/C call it via %print_ds(in_ds = ...)). This bundle is that
   caller: a 15-row inline DATALINES sample of this repo's real
   SAS/Data/Input/Destinations.csv, run through %print_ds first with no vars=
   (prints every column, default num_obs=30) and then again with an explicit
   vars= list and num_obs=5 - the same two calling conventions Section B/C
   use throughout (e.g. "%print_ds(in_ds = marts.contact_post)" and
   "%print_ds(in_ds = detail.households_detail, vars = customer_id
   primary_householder)"). print_ds calls the repo's %check_variables_exist
   internally whenever vars= is supplied, to validate the requested columns
   exist before printing - so the second call below exercises that path too. */

data destinations;
    length code $2 description $50;
    infile datalines dsd;
    input code $ description $;
    label code = "Destination Code"
          description = "Destination Description";
    datalines;
IN,Innsbruck
UX,Historic Towns of Holla
UD,Burgundy Bike & Barge
VN,Vietnam
RM,Rome
TE,Tenerife
ZM,Isle of Man
GW,Mayrhofen
CP,Cyprus
UT,Austrian Lakes & Mounta
LU,St Lucia
KY,Killarney
SY,Eastern Sicily
KP,Kaprun
GA,Gran Canaria
;
run;

title "All columns, default num_obs";
%print_ds(in_ds = destinations)

title "Explicit vars and num_obs=5";
%print_ds(in_ds = destinations, vars = code description, num_obs = 5)
title;
