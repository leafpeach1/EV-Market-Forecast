/* Adapted from EV_Market.sas (lines 150-200): the repo's forecasting step --
   filter to a historical window, tabulate registrations per model year with
   PROC FREQ, and project the next 12 periods with PROC FORECAST (expo
   method), same as the source. Historical window widened slightly (>=2012)
   so the smaller sample still gives PROC FORECAST enough history points.
   INTERVAL=Day in the source produced a forecast where annual Model_Year
   values were read as daily periods; INTERVAL=year here matches the
   annual data and the "2024-2035" forecast window named in the source's
   own plot title. */
data project;
length VIN $15 County $25 City $15 CAFV_Eligibility $45 Veh_Loc $35 E_Utility $55;
input VIN $ County $ City $ State $ Postal_Code Model_year Make $ Model $ EV_Type $ CAFV_Eligibility $ EV_Range Base_MSRP Leg_Dist DOL_VehicleID Veh_Loc $ E_Utility $ Census ;
datalines;
5YJ3E1EA1J King Seattle WA 98101 2018 TESLA MODEL_3 BEV Eligible 220 0 43 123456781 loc1 PSE 53033000100
5YJSA1E20H King Bellevue WA 98004 2017 TESLA MODEL_S BEV Eligible 210 0 41 123456782 loc2 PSE 53033000200
1N4AZ0CP0F Snohomish Everett WA 98201 2015 NISSAN LEAF BEV Eligible 84 0 38 123456783 loc3 PSE 53061000100
JN1AZ0CP7B King Redmond WA 98052 2012 NISSAN LEAF BEV Eligible 73 0 45 123456784 loc4 PSE 53033000300
1G1FW6S06H Pierce Tacoma WA 98402 2017 CHEVROLET BOLT_EV BEV Eligible 238 0 27 123456785 loc5 TACOMA_POWER 53053000100
1G1FY6S06M King Kirkland WA 98033 2021 CHEVROLET BOLT_EV BEV Eligible 259 36620 48 123456786 loc6 PSE 53033000400
1FADP5AU0F King Seattle WA 98109 2019 FORD FUSION PHEV Eligible 26 0 36 123456787 loc7 PSE 53033000500
5YJXCAE20J Thurston Olympia WA 98501 2018 TESLA MODEL_X BEV Eligible 238 0 22 123456788 loc8 PSE 53067000100
1C4RJYB61N King Seattle WA 98115 2022 JEEP WRANGLER PHEV NotEligible 25 53445 46 123456789 loc9 SCL 53033000600
5YJ3E1EB2K Kitsap Bremerton WA 98310 2019 TESLA MODEL_3 BEV Eligible 220 0 26 123456790 loc10 PSE 53035000100
KM8K33AGXN Spokane Spokane WA 99201 2022 HYUNDAI KONA BEV Eligible 258 0 6 123456791 loc11 AVISTA 53063000100
5YJYGDEE1M King Renton WA 98055 2021 TESLA MODEL_Y BEV Eligible 326 0 11 123456792 loc12 PSE 53033000700
WBY8P2C05K King Bothell WA 98011 2019 BMW I3 BEV Eligible 153 0 1 123456793 loc13 PSE 53033000800
1N4BZ1CP2R King FederalWay WA 98003 2024 NISSAN LEAF BEV Eligible 212 0 30 123456794 loc14 PSE 53033000900
1FMCU0EZXN Clark Vancouver WA 98661 2022 FORD MACH-E BEV Eligible 270 0 17 123456795 loc15 CPU 53011000100
5YJ3E1EA7K King Seattle WA 98118 2019 TESLA MODEL_3 BEV Eligible 220 0 37 123456796 loc16 PSE 53033001000
2C4RC1N71M Snohomish Lynnwood WA 98036 2021 CHRYSLER PACIFICA PHEV Eligible 32 0 32 123456797 loc17 SnoPUD 53061000200
1N4BZ0CP5G King Shoreline WA 98133 2016 NISSAN LEAF BEV Eligible 84 0 32 123456798 loc18 SCL 53033001100
5YJ3E1EB6K Whatcom Bellingham WA 98225 2020 TESLA MODEL_3 BEV Eligible 322 0 42 123456799 loc19 PSE 53073000100
1G1FW6S08J King Issaquah WA 98027 2020 CHEVROLET BOLT_EV BEV Eligible 259 0 5 123456800 loc20 PSE 53033001200
5YJSA1E2XL King Seattle WA 98105 2020 TESLA MODEL_S BEV Eligible 373 0 43 123456801 loc21 PSE 53033001300
1N4AZ1CP4L King Tukwila WA 98168 2020 NISSAN LEAF BEV Eligible 149 0 11 123456802 loc22 PSE 53033001400
1G1FZ6S02M Pierce Puyallup WA 98371 2021 CHEVROLET BOLT_EV BEV Eligible 259 0 25 123456803 loc23 PSE 53053000200
1FMCU0EZ5N King Auburn WA 98001 2023 FORD MACH-E BEV Eligible 270 0 30 123456804 loc24 PSE 53033001500
;
run;

DATA years;
    SET project;
    IF Model_Year >= 2012;
    if Model_Year <= 2024;
RUN;

proc sort data=years;
by Model_Year;
run;

proc print data=years;
run;

PROC FREQ DATA=years order=freq;
    TABLES Model_Year / OUT=yearfreq (RENAME=(COUNT=Frequency)) ;
RUN;

/* Sort the data by Model_Year */
proc sort data=yearfreq;
    by Model_Year;
run;

PROC FORECAST data=yearfreq out=forecasted_data lead=12 interval=year method=expo;
    ID Model_Year;
    VAR Frequency;
RUN;

proc print data = forecasted_data;
run;

proc sgplot data=forecasted_data;
    scatter x=Model_Year y= Frequency / datalabel=Model_Year markerattrs=(symbol=circlefilled size=7 color=blue) legendlabel="Forecasted";
    series x=Model_Year y=Frequency / datalabel= Frequency lineattrs=(color=blue thickness=2px);
    xaxis type=time;
    yaxis label="Forecast";
    keylegend / location=inside position=topright across=1;
    title "Forecasted EV Market Growth 2024-2035";
run;
