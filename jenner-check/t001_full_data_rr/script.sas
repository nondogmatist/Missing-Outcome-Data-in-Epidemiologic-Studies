*IPOP missing 23jun22.sas;
options center pagesize = 60 linesize = 100 nodate pageno = 1;
dm "log; clear; out; clear;";

%let b = 500; * # bootstrap samples;

*IPOP full data;
data full;
	input short p17 ptb n;
	no17p = 1 - p17;
	cards;
0 0 0 209
0 0 1  13
0 1 0 200
0 1 1  15
1 0 0 154
1 0 1  23
1 1 0 165
1 1 1  21
;
proc print data = full noobs;
	var short no17p ptb n;
	title1 "IPOP Missing Data";
	title2 "Full Data";
data full;
	set full;
	retain i 0;
	do j = 1 to n; 
		i = i + 1;
		output; 
	end;
	drop j n;
proc freq data = full;
	tables short * no17p no17p * ptb / nocol;
proc genmod data = full desc;
	model ptb = no17p / d = b link = log;
	estimate "lnRR" no17p 1 / exp;
	ods select modelinfo estimates;
	title2 "Full Data Risk Ratio";
run;

