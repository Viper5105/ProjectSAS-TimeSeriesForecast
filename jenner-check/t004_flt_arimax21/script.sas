/* Adapted from Models/5-Flt_ARIMAX21.sas
 * Original reads PROJECT1.AIRTRAFFIC_F1 (a local SAS library on the
 * author's machine). Here the same 30 monthly observations are sampled
 * directly from the repo's own Models/airtraffic_FLT_RAMP.csv and
 * loaded inline. The ARIMAX(1,2,12) transfer-function model against
 * Ramp (the ramp-up recovery index this repo derives from COVID-era
 * flight volume) is untouched.
 */

ods noproctitle;
ods graphics / imagemap=on;

data work.preProcessedData;
	input Date :monyy7. Flt Ramp;
	format Date monyy7.;
	datalines;
JUL2020 427918 -0.88888888
AUG2020 459910 -0.85185184
SEP2020 397791 -0.8148148
OCT2020 433913 -0.77777776
NOV2020 450701 -0.74074072
DEC2020 467620 -0.70370368
JAN2021 449262 -0.66666664
FEB2021 396590 -0.6296296
MAR2021 541632 -0.59259256
APR2021 555249 -0.55555552
MAY2021 610401 -0.51851848
JUN2021 666566 -0.48148144
JUL2021 717100 -0.4444444
AUG2021 712664 -0.40740736
SEP2021 654042 -0.37037032
OCT2021 677379 -0.33333328
NOV2021 668512 -0.29629624
DEC2021 665686 -0.2592592
JAN2022 628054 -0.22222216
FEB2022 586629 -0.18518512
MAR2022 691979 -0.14814808
APR2022 679597 -0.11111104
MAY2022 709698 -0.074074
JUN2022 708118 -0.03703696
JUL2022 739118 0
AUG2022 726120 0
SEP2022 679388 0
OCT2022 697047 0
NOV2022 664820 0
DEC2022 663948 0
;
run;

proc sort data=work.preProcessedData out=Work.preProcessedData;
	by Date;
run;

proc arima data=Work.preProcessedData plots
     (only)=(series(corr crosscorr) residual(corr normal wn)
		forecast(forecast forecastonly) ) out=work.out0002;
	identify var=Flt(1 12) crosscorr=(Ramp(1 12) ) outcov=work.outcov0002;
	estimate p=(1 2) q=(12) input=(Ramp) method=ML outest=work.outest0002
		outstat=work.outstat0002;
	forecast lead=12 back=0 alpha=0.05 id=Date interval=month printall;
	run;
quit;

proc delete data=Work.preProcessedData;
run;
