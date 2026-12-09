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

*IPW;
data mcar;
	set mcar;
	if ptb = . then s = 0;
		else s = 1;
proc logistic data = mcar desc noprint;
	model s = no17p short no17p * short;
	output out = ipw p = pi;
data ipw;
	set ipw;
	if s then weight = 1 / pi;
		else weight = 0;
proc means data = ipw;
	var s weight;
proc means data = ipw;
	where s = 1;
	var s weight; run;
proc genmod data = ipw desc;
	where ptb > .;
	class i;
	model ptb = no17p / d = b link = log;
	weight weight;
	estimate "lnRR" no17p 1 / exp;
	repeated subject = i / type = ind;
	ods select modelinfo estimates geeemppest;
	title2 "MCAR IPW Risk Ratio";
run;

