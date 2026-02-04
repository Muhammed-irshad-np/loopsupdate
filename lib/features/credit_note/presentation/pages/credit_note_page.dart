
import 'dart:developer';

import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/credit_note/credit_note.dart' show CreditNoteProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentTabs;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CreditNoteScreen extends StatefulWidget {
  const CreditNoteScreen({super.key});

  @override
  State<CreditNoteScreen> createState() => _CreditNoteScreenState();
}

class _CreditNoteScreenState extends State<CreditNoteScreen> {
  TextEditingController searchController = TextEditingController();
  bool isLoading = false;
  TabController? tabController;
  int tabIndex = 0;

  @override
  void initState() {
    super.initState();
    if (context.mounted) {
      setControllerValues();
      sortOrders(isInitial: true);
    }
  }

  void setControllerValues() {
    final creditNoteProvider = context.read<CreditNoteProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final DateFormat dateFormat = DateFormat("dd-MM-yyyy");
      creditNoteProvider.startDate = DateTime.now();
      creditNoteProvider.startDateControllerForCreditNote.text =
          dateFormat.format(creditNoteProvider.startDate);
      creditNoteProvider.endDate = DateTime.now();
      creditNoteProvider.endDateControllerForCreditNote.text =
          dateFormat.format(creditNoteProvider.endDate);
      creditNoteProvider.toggleCreditNoteTab(tabIndex);
    });
  }

  Future<void> sortOrders({bool isInitial = false}) async {
    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);
    creditNoteProvider.selectedMode = creditNoteProvider.modes[0];
    if (isInitial) {
      creditNoteProvider.filteredOrders = [];
      creditNoteProvider.changeLoader(false, isInitial: isInitial);
      await creditNoteProvider.fetchCompletedOrders(context,
          isInitial: isInitial,);
      creditNoteProvider.setFalseForEveryOrder();
    }
  }

  Future<void> sortOrdersAfterReturn({bool isInitial = false}) async {
    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);
    creditNoteProvider.selectedMode = creditNoteProvider.modes[0];

    creditNoteProvider.filteredOrdersAfterReturn = [];
    creditNoteProvider.changeLoader(false, isInitial: isInitial);
    await creditNoteProvider.fetchCompletedOrdersForReturned(context,
        isInitial: isInitial,);
    creditNoteProvider.setFalseForEveryOrderAfterReturn();
  }

  @override
  Widget build(BuildContext context) {

    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    log("main builder working");
    return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Container(
          color: themeProvider.primaryColorDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Provider.of<CreditNoteProvider>(context, listen: true).onLoad ==
                      true
                  ? Container(
                      color: themeProvider.shadowColor,
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                                padding: EdgeInsets.only(top: 0.sh),

                                child: SpinKitDualRing(
                                  color: themeProvider.secondaryHeaderColor,
                                  size: 50,
                                ),),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              context
                                  .watch<CreditNoteProvider>()
                                  .loaderMessageOnCreditScreen,
                              style: kfDisplayTitleSB.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _categoriesAndPlaceOrderSection(),
            ],
          ),
        ),);
  }

  Widget _categoriesAndPlaceOrderSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);
    final List<Orders> completedOrders = creditNoteProvider.filteredOrders.isNotEmpty
        ? creditNoteProvider.filteredOrders
        : creditNoteProvider.completedOrders;
    final List<Orders> completedReturnOrders =
        creditNoteProvider.filteredOrdersAfterReturn.isNotEmpty
            ? creditNoteProvider.filteredOrdersAfterReturn
            : creditNoteProvider.completedOrdersAfterReturn;
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width:

                765.sw,

            color: themeProvider.shadowColor,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                DefaultTabController(
                  length: creditNoteProvider.creditNoteTabs.length,
                  initialIndex: tabIndex,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            top: 20.sh, left: 28.sw, right: 28.sw,),
                        child: Row(
                          children: [
                            Container(

                              height: 60.sh,
                              decoration: BoxDecoration(
                                color: themeProvider.primaryColor,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: TabBar(
                                padding: const EdgeInsets.all(2),
                                controller: tabController,
                                isScrollable: true,
                                unselectedLabelColor:
                                    themeProvider.scaffoldBackgroundColor,
                                labelColor: themeProvider.primaryColor,
                                indicatorSize: TabBarIndicatorSize.label,
                                indicator: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    gradient: LinearGradient(
                                      begin: const FractionalOffset(0, 0),
                                      end: const FractionalOffset(3, 0),
                                      colors: [
                                        themeProvider.secondaryHeaderColor,
                                        themeProvider.primaryColorLight,
                                      ],
                                    ),),
                                labelPadding: EdgeInsets.zero,
                                tabs: creditNoteProvider.creditNoteTabs
                                    .map<Widget>((PaymentTabs e) => _buildTab(e))
                                    .toList(),
                                onTap: (index) async {
                                  tabIndex = index;
                                  creditNoteProvider.toggleCreditNoteTab(index);

                                  if (index == 0) {
                                    await sortOrders(isInitial: true);
                                  }
                                  if (index == 1) {
                                    creditNoteProvider.changeLoader(true);
                                    await sortOrdersAfterReturn(
                                        isInitial: true,);
                                    creditNoteProvider.changeLoader(false);
                                  }

                                },
                              ),
                            ),
                            const Spacer(),
                            _searchSection(),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: 8.sh,
                            left: 28.sw,
                            right: 28.sw,
                            bottom: 25.sw,),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.14,
                              child: TextFormField(
                                  controller: creditNoteProvider
                                      .startDateControllerForCreditNote,
                                  style: TextStyle(
                                      color: themeProvider.secondaryHeaderColor,
                                      fontSize: 18.sf,),
                                  decoration: InputDecoration(
                                      icon: Icon(
                                        Icons.calendar_today,
                                        color:
                                            themeProvider.secondaryHeaderColor,
                                      ), //icon of text field
                                      labelText: "Start Date",
                                      labelStyle: kfSmallTitleSB.copyWith(
                                          color: themeProvider
                                              .secondaryHeaderColor,),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                            color: themeProvider
                                                .secondaryHeaderColor,),
                                      ),
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                            color: themeProvider
                                                .secondaryHeaderColor,),
                                      ),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical:
                                                  0,),), //label text of field

                                  readOnly:
                                      true, // when true user cannot edit text
                                  onTap: () => creditNoteProvider
                                      .selectStartDate(context,
                                          fromPayment: true,),),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.14,
                                child: TextFormField(
                                    controller: creditNoteProvider
                                        .endDateControllerForCreditNote,
                                    style: TextStyle(
                                        color:
                                            themeProvider.secondaryHeaderColor,
                                        fontSize: 18.sf,),
                                    decoration: InputDecoration(
                                        icon: Icon(
                                          Icons.calendar_today,
                                          color: themeProvider
                                              .secondaryHeaderColor,
                                        ), //icon of text field
                                        labelText: "End Date",
                                        labelStyle: kfSmallTitleSB.copyWith(
                                            color: themeProvider
                                                .secondaryHeaderColor,),
                                        enabledBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(
                                              color: themeProvider
                                                  .secondaryHeaderColor,),
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(
                                              color: themeProvider
                                                  .secondaryHeaderColor,),
                                        ),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical:
                                                    0,),), //label text of field

                                    readOnly:
                                        true, // when true user cannot edit text
                                    onTap: () => creditNoteProvider
                                        .selectEndDate(context,
                                            fromPayment: true,),),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: SizedBox(
                                width: 110.sw,
                                height: 45.sh,
                                child: ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(
                                        themeProvider.primaryColor,),
                                  ),
                                  onPressed: () async {
                                    if (tabIndex == 0) {
                                      await creditNoteProvider
                                          .fetchCompletedOrders(context,
                                              start:
                                                  creditNoteProvider.startDate,
                                              end: creditNoteProvider.endDate,);
                                    } else if (tabIndex == 1) {
                                      await creditNoteProvider
                                          .fetchCompletedOrdersForReturned(
                                              context,
                                              start:
                                                  creditNoteProvider.startDate,
                                              end: creditNoteProvider.endDate,);
                                    }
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
                      ),
                      SizedBox(
                          height:

                              600.sh,
                          child: Container(

                              padding:
                                  EdgeInsets.only(right: 24.sw, top: 20.sh),
                              child: GridView.builder(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    childAspectRatio: 1.1,
                                  ),
                                  itemCount: tabIndex == 0
                                      ? completedOrders.length
                                      : completedReturnOrders.length,
                                  itemBuilder: ((context, i) {
                                    log("gridview building..................................");
                                    return Padding(
                                      padding: EdgeInsets.only(
                                          top: 7, left: 28.sh, right: 0,),
                                      child: creditNoteContainer(
                                          context,
                                          0,
                                          i,
                                          tabIndex == 0
                                              ? completedOrders
                                              : completedReturnOrders,
                                          isCompleted: true,),
                                    );
                                  }),),),),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(0),
            height:

                782.sh,
            width:

                355.sw,
            color: themeProvider.scaffoldBackgroundColor,
            child: Column(
              children: [
                creditNoteProvider.finalOrder != null
                    ? SizedBox(
                        height: 600.sh,
                        child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: creditNoteProvider
                                    .finalOrder!.salesInvoiceLines?.length ??
                                0,
                            itemBuilder: (BuildContext context, int index) {
                              final OrderLine currentLine = creditNoteProvider
                                  .finalOrder!.salesInvoiceLines![index];
                              return Container(
                                  color: themeProvider.primaryColor,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.sw, vertical: 12.sh,),
                                  margin: EdgeInsets.only(bottom: 8.sh),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              width: 200.sw,
                                              child: Padding(
                                                padding:
                                                    EdgeInsets.only(top: 4.sh),
                                                child: Text(
                                                  currentLine.productName ?? "",
                                                  style: kfDisplayTitleM.copyWith(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(top: 4.sh),
                                              child: Text(
                                                generateDoublePrecised(
                                                        double.tryParse(currentLine
                                                                .amount
                                                                .toString(),) ??
                                                            0.0,
                                                        decimalPoints,)
                                                    .toString(),
                                                style: kfSmallTitleSB.copyWith(
                                                    color: themeProvider
                                                        .cardColor,),
                                              ),
                                            ),
                                            if (tabIndex == 1) ...[
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(top: 4.sh),
                                                child: Text(
                                                  "Quantity: ${double.parse(currentLine.qty!.toString())} ",
                                                  style:
                                                      kfSmallTitleSB.copyWith(
                                                          color: themeProvider
                                                              .cardColor,),
                                                ),
                                              ),
                                            ],
                                            if (tabIndex == 0) ...[
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(top: 4.sh),
                                                child: Text(
                                                  "Original quantity: ${double.tryParse(currentLine.qty?.toString() ?? '0')?.toStringAsFixed(1) ?? '0.0'} ",
                                                  style:
                                                      kfSmallTitleSB.copyWith(
                                                          color: themeProvider
                                                              .cardColor,),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    EdgeInsets.only(top: 4.sh),
                                                child: Text(
                                                  "Returnable quantity: ${double.tryParse(currentLine.qty ?? '0.0')?.toStringAsFixed(1) ?? '0.0'} ",
                                                  style:
                                                      kfSmallTitleSB.copyWith(
                                                          color: themeProvider
                                                              .cardColor,),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (tabIndex == 0) ...[
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    if (double.parse(currentLine
                                                            .displayRemaining!,) !=
                                                        0.0) ...[
                                                      GestureDetector(
                                                        onTap: () {
                                                          double qty = double
                                                              .parse(currentLine
                                                                      .displayRemaining ??
                                                                  '0',);
                                                          if (qty != 0.0) {
                                                            qty = qty - 1.0;
                                                          }
                                                          currentLine
                                                                  .displayRemaining =
                                                              qty
                                                                  .round()
                                                                  .toString();

                                                          setState(() {});
                                                        },
                                                        behavior:
                                                            HitTestBehavior
                                                                .translucent,
                                                        child: Container(
                                                            color: themeProvider
                                                                .secondaryHeaderColor
                                                                .withValues(
                                                                    alpha: 0.15,),
                                                            child: Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal: 4
                                                                            .sw,
                                                                        vertical: 4
                                                                            .sh,),
                                                                child:
                                                                    SvgPicture
                                                                        .asset(
                                                                  'assets/svg/subtract-small.svg',
                                                                  width: 16.sw,
                                                                  height: 16.sh,
                                                                ),),),
                                                      ),
                                                    ],
                                                    Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal:
                                                                  12.sw,),
                                                      child: Text(
                                                          double.parse(currentLine
                                                                      .displayRemaining ??
                                                                  '0',)
                                                              .round()
                                                              .toString(),
                                                          style: kfDisplayTitleSB
                                                              .copyWith(
                                                                  color: themeProvider
                                                                      .secondaryHeaderColor,),),
                                                    ),
                                                    if (double.tryParse(currentLine
                                                            .displayRemaining!,) !=
                                                        double.tryParse(
                                                            currentLine.qty ??
                                                                '1',)) ...[
                                                      GestureDetector(
                                                        onTap: () {
                                                          double qty = double
                                                              .parse(currentLine
                                                                      .displayRemaining ??
                                                                  '1',);
                                                          qty += 1;
                                                          currentLine
                                                                  .displayRemaining =
                                                              qty
                                                                  .round()
                                                                  .toString();

                                                          setState(() {});
                                                        },
                                                        behavior:
                                                            HitTestBehavior
                                                                .opaque,
                                                        child: Container(
                                                          color: themeProvider
                                                              .secondaryHeaderColor
                                                              .withValues(
                                                                  alpha: 0.15,),
                                                          child: Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          4.sw,
                                                                      vertical:
                                                                          4.sh,),
                                                              child: SvgPicture
                                                                  .asset(
                                                                'assets/svg/add-small.svg',
                                                                width: 16.sw,
                                                                height: 16.sw,
                                                              ),),
                                                        ),
                                                      ),
                                                    ],
                                                  ],),
                                            ],
                                          ),
                                        ],
                                      ],),);
                            },),
                      )
                    : SizedBox(height: 700.sh),
                Divider(
                  color: themeProvider.primaryColorDark,
                  height: 0,
                ),
                SizedBox(height: 10.sh),
                if (tabIndex != 1) ...[
                  creditNoteProvider.finalOrder != null
                      ? creditNoteProvider
                              .finalOrder!.salesInvoiceLines!.isNotEmpty
                          ? _paymentModes()
                          : const SizedBox()
                      : const SizedBox(),
                ],
                SizedBox(height: 20.sh),
                creditNoteProvider.finalOrder != null
                    ? creditNoteProvider
                            .finalOrder!.salesInvoiceLines!.isNotEmpty
                        ? _returnButton()
                        : const SizedBox()
                    : const SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(PaymentTabs e) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
      width: 210.sw,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
      ),
      constraints: BoxConstraints(
        minWidth: 100.sw,
        maxWidth: 120.sw,
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 20.sw, right: 20.sw),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              e.status.toString(),
              textAlign: TextAlign.center,
              style: kLargeTitleSB.copyWith(
                fontSize: fsize18,
                color: e.isTapped
                    ? themeProvider.colorScheme.surface
                    : themeProvider.scaffoldBackgroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchSection() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);

    return Padding(
        padding: EdgeInsets.only(top: 12.sw, left: 16.sw),
        child: SizedBox(
            width: 250.sw,
            height: 90.sh,
            child: kTextInputField(
              controller: searchController,
              cursorColour: themeProvider.secondaryHeaderColor,
              capitalization: TextCapitalization.none,
              decoration: InputDecoration(
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      width: 1, color: themeProvider.secondaryHeaderColor,),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      width: 1, color: themeProvider.secondaryHeaderColor,),
                ),
                hintText: 'Search by Order Number...',
                hintStyle:
                    kfSmallTitleR.copyWith(color: themeProvider.cardColor),
              ),
              onChanged: (val) {
                creditNoteProvider.changed(
                    query: val, context: context, index: tabIndex,);
                setState(() {});
              },
              fillColor: themeProvider.scaffoldBackgroundColor,
              enabledColor: themeProvider.primaryColor,
              titleStyle: kfBodyTitleM.copyWith(color: themeProvider.cardColor),
            ),),);
  }

  Widget creditNoteContainer(
    BuildContext context,
    int index,
    int i,
    List<Orders> completedOrders, {
    bool isCompleted = false,
    List<Orders>? dineIn,
    List<Orders>? takeAway,
    List<Orders>? delivery,
  }) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return completedOrders.isEmpty
        ? const SizedBox()
        : Padding(
            padding: EdgeInsets.only(right: 5.sw),
            child: GestureDetector(
              onTap: () async {
                tabIndex == 1
                    ? context
                        .read<CreditNoteProvider>()
                        .setFalseForEveryOrderAfterReturn()
                    : context
                        .read<CreditNoteProvider>()
                        .setFalseForEveryOrder();

                if (tabIndex == 1) {
                  completedOrders[i].selectedOrderfterReturn =
                      completedOrders[i].selectedOrderfterReturn;
                } else {
                  completedOrders[i].selectedOrderCredit =
                      !completedOrders[i].selectedOrderCredit;
                }
                if (tabIndex == 1) {
                  if (completedOrders[i].selectedOrderfterReturn == true) {
                    await context
                        .read<CreditNoteProvider>()
                        .fetchLines(completedOrders[i], context, index: 1);
                  }
                } else {
                  if (completedOrders[i].selectedOrderCredit == true) {
                    await context
                        .read<CreditNoteProvider>()
                        .fetchLines(completedOrders[i], context);
                  }
                }

              },
              child: SizedBox(
                height: 150.sh,
                child: Container(
                  decoration: BoxDecoration(
                    color: completedOrders[i].selectedOrderCredit ||
                            completedOrders[i].selectedOrderfterReturn
                        ? themeProvider.secondaryHeaderColor
                        : themeProvider.primaryColor,
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(7),
                        topRight: Radius.circular(7),),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 12.sw, top: 12.sw),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (tabIndex == 1) ...[
                                    completedOrders[i].creditNoteNo != null
                                        ? Text(
                                            "#${completedOrders[i].creditNoteNo.toString()}",
                                            style: kfSmallerTitleLight.copyWith(
                                              fontSize: 16.sw,
                                              fontWeight: FontWeight.w700,
                                              color: completedOrders[i]
                                                          .selectedOrderCredit ||
                                                      completedOrders[i]
                                                          .selectedOrderfterReturn
                                                  ? themeProvider.primaryColor
                                                  : themeProvider
                                                      .scaffoldBackgroundColor,
                                            ),
                                          )
                                        : const SizedBox(),
                                  ],
                                  if (completedOrders[i].invoiceNo != null) ...[
                                    Text(
                                      "#${completedOrders[i].invoiceNo}",
                                      style: kfSmallerTitleLight.copyWith(
                                        fontSize: tabIndex == 1 ? 14.sw : 16.sw,
                                        fontWeight: FontWeight.w700,
                                        color: completedOrders[i]
                                                    .selectedOrderCredit ||
                                                completedOrders[i]
                                                    .selectedOrderfterReturn
                                            ? themeProvider.primaryColor
                                            : themeProvider
                                                .scaffoldBackgroundColor,
                                      ),
                                    ),
                                  ],
                                  completedOrders[i].postVerifiedDate == null
                                      ? const SizedBox()
                                      : Padding(
                                          padding: EdgeInsets.only(
                                            top: 5.sw,
                                          ),
                                          child: Text(
                                            tabIndex == 1
                                                ? completedOrders[i]
                                                                .postVerifiedDate !=
                                                            null &&
                                                        completedOrders[i]
                                                                .postVerifiedDate !=
                                                            ""
                                                    ? DateFormat(
                                                            'dd/MM/yyyy hh:mm a',)
                                                        .format(DateTime.parse(
                                                            completedOrders[i]
                                                                .postVerifiedDate
                                                                .toString(),),)
                                                    : ""
                                                : "${completedOrders[i].invoiceDate != null ? DateFormat('dd/MM/yyyy').format(DateTime.parse(completedOrders[i].invoiceDate.toString())) : ""} ${completedOrders[i].orderTime}",
                                            style: kfSmallerTitleLight.copyWith(
                                              color: completedOrders[i]
                                                          .selectedOrderCredit ||
                                                      completedOrders[i]
                                                          .selectedOrderfterReturn
                                                  ? themeProvider.primaryColor
                                                  : themeProvider
                                                      .scaffoldBackgroundColor,
                                            ),
                                          ),
                                        ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.sh),
                      Divider(
                        color: completedOrders[i].selectedOrderCredit ||
                                completedOrders[i].selectedOrderfterReturn
                            ? themeProvider.primaryColor
                            : themeProvider.scaffoldBackgroundColor,
                        height: 0,
                      ),
                      SizedBox(height: 5.sh),
                      if (completedOrders[i].customerName != "" &&
                          completedOrders[i].customerName != null)
                        Padding(
                          padding: EdgeInsets.only(left: 12.sw, top: 0.sh),
                          child: Text(
                              completedOrders[i].customerName.toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: kfDisplayTitleMedium.copyWith(
                                  color: completedOrders[i]
                                              .selectedOrderCredit ||
                                          completedOrders[i]
                                              .selectedOrderfterReturn
                                      ? themeProvider.primaryColor
                                      : themeProvider.scaffoldBackgroundColor,),),
                        ),
                      Visibility(
                        visible: completedOrders[i].invoiceTypeId == "10",
                        child: Padding(
                          padding: EdgeInsets.only(left: 12.sw, top: 8.sw),
                          child: Text(
                              "${completedOrders[i].pOsSale?.paxCount.toString() ?? ""}P/Table ${completedOrders[i].tableNo.toString()}",
                              style: kfSmallTitleSB.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: completedOrders[i]
                                              .selectedOrderCredit ||
                                          completedOrders[i]
                                              .selectedOrderfterReturn
                                      ? themeProvider.primaryColor
                                      : themeProvider.scaffoldBackgroundColor,),),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            left: 12.sw,
                            top: 8.sw,
                            bottom: isCompleted ? 0 : 12.sw,),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: 'Total : ',
                            style: kfDisplayTitleM.copyWith(
                                color: completedOrders[i].selectedOrderCredit ||
                                        completedOrders[i]
                                            .selectedOrderfterReturn
                                    ? themeProvider.primaryColor
                                    : themeProvider.scaffoldBackgroundColor,),
                            children: <TextSpan>[
                              TextSpan(
                                text: formatMoney(
                                    completedOrders[i].netAmount,),
                                style: kfDisplayTitleM.copyWith(
                                    color: completedOrders[i]
                                                .selectedOrderCredit ||
                                            completedOrders[i]
                                                .selectedOrderfterReturn
                                        ? themeProvider.primaryColor
                                        : themeProvider
                                            .scaffoldBackgroundColor,),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Visibility(
                        visible: tabIndex == 1,
                        child: Padding(
                          padding: EdgeInsets.only(left: 12.sw, top: 8.sw),
                          child: Text(
                              completedOrders[i].returnMode == "1"
                                  ? "Mode: Cash"
                                  : "Mode: Adjustment",
                              style: kfSmallTitleSB.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: completedOrders[i]
                                              .selectedOrderCredit ||
                                          completedOrders[i]
                                              .selectedOrderfterReturn
                                      ? themeProvider.primaryColor
                                      : themeProvider.scaffoldBackgroundColor,),),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
  }

  Widget _returnButton() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);
    return Padding(
        padding: EdgeInsets.only(left: 20.sw, right: 16.sw),
        child: SizedBox(
          height: 44.sh,

          child: ElevatedButton(
              style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      themeProvider.secondaryHeaderColor,),),
              onPressed: () async {
                final bool existed = creditNoteProvider.finalOrder!.salesInvoiceLines!
                    .every((element) =>
                        double.parse(element.displayRemaining ?? "0") == 0.0,);
                final bool isAlreadyCredited = creditNoteProvider
                    .finalOrder!.salesInvoiceLines!
                    .any((element) =>
                        element.creditnoteAmount != null &&
                        element.creditnoteAmount! > 0,);
                if (existed && tabIndex == 0) {
                  SnackbarService.rawSnackbar(
                      backgroundColor: Colors.red,
                      message: 'No items to return',
                      duration: const Duration(seconds: 2),
                      );
                  return;
                }
                if (isAlreadyCredited && tabIndex == 0) {
                  SnackbarService.rawSnackbar(
                      backgroundColor: Colors.red,
                      message:
                          'Invoice is already credited please contact backoffice',
                      duration: const Duration(seconds: 2),
                      );
                  return;
                }
                final TextEditingController notesController = TextEditingController();
                await showCupertinoDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext cxt) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                            dialogTheme: const DialogThemeData(backgroundColor: Colors.orange),),
                        child: CupertinoAlertDialog(
                            title: const Text("Note!"),
                            content: Material(
                              color: themeProvider.shadowColor,
                              child: Column(
                                children: [
                                  const Text("Do you want to continue?"),
                                  if (tabIndex == 0) ...[
                                    TextField(
                                      controller: notesController,
                                      cursorColor:
                                          themeProvider.secondaryHeaderColor,
                                      decoration: InputDecoration(
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                          focusedBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                          hintText: 'Enter note',),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            actions: [
                              CupertinoDialogAction(
                                  child: const Text("YES"),
                                  onPressed: () async {
                                    if (tabIndex == 0) {
                                      if (notesController.text.isNotEmpty) {
                                        Navigator.of(context).pop();
                                        await creditNoteProvider
                                            .onReturnPressed(
                                                context,
                                                creditNoteProvider
                                                            .selectedMode ==
                                                        "Cash"
                                                    ? "1"
                                                    : "0",
                                                notes: notesController.text,);
                                      } else {
                                        SnackbarService.rawSnackbar(
                                            backgroundColor: Colors.red,
                                            message: 'Enter notes',
                                            duration:
                                                const Duration(seconds: 2),
                                            );
                                      }
                                    } else {
                                      Navigator.of(context).pop();
                                      await creditNoteProvider
                                          .onReturnedOrderPrint(context);
                                    }
                                  },),
                              CupertinoDialogAction(
                                  child: const Text("NO"),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },),
                            ],),
                      );
                    },);
              },
              child: Text(
                tabIndex == 1 ? "Print " : "Return Invoice",
                style: kfDisplayTitleSB,
              ),),
        ),);
  }

  Widget _paymentModes() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final creditNoteProvider =
        Provider.of<CreditNoteProvider>(context, listen: false);
    return Padding(
      padding: EdgeInsets.only(left: 28.sw),
      child: Row(children: [
        Text(
          "Payment Modes",
          style: kfDisplayTitleM.copyWith(
              color: context
                  .read<ThemeProvider>()
                  .currentTheme
                  .secondaryHeaderColor,),
        ),
        Padding(
          padding: EdgeInsets.only(left: 12.sw),
          child: Container(
              height: 50.sh,
              width: 170.sw,
              padding: EdgeInsets.symmetric(vertical: 5.sh, horizontal: 5.sw),
              decoration: BoxDecoration(
                  border: Border.all(color: themeProvider.primaryColor),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(3.5),
                  ),
                  color: themeProvider.scaffoldBackgroundColor,

                  ),
              child: DropdownButtonHideUnderline(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    canvasColor: themeProvider.scaffoldBackgroundColor,
                  ),
                  child: DropdownButton<String>(
                    value: creditNoteProvider.selectedMode,
                    hint: const Text('Select Mode'),
                    onChanged: (newVal) async {
                      setState(() {
                        creditNoteProvider.selectedMode = newVal!;
                      });
                    },
                    icon: SizedBox(
                        width: 12.sw,
                        height: 12.sh,
                        child:
                            SvgPicture.asset('assets/svg/dropdown-icon.svg'),),
                    items: creditNoteProvider.modes
                        .map<DropdownMenuItem<String>>((data) {
                      return DropdownMenuItem(
                          value: data as String?,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                data,
                                style: kfDisplayTitleM.copyWith(
                                    color: themeProvider.cardColor,),
                              ),
                            ],
                          ),);
                    }).toList(),
                  ),
                ),
              ),),
        ),
      ],),
    );
  }
}
