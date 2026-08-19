/* Adapted from "Project (1).sas" in oisinryan11/DS406Proj.
   Original read the survey export via:
     proc import datafile="/home/u64162398/ST662/3SudokuCombined.csv"
         out=SudokuRaw dbms=csv replace guessingrows=max; run;
   Jenner has no access to that path, so this bundle builds a small mock
   survey sample (same Before2/Time2/correct columns the original script
   reads) with a DATA step, then runs the original cleaning + PROC MEANS +
   SGPLOT logic unmodified from that point on. */

data SudokuRaw;
    length Before2 $10 correct $3 Time2 $8;
    input Before2 $ Time2 $ correct $;
    datalines;
Within_3 140 Yes
Inside 205 No
Out_3 260 Yes
Outside 175 No
No 98 Yes
Within_3 190 Yes
Out_3 230 No
No 110 Yes
Inside 168 No
Outside 245 Yes
Within_3 155 Yes
No 121 No
Out_3 200 Yes
Weird_Value 999 No
Inside 180 Yes
;
run;

/* Step 1: Clean and Convert Data */
data Sudoku_Cleaned;
    set SudokuRaw;

    /* Standardize Before2 values */
    if Before2 in ( "Within_3", "Inside") then Before2 = "within";
    else if Before2 in ("Out_3", "Outside") then Before2 = "outside";
    else if Before2 = "No" then Before2 = "no";
    else delete; /* Remove any unexpected values */

    /* Ensure Time2 is numeric */
    Time2_Num = input(Time2, best.);

    /* Remove rows where Time2 is missing after conversion */
    if not missing(Time2_Num);

    /* Keep only necessary variables */
    keep Before2 Time2_Num correct;
run;

/* Step 2: Calculate Mean Time2 for Each Category */
proc means data=Sudoku_Cleaned mean noprint;
    class Before2;
    var Time2_Num;
    output out=Mean_Time2 mean=Mean_Time;
run;

/* Step 3: Print Results */
proc print data=Mean_Time2 noobs;
    var Before2 Mean_Time;
    title "Mean Time2 for Each Before2 Category";
run;

/* Step 4: Box Plot*/
proc sgplot data=Sudoku_Cleaned;
    vbox Time2_Num / category=Before2;
    title "Box Plot of Time2 by Before2 Category";
    xaxis label="Before2 Category";
    yaxis label="Time2 (Numeric)";
run;

/* Step 5: Bar Plot of Correct*/
proc freq data=Sudoku_Cleaned noprint;
	tables Before2*correct / out=FreqData;
run;
proc sgplot data=FreqData;
	vbar Before2 / response=Count group=correct groupdisplay=cluster
		barwidth=0.4
		datalabel
		datalabelattrs=(weight=bold)
		grouporder=data;
	styleattrs datacolors=(red green);
	xaxis discreteorder=data display=(nolabel);
	yaxis label="Count";
	title "Correct Responses by Before2 Category";
run;
