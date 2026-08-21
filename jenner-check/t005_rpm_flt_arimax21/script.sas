/* Adapted from Models/6-RPM_FLT_ARIMAX21.sas
 * Original reads PROJECT1.AIRTRAFFIC_FLT_RAMP_F (a local SAS library on
 * the author's machine). Here the same 30 monthly observations are
 * sampled directly from the repo's own Models/airtraffic_FLT_RAMP.csv
 * and loaded inline. The ARIMAX(1,2,12) transfer-function model of RPM
 * against flight counts is untouched.
 */

ods noproctitle;
ods graphics / imagemap=on;

data work.preProcessedData;
	input Date :monyy7. RPM Flt;
	format Date monyy7.;
	datalines;
JUL2020 22058844 427918
AUG2020 23814064 459910
SEP2020 23063760 397791
OCT2020 27858809 433913
NOV2020 27949973 450701
DEC2020 30826732 467620
JAN2021 27792473 449262
FEB2021 26318431 396590
MAR2021 42678566 541632
APR2021 47638554 555249
MAY2021 57814938 610401
JUN2021 68533017 666566
JUL2021 78039874 717100
AUG2021 71730666 712664
SEP2021 60545242 654042
OCT2021 66919419 677379
NOV2021 67941900 668512
DEC2021 71870782 665686
JAN2022 56453337 628054
FEB2022 58032817 586629
MAR2022 77887859 691979
APR2022 78800100 679597
MAY2022 83495540 709698
JUN2022 87619968 708118
JUL2022 92074279 739118
AUG2022 87914480 726120
SEP2022 80324058 679388
OCT2022 84114840 697047
NOV2022 78886747 664820
DEC2022 82320321 663948
;
run;

proc sort data=work.preProcessedData out=Work.preProcessedData;
	by Date;
run;

proc arima data=Work.preProcessedData plots
     (only)=(series(corr crosscorr) residual(corr normal wn)
		forecast(forecast forecastonly) ) out=work.out0003;
	identify var=RPM(1 12) crosscorr=(Flt(1 12) ) outcov=work.outcov0003;
	estimate p=(1 2) q=(12) input=(1 $ Flt) method=ML outest=work.outest0003
		outstat=work.outstat0003;
	forecast lead=12 back=0 alpha=0.05 id=Date interval=month printall;
	run;
quit;

proc delete data=Work.preProcessedData;
run;
