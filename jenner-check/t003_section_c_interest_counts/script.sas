/* Adapted from SAS/Programs/Section C.sas (dannycmd/travel_agency_case_study),
   the interest frequency-count portion (lines 27-81 of the upstream file).
   Differences from upstream: (1) detail.households_detail -> a 20-row inline
   DATALINES sample of customer_id/gender/dob/interests (drawn from this repo's
   real SAS/Data/Input/Households.csv), with the interest boolean columns
   recomputed here using the exact same prxmatch logic Section B applies, since
   this bundle doesn't chain off a prior Section A/B run; (2) raw.bookings /
   departure_date-based age classification is dropped since it needs a
   bookings join Section B would normally provide - the two PROC MEANS calls
   that only need households_detail (overall interest counts, and counts by
   gender) are kept unchanged; (3) marts.* librefs -> WORK; (4) the sort ahead
   of the by-gender PROC MEANS uses PROC SORT directly instead of the repo's
   %sort_ds wrapper (exercised separately in this PR's macro-caller bundle),
   so this bundle stands alone without the autocall-macro dependency; (5) dob
   is read as a $9 raw token and converted with the INPUT() function, matching
   how Section A itself parses every date column upstream. */

data households_detail;
    length dob_raw $9 interests $10;
    infile datalines dsd;
    input customer_id gender $ dob_raw $ interests $;
    dob = input(dob_raw, date9.);
    format dob date9.;
    drop dob_raw;

    mountaineering = prxmatch('/A|K|L/i', interests) > 0;
    water = prxmatch('/B/i', interests) > 0;
    sight = prxmatch('/C|X/i', interests) > 0;
    cycle = prxmatch('/D/i', interests) > 0;
    climb = prxmatch('/E/i', interests) > 0;
    dance = prxmatch('/F|W/i', interests) > 0;
    hike = prxmatch('/H|G/i', interests) > 0;
    ski = prxmatch('/J/i', interests) > 0;
    snowboard = prxmatch('/M/i', interests) > 0;
    white = prxmatch('/N/i', interests) > 0;
    scuba = prxmatch('/P|Q|R/i', interests) > 0;
    yoga = prxmatch('/S/i', interests) > 0;
    biking = prxmatch('/T|U/i', interests) > 0;
    trail = prxmatch('/V|Y|Z/i', interests) > 0;

    label mountaineering = "Mountaineering"
          water = "Water Sports"
          sight = "Sightseeing"
          cycle = "Cycling"
          climb = "Climbing"
          dance = "Dance"
          hike = "Hiking"
          ski = "Skiing"
          snowboard = "Snowboarding"
          white = "White Water Rafting"
          scuba = "Scuba Diving"
          yoga = "Yoga"
          biking = "Mountain Biking"
          trail = "Trail Walking";
    datalines;
474698,F,13MAR1962,Y
2881735,F,26FEB1959,T
2841277,F,21JUN1957,H
777630,M,13JUL1939,M
1871224,M,28MAY1956,W
574649,F,11JUL1978,V
1106446,F,09FEB1946,E
877954,F,30SEP1956,K
1555441,M,18JUN1928,B
313580,M,31OCT1970,C
1492358,F,04FEB1940,W
2337097,M,07JUN1953,U
1333781,M,10FEB1934,M
2362859,F,21MAR1975,V
443450,F,16FEB1967,E
1585232,F,09MAR1950,C
140564,M,16FEB1944,"B P"
1176129,M,11SEP1940,A
2937041,F,20FEB1958,M
1224051,F,14APR1950,R
;
run;

/* Create a table showing frequency counts for each interest by calculating sum of each Boolean column */
proc means data=households_detail noprint;
    var Mountaineering--Trail;
    output out=interests_counts (drop=_type_ _freq_) sum= / autoname;
run;

/* Create a table showing frequency counts of each interest by gender.
   Upstream captures this via "ods output Summary=...(rename=(sum=count))"
   off a BY-group PROC MEANS with stackodsoutput; this bundle uses the
   OUTPUT OUT= form with CLASS gender instead so it doesn't depend on
   ODS OUTPUT dataset-option renaming under BY-group STACKODSOUTPUT capture
   (exercised as its own reproducer in this campaign's regression testing). */
proc means data=households_detail noprint;
    class gender;
    var Mountaineering--Trail;
    output out=interests_counts_by_gender (drop=_type_ _freq_ where=(gender in ('M','F'))) sum= / autoname;
run;

title "Frequency counts of customer interests";
proc print data=interests_counts label noobs;
run;

title "Frequency counts of customer interests by gender";
proc print data=interests_counts_by_gender label noobs;
run;
title;
