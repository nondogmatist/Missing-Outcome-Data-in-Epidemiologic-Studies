*IPOP missing 23jun22.sas;
options center pagesize = 60 linesize = 100 nodate pageno = 1;
dm "log; clear; out; clear;";

%let b = 500; * # bootstrap samples;

*About 25% outcomes MCAR;
data mcar;
	input short p17 ptb n;
	no17p = 1 - p17;
	cards;
0 0 0 150
0 0 1 11
0 0 . 54
0 1 0 157
0 1 1 10
0 1 . 55
1 0 0 124
1 0 1 16
1 0 . 46
1 1 0 116
1 1 1 17
1 1 . 44
;
proc print data = mcar noobs;
	var short no17p ptb n;
	title2 "MCAR";
data mcar;
	set mcar;
	retain i 0;
	do j = 1 to n; 
		if ptb = . then missing = 1;
			else missing = 0;
		i = i + 1;
		output; 
	end;
	drop j n;
proc freq data = mcar;
	tables no17p * ptb / nocol;
proc genmod data = mcar desc;
	model ptb = no17p / d = b link = log;
	estimate "lnRR" no17p 1 / exp;
	ods select modelinfo estimates;
	title2 "MCAR Observed Data Risk Ratio";
run;

*MI;
proc mi data = mcar seed = 3 nimpute = 50 out = mi;
	class ptb;
	fcs nbiter = 10 logistic(ptb = short no17p short*no17p);
	var short no17p ptb;
run; ods select none; run;
proc genmod data = mi desc;
	by _imputation_;
	model ptb = no17p / d = b link = log covb;
	ods output parameterestimates = parms parminfo = info covb = covb;
run; ods select all; run;
proc mianalyze parms = parms covb = covb parminfo = info;
	modeleffects Intercept no17p;
	title2 "MCAR MI Risk Ratio";
run;


