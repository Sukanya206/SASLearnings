/*Data Import: the two PROC IMPORT steps read AdventureWorks.xlsx from the author's
  SAS OnDemand home directory; here the two sheets are replaced by small inline
  datalines tables with the same columns, so everything after this runs as written.*/
data WORK.Product;
	infile datalines dsd truncover;
	length ProductID 8 Name $40 ProductNumber $15 Color $15 ListPrice $12;
	input ProductID Name $ ProductNumber $ Color $ ListPrice $;
datalines;
680,"HL Road Frame - Black, 58",FR-R92B-58,Black,"$1,431.50"
707,"Sport-100 Helmet, Red",HL-U509-R,Red,"$34.99"
708,"Sport-100 Helmet, Black",HL-U509,Black,"$34.99"
709,"Mountain Bike Socks, M",SO-B909-M,White,"$9.50"
711,"Sport-100 Helmet, Blue",HL-U509-B,Blue,"$34.99"
712,"AWC Logo Cap",CA-1098,Multi,"$8.99"
714,"Long-Sleeve Logo Jersey, M",LJ-0192-M,Multi,"$49.99"
717,"HL Road Frame - Red, 62",FR-R92R-62,Red,"$1,431.50"
750,"Road-150 Red, 44",BK-R93R-44,Red,"$3,578.27"
794,"Road-250 Black, 52",BK-R89B-52,Black,"$2,443.35"
953,"Touring-1000 Yellow, 60",BK-T79Y-60,Yellow,"$2,384.07"
954,"Touring-1000 Yellow, 46",BK-T79Y-46,Yellow,"$2,384.07"
958,"Touring-1000 Blue, 50",BK-T79U-50,Blue,"$2,384.07"
999,"Chain",CH-0234,,"$20.24"
;
run;
data WORK.SalesOrderDetail;
	infile datalines dsd truncover;
	length SalesOrderID 8 SalesOrderDetailID 8 OrderQty $5 ProductID 8 UnitPrice $12 LineTotal $12 ModifiedDate $30;
	input SalesOrderID SalesOrderDetailID OrderQty $ ProductID UnitPrice $ LineTotal $ ModifiedDate $;
datalines;
43659,1,1,680,"$1,431.50","$1,431.50",2012-07-01 00:00:00.000
43659,2,3,707,"$34.99","$104.97",2013-02-14 00:00:00.000
43660,3,2,707,"$34.99","$69.98",2013-08-09 00:00:00.000
43661,4,1,708,"$34.99","$34.99",2013-09-21 00:00:00.000
43662,5,4,709,"$9.50","$38.00",2014-01-05 00:00:00.000
43663,6,2,711,"$34.99","$69.98",2014-03-17 00:00:00.000
43664,7,1,712,"$8.99","$8.99",2013-11-02 00:00:00.000
43665,8,5,714,"$49.99","$249.95",2014-06-30 00:00:00.000
43666,9,1,717,"$1,431.50","$1,431.50",2013-04-22 00:00:00.000
43667,10,1,750,"$3,578.27","$3,578.27",2014-10-12 00:00:00.000
43668,11,2,794,"$2,443.35","$4,886.70",2015-02-03 00:00:00.000
43669,12,1,953,"$2,384.07","$2,384.07",2013-06-18 00:00:00.000
43670,13,1,954,"$2,384.07","$2,384.07",2014-08-25 00:00:00.000
43671,14,2,958,"$2,384.07","$4,768.14",2013-12-01 00:00:00.000
43672,15,6,999,"$20.24","$121.44",2014-05-09 00:00:00.000
43673,16,3,707,"$34.99","$104.97",2013-02-14 00:00:00.000
;
run;
/*Data Cleaning Product_Clean*/
data Product_Clean ;
	set WORK.Product (keep= ProductID Name ProductNumber Color ListPrice);
	Num_ListPrice = input (ListPrice, dollar10.2);
	drop ListPrice;
	rename Num_ListPrice = ListPrice;
run;
/*Data Cleaning SalesOrderDetail_Clean*/
data SalesOrderDetail_Clean;
	set WORK.SalesOrderDetail
	(keep = SalesOrderID SalesOrderDetailID OrderQty ProductID UnitPrice LineTotal ModifiedDate);
	Date = input (ModifiedDate, anydtdtm.);
	Num_ModifiedDate = datepart (Date);
	format Num_ModifiedDate mmddyy10.;
	Num_UnitPrice = input (UnitPrice, dollar10.2);
	Num_LineTotal = input (LineTotal, dollar10.2);
	Num_OrderQty = input (OrderQty, 10.) ;
	drop UnitPrice ModifiedDate LineTotal OrderQty Date;
	rename Num_ModifiedDate = ModifiedDate;
	rename Num_UnitPrice = UnitPrice;
	rename Num_LineTotal = LineTotal;
	rename Num_OrderQty = OrderQty;
run;
proc print data=SalesOrderDetail_Clean
(where= (ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd)obs=20);
	id SalesOrderDetailID;
	format UnitPrice dollar10.2 LineTotal dollar10.2 ModifiedDate mmddyy10.; run;
/*Joining and Merging*/
proc sort data=SalesOrderDetail_Clean; by ProductID; run;
proc sort data=Product_Clean; by ProductID; run;
data SalesDetails;
	merge SalesOrderDetail_Clean (in = S1) 
	Product_Clean (in = S2);
	by ProductID;
	if S1 = 1 and S2 = 1;
	drop SalesOrderID SalesOrderDetailID ProductNumber ListPrice;
run;
/*Sales Analysis*/
proc sort data=SalesDetails out=SalesAnalysis;
    by ProductID;
run;
data totalby;
	set SalesAnalysis;
	by ProductID;
	if first.ProductID then SubTotal = 0; 
	SubTotal + LineTotal;
	if last.ProductID then output;
	format SubTotal dollar10.2;
run;
/*data analysis*/
/*question1*/
data one;
	set SalesAnalysis;
	where Name like "%Helmet%" and Color = 'Red' and 
	ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd ; run;
data _null_;
	put nobs=;
	stop;
	set one nobs=nobs;
run;
/*question2*/
data two;
	set SalesAnalysis;
	where Color = 'Multi' and ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd ; run;
data _null_;
	put nobs=;
	stop;
	set two nobs=nobs;
run;
/*question3*/
proc sort data=SalesAnalysis out=Analysis;
    by ModifiedDate; run;
data three;
	set Analysis;
	where Name like "%Helmet%" and ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd ;
	by ModifiedDate;
	if first.ModifiedDate then SubTotal = 0; 
	SubTotal + LineTotal;
	if last.ModifiedDate then output;
	format SubTotal dollar10.2; run;
data _null_;
	put nobs=;
	stop;
	set three nobs=nobs; run;
/*question4*/
data four;
	set SalesAnalysis;
	where Color = "Yellow" and Name like "%Touring-1000%" and 
	ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd ; run;
data _null_;
	put nobs=;
	stop;
	set four nobs=nobs;
run;
/*question5*/
data five;
	set SalesAnalysis;
	where ModifiedDate>='01jan2013'd and ModifiedDate<'01jan2015'd ; run;
data _null_;
	put nobs=;
	stop;
	set five nobs=nobs;
run;
/*bar chart*/
proc sgplot data=SalesAnalysis;
	vbar Color;
	title "Number of Products by Color"; run; quit;
proc sgplot data=SalesAnalysis;
	vbar OrderQty;
	title "Number of Products by Quantity"; run; quit;