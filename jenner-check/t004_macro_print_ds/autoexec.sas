/* cap input rows for the captured run */
options obs=100;

/* This bundle exercises the repo's own SAS/Macros/print_ds.sas (and the
   %check_variables_exist macro it calls internally), inlined here rather
   than pulled in through the upstream autoexec.sas's
   sasautos=(macros sasautos) mechanism, since sasautos needs a filesystem
   the runner does not upload. Macro bodies below are copied byte-for-byte
   from SAS/Macros/check_variables_exist.sas and SAS/Macros/print_ds.sas. */

************************************************************************************************************
*                                                                                                          *                                                                                                          
*   Name:           check_variables_exist.sas                                                              *
*                                                                                                          *
*   Description:    Checks whether or not the variables listed exist in the input dataset. Assumes that    *
*                   the input dataset exists, so this should also be checked.                              *
*                                                                                                          *
*   Parameters:     Required: in_ds, vars                                                                  *
*                                                                                                          *                                                                     
*                   Optional:                                                                              *
*                                                                                                          *
*   Creation Date:  24/08/2021                                                                             *
*                                                                                                          *
*   Created By:     Dan Rooney                                                                             *                                                                                                       
*                                                                                                          *                 
*   Edit History:                                                                                          *
*   +---------------+-------------+---------------------------------------------------------------------+  *
*   |  Programmer   |   Date      |     Description                                                     |  *
*   +---------------+-------------+---------------------------------------------------------------------+  *
*   |               |             |                                                                     |  *
*   +---------------+-------------+---------------------------------------------------------------------+  *
************************************************************************************************************;

%macro check_variables_exist(in_ds, vars);
    %local num_vars i dsid rc var;
    
    * If no variables were provided then quit;
    %if %length(&vars) = 0 %then %do;

        %put ERROR: Must provide at least one variable;
        %return;

    %end;

    * Count how many variables were provided;
    %let num_vars = %sysfunc(countw(&vars));

    * Open the input dataset - dsid will contain the dataset ID (or 0 if the dataset does not exist);
    %let dsid = %sysfunc(open(&in_ds));

        * Loop through variables in the dataset;
        %do i = 1 %to &num_vars;

            %let var = %scan(&vars, &i, " ");

            * varnum(dataset ID, variable) will return 0 if the variable does not exist in the dataset;
            %if %sysfunc(varnum(&dsid, &var)) = 0 %then %do;

                %put ERROR: The variable &var does not exist;
                %return;

            %end;

        %end;
    
    * Close the dataset - return code is captured but not used (0 if successful, not 0 if not successful);
    %let rc = %sysfunc(close(&dsid));
%mend;

************************************************************************************************************
*                                                                                                          *                                                                                                          
*   Name:           print_ds.sas                                                                           *
*                                                                                                          *
*   Description:    Prints the input dataset using PROC PRINT. If the variables to print are not specified *
*                   then all variables are printed. Can also specify the number of observations to print.  *
*                   Requires the macro %check_variables_exist.                                             *
*                                                                                                          *
*   Parameters:     Required: in_ds                                                                        *
*                                                                                                          *                                                                     
*                   Optional: num_obs (default = 30), vars                                                 *
*                                                                                                          *
*   Creation Date:  18/08/2021                                                                             *
*                                                                                                          *
*   Created By:     Dan Rooney                                                                             *                                                                                                       
*                                                                                                          *                 
*   Edit History:                                                                                          *
*   +---------------+-------------+---------------------------------------------------------------------+  *
*   |  Programmer   |   Date      |     Description                                                     |  *
*   +---------------+-------------+---------------------------------------------------------------------+  *
*   |               |             |                                                                     |  *
*   +---------------+-------------+---------------------------------------------------------------------+  *
************************************************************************************************************;

%macro print_ds(in_ds=/*Input dataset*/,
                num_obs=30/*Number of observations to print*/,
                vars=/*Variables to print. List variables in order, separated by spaces.*/);
    * Check an input dataset was provided otherwise quit;
    %if %length(&in_ds) = 0 %then %do;

        %put ERROR: Must provide an input dataset;
        %return;

    %end;

    * Check input dataset exists;
    %if %sysfunc(exist(&in_ds)) %then %do;

        * If variables were provided then check they exist using autocall macro;
        %if %length(&vars) > 0 %then %check_variables_exist(&in_ds, &vars);

        * Print the dataset;
        proc print data=&in_ds (obs=&num_obs) label noobs;
            %if %length(&vars) > 0 %then %do;
                var &vars;
            %end;
        run;

    %end;

    * If the input dataset does not exist then quit;
    %else %put ERROR: The input dataset &in_ds does not exist;
%mend;
