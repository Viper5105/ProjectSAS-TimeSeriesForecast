/* Adapted from Models/2-RPM_ARIMA11.sas
 * Original reads PROJECT1.AIRTRAFFIC_F1 (a local SAS library on the
 * author's machine). Here the same 30 monthly RPM observations are
 * sampled directly from the repo's own Models/airtraffic_FLT_RAMP.csv
 * and loaded inline. The ARIMA(1,12) identify/estimate/forecast logic
 * is untouched.
 */

ods noproctitle;
ods graphics / imagemap=on;

data work.preProcessedData;
	input Date :monyy7. RPM;
	format Date monyy7.;
	datalines;
JUL2020 22058844
AUG2020 23814064
SEP2020 23063760
OCT2020 27858809
NOV2020 27949973
DEC2020 30826732
JAN2021 27792473
FEB2021 26318431
MAR2021 42678566
APR2021 47638554
MAY2021 57814938
JUN2021 68533017
JUL2021 78039874
AUG2021 71730666
SEP2021 60545242
OCT2021 66919419
NOV2021 67941900
DEC2021 71870782
JAN2022 56453337
FEB2022 58032817
MAR2022 77887859
APR2022 78800100
MAY2022 83495540
JUN2022 87619968
JUL2022 92074279
AUG2022 87914480
SEP2022 80324058
OCT2022 84114840
NOV2022 78886747
DEC2022 82320321
;
run;

proc sort data=work.preProcessedData out=Work.preProcessedData;
	by Date;
run;

proc arima data=Work.preProcessedData plots
     (only)=(series(corr crosscorr) residual(corr normal wn)
		forecast(forecast forecastonly) ) out=work.out;
	identify var=RPM(1 12) outcov=work.outcov;
	estimate p=(1) q=(12) method=ML outest=work.outest outstat=work.outstat;
	forecast lead=12 back=0 alpha=0.05 id=Date interval=month;
	run;
quit;

proc delete data=Work.preProcessedData;
run;
