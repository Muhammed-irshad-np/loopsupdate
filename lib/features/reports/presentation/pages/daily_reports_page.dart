
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/reports/reports.dart' show CompleteReport, TopSelling, OrderDineIn;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {

  List<String> selectedList = [];

  List<CheckboxData> checkboxList = [
    CheckboxData(
      title: "SALES & ALLOWANCES",
    ),
    CheckboxData(
      title: "SALES",
    ),
    CheckboxData(
      title: "DISCOUNTS",
    ),
    CheckboxData(
      title: "CREDIT SALE DETAILS",
    ),
    CheckboxData(
      title: "PAYMENT DETAILS",
    ),
    CheckboxData(
      title: "VOID ITEMS DETAILS",
    ),
    CheckboxData(
      title: "ORDER TYPE DETAILS",
    ),
    CheckboxData(
      title: "SALES BY CATEGORY",
    ),
    CheckboxData(
      title: "TOP SELLING ITEMS",
    ),
    CheckboxData(
      title: "DINE IN DETAILS",
    ),
  ];
  void updateReportData(int index, bool value, reportData) {
    if (value) {

      switch (index) {
        case 0:
          selectedList.add("isGross");
          break;
        case 1:
          selectedList.add("isSales");
          break;
        case 2:
          selectedList.add("isDiscount");
          break;
        case 3:
          selectedList.add("isCreditSales");
          break;
        case 4:
          selectedList.add("isPayment");
          break;
        case 5:
          selectedList.add("isDamage");
          break;
        case 6:
          selectedList.add("isOrdertype");
          break;
        case 7:
          selectedList.add("isCategory");
          break;
        case 8:
          selectedList.add("isTopselling");
          break;
        case 9:
          selectedList.add("isDineIn");
          break;
      }
    } else {
      switch (index) {
        case 0:
          selectedList.remove("isGross");
          break;

        case 1:
          selectedList.remove("isSales");
          break;
        case 2:
          selectedList.remove("isDiscount");
          break;
        case 3:
          selectedList.remove("isCreditSales");
          break;
        case 4:
          selectedList.remove("isPayment");

          break;
        case 5:
          selectedList.remove("isDamage");
          break;
        case 6:
          selectedList.remove("isOrdertype");
          break;
        case 7:
          selectedList.remove("isCategory");
          break;
        case 8:
          selectedList.remove("isTopselling");
          break;
        case 9:
          selectedList.remove("isDineIn");
          break;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    setControllerValues();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void setControllerValues() {
    final paymentProvider = context.read<PaymentProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final DateFormat dateFormat = DateFormat("dd-MM-yyyy");
      paymentProvider.startDate = DateTime.now();
      paymentProvider.startDateController.text =
          dateFormat.format(paymentProvider.startDate);
      paymentProvider.endDate = DateTime.now();
      paymentProvider.endDateController.text =
          dateFormat.format(paymentProvider.endDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
      color: themeProvider.shadowColor,
      child: Consumer<PaymentProvider>(builder: (context, data, child) {
        return data.isReportPageLoading == true
            ? Container(
                color: themeProvider.shadowColor,
                child: Center(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: Padding(
                        padding: EdgeInsets.only(top: 0.sh),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SpinKitDualRing(
                              color: themeProvider.secondaryHeaderColor,
                              size: 50,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              context
                                  .watch<PaymentProvider>()
                                  .loaderMessageOnReportsScreen,
                              style: kfDisplayTitleSB.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                          ],
                        ),),
                  ),
                ),
              )
            : Container(
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.only(left: 20.sw, top: 10.sw),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _headerDateRange(),
                      _reportView(data),
                    ],),
              );
      },),
    );
  }

  Container _headerDateRange() {
    final paymentProvider = context.read<PaymentProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.only(right: 15.sw),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.15,
                child: TextFormField(
                    controller: paymentProvider.startDateController,
                    style: TextStyle(
                        color: themeProvider.secondaryHeaderColor,
                        fontSize: 18.sf,),
                    decoration: InputDecoration(
                        icon: Icon(
                          Icons.calendar_today,
                          color: themeProvider.secondaryHeaderColor,
                        ), //icon of text field
                        labelText: "Start Date",
                        labelStyle: kfSmallTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: themeProvider.secondaryHeaderColor,),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                              color: themeProvider.secondaryHeaderColor,),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,),), //label text of field

                    readOnly: true, // when true user cannot edit text
                    onTap: () => context
                        .read<PaymentProvider>()
                        .selectStartDate(context),),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.15,
                  child: TextFormField(
                      controller: paymentProvider.endDateController,
                      style: TextStyle(
                          color: themeProvider.secondaryHeaderColor,
                          fontSize: 18.sf,),
                      decoration: InputDecoration(
                          icon: Icon(
                            Icons.calendar_today,
                            color: themeProvider.secondaryHeaderColor,
                          ), //icon of text field
                          labelText: "End Date",
                          labelStyle: kfSmallTitleSB.copyWith(
                              color: themeProvider.secondaryHeaderColor,),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,),), //label text of field

                      readOnly: true, // when true user cannot edit text
                      onTap: () => context
                          .read<PaymentProvider>()
                          .selectEndDate(context),),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: SizedBox(
                  width: 110.sw,
                  height: 45.sh,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.all(themeProvider.primaryColor),
                    ),
                    onPressed: () async {
                      await paymentProvider.generateFinalReport(
                          context: context,);
                    },
                    child: Text(
                      "Search",
                      style: kfMediumTitleR.copyWith(
                        color: themeProvider.cardColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            width: 110.sw,
            height: 50.sh,
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor:
                    WidgetStateProperty.all(themeProvider.primaryColor),
              ),
              onPressed: () async {
                if (selectedList.isNotEmpty) {
                  await paymentProvider.printBillFromReportsPage(
                    context,
                    selectedData: selectedList,
                  );
                } else {
                  if (paymentProvider.completeReportForPage != null) {
                    await paymentProvider.printAllBillFromReportsPage(
                      context,
                    );
                  }

                }
              },
              child: Text(
                "Print",
                style: kfMediumTitleR.copyWith(
                  color: themeProvider.cardColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Expanded _reportView(PaymentProvider pprovider) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    if (pprovider.completeReportForPage != null) {
      final CompleteReport reportData = pprovider.completeReportForPage!;
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(top: 20.sh, bottom: 20.sh),
          child: Container(
              width: MediaQuery.of(context).size.width * 0.5,
              color: themeProvider.shadowColor,
              child: ListView(
                children: [
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: ListView(
                        shrinkWrap: true,

                        children: [
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: titleSegment(title: checkboxList[0].title),
                            value: checkboxList[0].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              checkboxList[0].isSelected = value ?? false;
                              if (checkboxList[0].isSelected) {
                                setState(() {
                                  updateReportData(0, true, reportData);
                                });
                              } else {
                                setState(() {

                                  updateReportData(0, false, reportData);
                                });
                              }
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Gross Sales",
                            count: reportData.salesCount?.toString() ?? "0",
                            rate: formatMoney(
                                reportData.salesAmount?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Credit Sales",
                            count: reportData.creditSaleQuantity?.toString() ??
                                "0",
                            rate: formatMoney(
                                reportData.creditSaleAmount?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Sales Return",
                            count: reportData.salesReturnQuantity?.toString() ??
                                "0",
                            rate: formatMoney(
                                reportData.salesReturnAmount?.toString() ??
                                    "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          titleSegment(title: "Allowances"),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Discount",
                            count: reportData.discountCount?.toString() ?? "0",
                            rate: formatMoney(
                                reportData.discountTotal?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          twoSegmentRows(
                            title: "Net Sales",
                            count: formatMoney(
                                reportData.netSales?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Tips",
                            count: reportData.tipsQuantity?.toString() ?? "0",
                            rate: formatMoney(
                                reportData.tipsAmount?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Service Charge",
                            count: _toStringSafe(reportData.serviceCharge) ?? "0",
                            rate: formatMoney(
                                _toStringSafe(reportData.serviceCharge) ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Tax Collected",
                            count: reportData.taxCollected?.toString() ?? "0",
                            rate: formatMoney(
                                reportData.taxCollected?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Total Revenue",
                            count: reportData.totalRevenue?.toString() ?? "0",
                            rate: formatMoney(
                                reportData.totalRevenue?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: titleSegment(title: checkboxList[1].title),
                            value: checkboxList[1].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              setState(
                                () {
                                  checkboxList[1].isSelected = value ?? false;
                                  if (checkboxList[1].isSelected) {

                                    updateReportData(1, true, reportData);
                                  } else {

                                    updateReportData(1, false, reportData);
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Sales Excluding Tax",
                              count: reportData.salesExcludingTaxCount
                                      ?.toString() ??
                                  "0",
                              rate: formatMoney(
                                  reportData.salesExcludingTax?.toString() ??
                                      "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          twoSegmentRows(
                            title: "Tax 5%",
                            count: formatMoney(
                                reportData.tax5Perc?.toString() ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          twoSegmentRows(
                            title: "Average Net sales",
                            count: (reportData.salesCount == 0 ||
                                    reportData.salesCount == null)
                                ? "AED 0.00"
                                : formatMoney(((double.parse(
                                            reportData.netSales.toString(),) /
                                        double.parse(
                                            reportData.salesCount.toString(),))
                                    .toString()),),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          twoSegmentRows(
                            title: "Average Gross sales",
                            count: (reportData.salesCount == 0 ||
                                    reportData.salesCount == null)
                                ? "AED 0.00"
                                : formatMoney((double.parse(
                                            reportData.salesAmount.toString(),) /
                                        double.parse(
                                            reportData.salesCount.toString(),))
                                    .toString(),),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: Card(
                      color: themeProvider.primaryColor,
                      child: Padding(
                        padding: EdgeInsets.all(8.sw),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: titleSegment(title: checkboxList[2].title),
                              value: checkboxList[2].isSelected,
                              activeColor: themeProvider.highlightColor,
                              onChanged: (bool? value) {
                                setState(
                                  () {
                                    checkboxList[2].isSelected = value ?? false;
                                    if (checkboxList[2].isSelected) {

                                      updateReportData(2, true, reportData);
                                    } else {

                                      updateReportData(2, false, reportData);
                                    }
                                  },
                                );
                              },
                            ),
                            SizedBox(
                              height: 8.sh,
                            ),
                            if (reportData.discount != null &&
                                reportData.discount is List)
                              ...(reportData.discount as List).map((dynamic element) {
                                return Column(
                                  children: [
                                    threeSegmentRows(
                                      title: "${_toStringSafe(element?.discount) ?? "0"}%",
                                      count: _toStringSafe(element?.quantity) ?? "0",
                                      rate: formatMoney(_toStringSafe(element?.total) ?? "0"),
                                    ),
                                    SizedBox(
                                      height: 8.sh,
                                    ),
                                  ],
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                        padding: EdgeInsets.all(8.sw),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CheckboxListTile(
                                contentPadding: const EdgeInsets.all(0),
                                title:
                                    titleSegment(title: checkboxList[3].title),
                                value: checkboxList[3].isSelected,
                                activeColor: themeProvider.highlightColor,
                                onChanged: (bool? value) {
                                  setState(
                                    () {
                                      checkboxList[3].isSelected =
                                          value ?? false;
                                      if (checkboxList[3].isSelected) {

                                        updateReportData(3, true, reportData);
                                      } else {

                                        updateReportData(3, false, reportData);
                                      }
                                    },
                                  );
                                },
                              ),
                              SizedBox(
                                height: 8.sh,
                              ),

                              Column(
                                children: [
                                  threeSegmentRows(
                                    title: _toStringSafe(reportData.customer) ?? "",
                                    count: reportData.creditSaleQuantity
                                            ?.toString() ??
                                        "0",
                                    rate: formatMoney(reportData
                                            .creditSaleAmount
                                            ?.toString() ??
                                        "0",),
                                  ),
                                  SizedBox(
                                    height: 8.sh,
                                  ),
                                ],
                              ),

                            ],),),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: const EdgeInsets.all(0),
                            title: titleSegment(title: checkboxList[4].title),
                            value: checkboxList[4].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              setState(
                                () {
                                  checkboxList[4].isSelected = value ?? false;
                                  if (checkboxList[4].isSelected) {

                                    updateReportData(4, true, reportData);
                                  } else {

                                    updateReportData(4, false, reportData);
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Cash",
                            count: reportData.cashCount?.toString() ?? "0",
                            rate:
                                formatMoney(reportData.cash?.toString() ?? "0"),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Returned Cash",
                              count:
                                  reportData.returnedCashQuantity?.toString() ??
                                      "0",
                              rate: formatMoney(
                                  reportData.returnedCashAmount?.toString() ??
                                      "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Visa",
                              count: reportData.visaCount?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.visaAmount?.toString() ?? "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Master",
                              count: reportData.masterCount?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.masterAmount?.toString() ?? "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "AMEX",
                              count: reportData.amexCount?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.amexValue?.toString() ?? "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Union",
                              count: reportData.unionCount?.toString() ?? "0",
                              rate: formatMoney(
                                  _toStringSafe(reportData.unionAmount) ?? "0",),),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: const EdgeInsets.all(0),
                            title: titleSegment(title: checkboxList[5].title),
                            value: checkboxList[5].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              setState(
                                () {
                                  checkboxList[5].isSelected = value ?? false;
                                  if (checkboxList[5].isSelected) {

                                    updateReportData(5, true, reportData);
                                  } else {

                                    updateReportData(5, false, reportData);
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Damaged Void Items",
                              count: _toStringSafe(reportData.damage) ?? "0",
                              rate:
                                  formatMoney(_toStringSafe(reportData.damageAmount) ?? "0"),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Inventory Void Items",
                              count: reportData.inventory?.toString() ?? "0",
                              rate: formatMoney(
                                  _toStringSafe(reportData.inventoryAmount) ??
                                      "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: const EdgeInsets.all(0),
                            title: titleSegment(title: checkboxList[6].title),
                            value: checkboxList[6].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              setState(
                                () {
                                  checkboxList[6].isSelected = value ?? false;
                                  if (checkboxList[6].isSelected) {

                                    updateReportData(6, true, reportData);
                                  } else {

                                    updateReportData(6, false, reportData);
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Dine-In Orders",
                              count: reportData.dineIn?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.dineInAmount?.toString() ?? "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Take Away Orders",
                              count: reportData.takeAway?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.takeAwayAmount?.toString() ??
                                      "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                              title: "Delivery Orders",
                              count: reportData.delivery?.toString() ?? "0",
                              rate: formatMoney(
                                  reportData.deliveryAmount?.toString() ??
                                      "0",),),
                          SizedBox(
                            height: 8.sh,
                          ),
                          threeSegmentRows(
                            title: "Total Cancelled Orders",
                            count:
                                reportData.cancelledQuantity?.toString() ?? "0",
                            rate: formatMoney(
                                _toStringSafe(reportData.cancelledTotal) ?? "0",),
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: Card(
                      color: themeProvider.primaryColor,
                      child: Padding(
                        padding: EdgeInsets.all(8.sw),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: const EdgeInsets.all(0),
                              title: titleSegment(title: checkboxList[7].title),
                              value: checkboxList[7].isSelected,
                              activeColor: themeProvider.highlightColor,
                              onChanged: (bool? value) {
                                setState(
                                  () {
                                    checkboxList[7].isSelected = value ?? false;
                                    if (checkboxList[7].isSelected) {

                                      updateReportData(7, true, reportData);
                                    } else {

                                      updateReportData(7, false, reportData);
                                    }
                                  },
                                );
                              },
                            ),
                            if (reportData.topSelling != null &&
                                reportData.topSelling!.isNotEmpty)
                              ...reportData.topSelling!
                                  .map((TopSelling element) {
                                return Column(
                                  children: [
                                    threeSegmentRows(
                                        title: element.itemName ?? "",
                                        count:
                                            element.quantity?.toString() ?? "0",
                                        rate: formatMoney(
                                            element.amount?.toString() ?? "0",),),
                                    SizedBox(
                                      height: 8.sh,
                                    ),
                                  ],
                                );
                              }),
                            if (reportData.price == null ||
                                (reportData.price is String && (reportData.price as String).isEmpty))
                              Padding(
                                padding: EdgeInsets.all(8.sw),
                                child: Text(
                                  "No category data available",
                                  style: kfBodyTitleM.copyWith(
                                    color: themeProvider.secondaryHeaderColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: Card(
                      color: themeProvider.primaryColor,
                      child: Padding(
                        padding: EdgeInsets.all(8.sw),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CheckboxListTile(
                                contentPadding: const EdgeInsets.all(0),
                                title:
                                    titleSegment(title: checkboxList[8].title),
                                value: checkboxList[8].isSelected,
                                activeColor: themeProvider.highlightColor,
                                onChanged: (bool? value) {
                                  setState(
                                    () {
                                      checkboxList[8].isSelected =
                                          value ?? false;
                                      if (checkboxList[8].isSelected) {

                                        updateReportData(8, true, reportData);
                                      } else {

                                        updateReportData(8, false, reportData);
                                      }
                                    },
                                  );
                                },
                              ),
                              SizedBox(
                                height: 8.sh,
                              ),
                              if (reportData.topSelling != null)
                                ...reportData.topSelling!
                                    .map((TopSelling element) {
                                  return Column(
                                    children: [
                                      threeSegmentRows(
                                          title: element.itemName ?? "",
                                          count: element.quantity?.toString() ??
                                              "0",
                                          rate: formatMoney(
                                              element.amount?.toString() ??
                                                  "0",),),
                                      SizedBox(
                                        height: 8.sh,
                                      ),
                                    ],
                                  );
                                }),
                              Column(
                                children: [
                                  threeSegmentRows(
                                      title: "Total Items",
                                      count: reportData.totalQuantity
                                              ?.toString() ??
                                          "0",
                                      rate: formatMoney(
                                          reportData.totalAmount?.toString() ??
                                              "0",),),
                                  SizedBox(
                                    height: 8.sh,
                                  ),
                                ],
                              ),
                            ],),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10.sh,
                  ),
                  Card(
                    color: themeProvider.primaryColor,
                    child: Padding(
                      padding: EdgeInsets.all(8.sw),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: const EdgeInsets.all(0),
                            title: titleSegment(title: checkboxList[9].title),
                            value: checkboxList[9].isSelected,
                            activeColor: themeProvider.highlightColor,
                            onChanged: (bool? value) {
                              setState(
                                () {
                                  checkboxList[9].isSelected = value ?? false;
                                  if (checkboxList[9].isSelected) {

                                    updateReportData(9, true, reportData);
                                  } else {

                                    updateReportData(9, false, reportData);
                                  }
                                },
                              );
                            },
                          ),
                          SizedBox(
                            height: 8.sh,
                          ),
                          if (reportData.orderDineIn != null)
                            ...reportData.orderDineIn!.map(
                              (OrderDineIn element) {
                                return Column(
                                  children: [
                                    threeSegmentRows(
                                        title:
                                            "${(element.orderNo == null || _toStringSafe(element.orderNo)?.isEmpty == true || _toStringSafe(element.orderNo) == "null") ? "N/A" : _toStringSafe(element.orderNo) ?? "N/A"} - Table No: ${element.tableNo ?? ""}",
                                        count:
                                            element.noOfPersons?.toString() ??
                                                "0",
                                        rate: formatMoney(
                                            element.billAmount?.toString() ??
                                                "0",),),
                                    SizedBox(
                                      height: 8.sh,
                                    ),
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),),
        ),
      );
    } else {
      return Expanded(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: themeProvider.shadowColor,
        ),
      );
    }
  }

  Widget threeSegmentRows(
      {required String title,
      required String count,
      required String rate,
      bool toAdjust = false,}) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        toAdjust
            ? SizedBox(
                width: MediaQuery.of(context).size.width * 0.22,
                child: Padding(
                  padding: EdgeInsets.only(left: 8.sw),
                  child: Text(
                    title,
                    style: kfBodyTitleM.copyWith(
                        color: themeProvider.secondaryHeaderColor,),
                  ),
                ),
              )
            : SizedBox(
                width: MediaQuery.of(context).size.width * 0.25,
                child: Text(
                  title,
                  style: kfBodyTitleM.copyWith(
                      color: themeProvider.secondaryHeaderColor,),
                ),
              ),
        toAdjust
            ? SizedBox(
                width: MediaQuery.of(context).size.width * 0.032,
                child: Padding(
                  padding: EdgeInsets.only(left: 8.sw),
                  child: Text(
                    count,
                    style: kfBodyTitleM.copyWith(
                        color: themeProvider.secondaryHeaderColor,),
                  ),
                ),
              )
            : SizedBox(
                width: MediaQuery.of(context).size.width * 0.03,
                child: Text(
                  count,
                  style: kfBodyTitleM.copyWith(
                      color: themeProvider.secondaryHeaderColor,),
                ),),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.13,
          child: Text(
            rate,
            style: kfBodyTitleM.copyWith(
                color: themeProvider.secondaryHeaderColor,),
          ),
        ),
      ],
    );
  }

  Widget twoSegmentRows({required String title, required String count}) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.28,
          child: Text(
            title,
            style: kfBodyTitleM.copyWith(
                color: themeProvider.secondaryHeaderColor,),
          ),
        ),
        SizedBox(
            width: MediaQuery.of(context).size.width * 0.13,
            child: Text(
              count,
              style: kfBodyTitleM.copyWith(
                  color: themeProvider.secondaryHeaderColor,),
            ),),
      ],
    );
  }

  Widget titleSegment({required String title}) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Text(
      title,
      style: kfBodyTitleM.copyWith(color: themeProvider.secondaryHeaderColor),
    );
  }

  String? _toStringSafe(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
}

class CheckboxData {

  CheckboxData({required this.title, this.isSelected = false});
  String title;
  bool isSelected;
}
