*IPOP missing 23jun22.sas;
options center pagesize = 60 linesize = 100 nodate pageno = 1;
dm "log; clear; out; clear;";

%let b = 500; * # bootstrap samples;

*MNAR;
data mnar;
	input short p17 ptb n;
	no17p = 1 - p17;
	cards;
0 0 0  85
0 0 1  15
0 0 . 115
0 1 0 209
0 1 1   7
0 1 .   6
1 0 0 165
1 0 1  21
1 1 0  69
1 1 1  12
1 1 .  96
;
proc print data = mnar noobs;
	var short no17p ptb n;
	title2 "MNAR";
data mnar;
	set mnar;
	retain i 0;
	do j = 1 to n; 
		if ptb = . then missing = 1;
			else missing = 0;
		i = i + 1;
		output; 
	end;
	drop j n;
proc freq data = mnar;
	tables no17p * ptb / nocol;
proc genmod data = mnar desc;
	model ptb = no17p / d = b link = log;
	estimate "lnRR" no17p 1 / exp;
	ods select modelinfo estimates;
	title2 "MNAR Observed Data Risk Ratio";
run;

*MI;
proc mi data = mnar seed = 3 nimpute = 50 out = mi;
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
	title2 "MNAR, MI Risk Ratio";
run;

run;
quit;
run;
