import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/payments/payments.dart' show PaymentTabs;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/payments/payments.dart' show PmtOrders, paymentOrder;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with TickerProviderStateMixin {
  TabController? tabController;
  int tabIndex = 0;
  TextEditingController searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setInitialIndexTapped();
      fetchPaymentOrders(); // Moved from build method to avoid setState during build
    });
  }

  void setInitialIndexTapped() {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    paymentProvider.togglePMTTab(0);
    paymentProvider.filteredRefreshorders = [];
    paymentProvider.filteredCompletedPayments = [];
    paymentProvider.filteredCancelledPayments = [];
    paymentProvider.filteredCreditSalePayments = [];
    setControllerValues();
  }

  void setControllerValues() {
    final paymentProvider = context.read<PaymentProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final DateFormat dateFormat = DateFormat("dd-MM-yyyy");
      paymentProvider.startDate = DateTime.now();
      paymentProvider.startDateControllerForPayment.text =
          dateFormat.format(paymentProvider.startDate);
      paymentProvider.endDate = DateTime.now();
      paymentProvider.endDateControllerForPayment.text =
          dateFormat.format(paymentProvider.endDate);
      paymentProvider.startDateForPayment = DateTime.now();
      paymentProvider.endDateForPayment = DateTime.now();
      paymentProvider.completeReportForPage = null;
    });
  }

  Future<dynamic> fetchPaymentOrders() async {
    return Provider.of<PaymentProvider>(context, listen: false)
        .refreshOrders();
  }

  Future<dynamic> fetchCompletedOrders() async {
    Provider.of<UserProvider>(context, listen: false);
    return Provider.of<PaymentProvider>(context, listen: false)
        .fetchCompletedPaymentsFromServer(context,
            filterValue: "pos-completed",);
  }

  Future<dynamic> fetchCancelledOrders() async {
    Provider.of<UserProvider>(context, listen: false);

    return Provider.of<PaymentProvider>(context, listen: false)
        .fetchCompletedPaymentsFromServer(context,
            filterValue: "pos-cancelled",);
  }

  Future<dynamic> fetchCreditSaleOrders() async {
    Provider.of<UserProvider>(context, listen: false);

    return Provider.of<PaymentProvider>(context, listen: false)
        .fetchCompletedPaymentsFromServer(context,
            filterValue: "pos-creditsale",);
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(

        width: MediaQuery.of(context).size.width,
        color: themeProvider.primaryColorDark,
        child: Consumer<PaymentProvider>(
          builder: (context, data, child) {
            return data.isReportApiLoading == true
                ? Padding(
                    padding: EdgeInsets.only(top: 300.sh),

                    child: SpinKitDualRing(
                      color: themeProvider.secondaryHeaderColor,
                      size: 50,
                    ),)
                : DefaultTabController(
                    length: data.paymentTabs.length,
                    initialIndex: 0,
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                  top: 28.sh, left: 28.sw, right: 28.sw,),
                              child: Row(
                                children: [
                                  Container(

                                    height: 70.sh,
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
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          gradient: LinearGradient(
                                            begin: const FractionalOffset(0, 0),
                                            end: const FractionalOffset(3, 0),
                                            colors: [
                                              themeProvider
                                                  .secondaryHeaderColor,
                                              themeProvider.primaryColorLight,
                                            ],
                                          ),),
                                      labelPadding: EdgeInsets.zero,
                                      tabs: data.paymentTabs
                                          .map((e) => PaymentTab(paymentTab: e))
                                          .toList(),
                                      onTap: (index) async {
                                        tabIndex = index;
                                        context
                                            .read<PaymentProvider>()
                                            .togglePMTTab(index);

                                        if (index == 1) {
                                          await fetchCompletedOrders();
                                        }
                                        if (index == 2) {

                                          await fetchCreditSaleOrders();
                                        }
                                        if (index == 3) {
                                          await fetchCancelledOrders();
                                        }
                                        setState(() {});
                                      },
                                    ),
                                  ),
                                  const Spacer(),
                                  SizedBox(
                                      width: MediaQuery.of(context)
                                                  .size
                                                  .shortestSide >
                                              600
                                          ? 300.sw
                                          : 240.sw,

                                      child: kTextInputField(
                                        controller: searchController,
                                        cursorColour:
                                            themeProvider.secondaryHeaderColor,
                                        capitalization: TextCapitalization.none,
                                        onChanged: (val) {
                                          data.onOrderSearch(val, tabIndex);
                                        },
                                        fillColor:
                                            themeProvider.scaffoldBackgroundColor,
                                        enabledColor:
                                            themeProvider.primaryColor,

                                        titleStyle: kfSmallTitleR.copyWith(
                                            color: themeProvider.cardColor,),
                                        prefix: Padding(
                                          padding: EdgeInsets.only(left: 10.sw),
                                          child: Icon(
                                            Icons.search,
                                            color: themeProvider
                                                .secondaryHeaderColor,
                                            size: 20,
                                          ),
                                        ),
                                        decoration: InputDecoration(
                                          enabledBorder: UnderlineInputBorder(

                                            borderSide: BorderSide(
                                                width: 1,
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                          hintText:
                                              'Search by Order No and Table No ...',
                                          hintStyle: kfSmallTitleR.copyWith(
                                              color: themeProvider.cardColor,),
                                          focusedBorder: UnderlineInputBorder(

                                            borderSide: BorderSide(
                                                width: 1,
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                        ),

                                        isDense: true,
                                      ),),
                                ],
                              ),
                            ),
                            if (tabIndex != 0) ...[
                              Padding(
                                padding: EdgeInsets.only(
                                    top: 28.sh,
                                    left: 28.sw,
                                    right: 28.sw,
                                    bottom: 25.sw,),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.15,
                                      child: TextFormField(
                                          controller: paymentProvider
                                              .startDateControllerForPayment,
                                          style: TextStyle(
                                              color: themeProvider
                                                  .secondaryHeaderColor,
                                              fontSize: 18.sf,),
                                          decoration: InputDecoration(
                                              icon: Icon(
                                                Icons.calendar_today,
                                                color: themeProvider
                                                    .secondaryHeaderColor,
                                              ), //icon of text field
                                              labelText: "Start Date",
                                              labelStyle:
                                                  kfSmallTitleSB.copyWith(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,),
                                              enabledBorder:
                                                  UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: themeProvider
                                                        .secondaryHeaderColor,),
                                              ),
                                              focusedBorder:
                                                  UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: themeProvider
                                                        .secondaryHeaderColor,),
                                              ),
                                              isDense: true,
                                              contentPadding: const EdgeInsets
                                                  .symmetric(
                                                  vertical:
                                                      0,),), //label text of field

                                          readOnly:
                                              true, // when true user cannot edit text
                                          onTap: () => context
                                              .read<PaymentProvider>()
                                              .selectStartDate(context,
                                                  fromPayment: true,),),
                                    ),
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(left: 20.0),
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.15,
                                        child: TextFormField(
                                            controller: paymentProvider
                                                .endDateControllerForPayment,
                                            style: TextStyle(
                                                color: themeProvider
                                                    .secondaryHeaderColor,
                                                fontSize: 18.sf,),
                                            decoration: InputDecoration(
                                                icon: Icon(
                                                  Icons.calendar_today,
                                                  color: themeProvider
                                                      .secondaryHeaderColor,
                                                ), //icon of text field
                                                labelText: "End Date",
                                                labelStyle:
                                                    kfSmallTitleSB.copyWith(
                                                        color: themeProvider
                                                            .secondaryHeaderColor,),
                                                enabledBorder:
                                                    UnderlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,),
                                                ),
                                                focusedBorder:
                                                    UnderlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,),
                                                ),
                                                isDense: true,
                                                contentPadding: const EdgeInsets
                                                    .symmetric(
                                                    vertical:
                                                        0,),), //label text of field

                                            readOnly:
                                                true, // when true user cannot edit text
                                            onTap: () => context
                                                .read<PaymentProvider>()
                                                .selectEndDate(context,
                                                    fromPayment: true,),),
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(left: 20.0),
                                      child: SizedBox(
                                        width: 110.sw,
                                        height: 45.sh,
                                        child: ElevatedButton(
                                          style: ButtonStyle(
                                            backgroundColor:
                                                WidgetStateProperty.all(
                                                    themeProvider.primaryColor,),
                                          ),
                                          onPressed: () async {
                                            context.read<UserProvider>();
                                            if (tabIndex == 1) {
                                              await context
                                                  .read<PaymentProvider>()
                                                  .fetchCompletedPaymentsFromServer(
                                                      context,
                                                      startDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .startDateForPayment,),
                                                      endDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .endDateForPayment,),
                                                      filterValue:
                                                          "pos-completed",);
                                            } else if (tabIndex == 2) {
                                              await context
                                                  .read<PaymentProvider>()
                                                  .fetchCompletedPaymentsFromServer(
                                                      context,
                                                      startDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .startDateForPayment,),
                                                      endDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .endDateForPayment,),
                                                      filterValue:
                                                          "pos-creditsale",);
                                            } else if (tabIndex == 3) {
                                              await context
                                                  .read<PaymentProvider>()
                                                  .fetchCompletedPaymentsFromServer(
                                                      context,
                                                      startDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .startDateForPayment,),
                                                      endDate: DateFormat(
                                                              'yyyy-MM-dd',)
                                                          .format(paymentProvider
                                                              .endDateForPayment,),
                                                      filterValue:
                                                          "pos-cancelled",);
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
                            ],
                            if (tabIndex == 0) ...[
                              Container(
                                  width: MediaQuery.of(context).size.width,
                                  height:
                                      MediaQuery.of(context).size.height * .85,
                                  color: themeProvider.primaryColorDark,
                                  child: PmtOrders(
                                    dineIn: paymentProvider.dineIn,
                                    delivery: paymentProvider.delivery,
                                    takeAway: paymentProvider.takeAway,
                                  ),),
                            ],
                            if (tabIndex == 1) ...[
                              Container(
                                  width: MediaQuery.of(context).size.width,
                                  height:
                                      MediaQuery.of(context).size.height * .8,
                                  padding: EdgeInsets.only(right: 24.sw),
                                  color: themeProvider.primaryColorDark,
                                  child: GridView.builder(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        childAspectRatio: 1.1,
                                      ),
                                      itemCount: paymentProvider
                                              .filteredCompletedPayments
                                              .isNotEmpty
                                          ? paymentProvider
                                              .filteredCompletedPayments.length
                                          : paymentProvider
                                              .completedPayments.length,
                                      itemBuilder: ((context, i) {
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              top: 7,
                                              bottom: 20.sf,
                                              left: 28.sf,
                                              right: 0,),
                                          child: paymentOrder(
                                              context,
                                              0,
                                              i,
                                              paymentProvider
                                                      .filteredCompletedPayments
                                                      .isNotEmpty
                                                  ? paymentProvider
                                                      .filteredCompletedPayments
                                                  : paymentProvider
                                                      .completedPayments,
                                              isCompleted: true,),
                                        );
                                      }),),),
                            ],
                            if (tabIndex == 2) ...[
                              Container(
                                  width: MediaQuery.of(context).size.width,
                                  height:
                                      MediaQuery.of(context).size.height * .8,
                                  padding: EdgeInsets.only(right: 24.sw),
                                  color: themeProvider.primaryColorDark,
                                  child: GridView.builder(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        childAspectRatio: 1.1,
                                      ),
                                      itemCount: paymentProvider
                                              .filteredCreditSalePayments
                                              .isNotEmpty
                                          ? paymentProvider
                                              .filteredCreditSalePayments.length
                                          : paymentProvider
                                              .creditSalePayments.length,
                                      itemBuilder: ((context, i) {
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              top: 7,
                                              bottom: 20.sf,
                                              left: 28.sf,
                                              right: 0,),
                                          child: paymentOrder(
                                              context,
                                              0,
                                              i,
                                              paymentProvider
                                                      .filteredCreditSalePayments
                                                      .isNotEmpty
                                                  ? paymentProvider
                                                      .filteredCreditSalePayments
                                                  : paymentProvider
                                                      .creditSalePayments,
                                              isCompleted: true,
                                              isCreditNote: true,),
                                        );
                                      }),),),
                            ],
                            if (tabIndex == 3) ...[
                              Container(
                                  width: MediaQuery.of(context).size.width,
                                  height:
                                      MediaQuery.of(context).size.height * .8,
                                  padding: EdgeInsets.only(right: 24.sw),
                                  color: themeProvider.primaryColorDark,
                                  child: GridView.builder(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        childAspectRatio: 1.1,
                                      ),
                                      itemCount: paymentProvider
                                              .filteredCancelledPayments
                                              .isNotEmpty
                                          ? paymentProvider
                                              .filteredCancelledPayments.length
                                          : paymentProvider
                                              .cancelledPayments.length,
                                      itemBuilder: ((context, i) {
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              top: 7,
                                              bottom: 20.sf,
                                              left: 28.sf,
                                              right: 0,),
                                          child: paymentOrder(
                                              context,
                                              0,
                                              i,
                                              paymentProvider
                                                      .filteredCancelledPayments
                                                      .isNotEmpty
                                                  ? paymentProvider
                                                      .filteredCancelledPayments
                                                  : paymentProvider
                                                      .cancelledPayments,
                                              isCompleted: true,
                                              isCreditNote: false,),
                                        );
                                      }),),),
                            ],
                          ],),
                    ),
                  );
          },
        ),);
  }
}

class PaymentTab extends StatelessWidget {
  const PaymentTab({super.key, required this.paymentTab});
  final PaymentTabs paymentTab;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Consumer<PaymentProvider>(builder: (context, data, child) {
      return Container(
        width: 200.sw,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
        ),
        constraints: BoxConstraints(minWidth: 150.sw, maxWidth: 182.sw),
        child: Padding(
          padding: EdgeInsets.only(left: 20.sw, right: 20.sw),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                paymentTab.status.toString(),
                textAlign: TextAlign.center,
                style: kLargeTitleSB.copyWith(
                    fontSize: fsize18,
                    color: paymentTab.isTapped
                        ? themeProvider.scaffoldBackgroundColor
                        : themeProvider.scaffoldBackgroundColor,),
              ),
            ],
          ),
        ),
      );
    },);
  }
}
