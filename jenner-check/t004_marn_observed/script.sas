*IPOP missing 23jun22.sas;
options center pagesize = 60 linesize = 100 nodate pageno = 1;
dm "log; clear; out; clear;";

%let b = 500; * # bootstrap samples;

*MAR negative;
data marn;
	input short p17 ptb n;
	no17p = 1 - p17;
	cards;
0 0 0 200
0 0 1  15
0 1 0 209
0 1 1  13
1 0 0 165
1 0 1  21
1 1 . 177
;
proc print data = marn noobs;
	var short no17p ptb n;
	title2 "MAR negative";
data marn;
	set marn;
	retain i 0;
	do j = 1 to n; 
		if ptb = . then missing = 1;
			else missing = 0;
		i = i + 1;
		output; 
	end;
	drop j n;
proc freq data = marn;
	tables no17p * ptb / nocol;
proc genmod data = marn desc;
	model ptb = no17p / d = b link = log;
	estimate "lnRR" no17p 1 / exp;
	ods select modelinfo estimates;
	title2 "MAR negative, Observed Data Risk Ratio";
run;

