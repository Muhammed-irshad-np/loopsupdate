import 'dart:developer';

import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/utils/order_utils.dart';
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/tables/tables.dart' show TableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/home/home.dart' show CustomerDetailsPopUp;
import 'package:f2cflutter/features/home/presentation/pages/on_going_orders_tab.dart' show onGoingOrders;
import 'take_away_and_deliverable_popup.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with AutomaticKeepAliveClientMixin {
  double? realHeight;
  double? realWidth;
  List<TableModel> tables = [];
  List<TableModel> floors = [];
  TextEditingController searchController = TextEditingController();
  bool _isRefreshing = false;

  @override
  bool get wantKeepAlive => true;

  void getScreenSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    realHeight = height;
    realWidth = width;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        refreshOrderData();
      }
      sortOrders(isInitial: true);
      fetchOrderTypeModels();
    });
  }

  Future<void> refreshOrderData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    try {
      await Provider.of<OrdersProvider>(context, listen: false)
          .fetchUpdatedOrders();
      if (context.mounted) {
        setState(() {

        });
      }
    } catch (e) {
      log('Error refreshing order data: $e');
    } finally {
      if (context.mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (context.mounted) {
      refreshOrderData();
    }
  }

  @override
  void didUpdateWidget(HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (context.mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        refreshOrderData();
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void fetchOrderTypeModels() {
    context.read<OrdersProvider>().fetchOrderTypeModels(context);
  }

  void fetchTables() {
    tables =
        Provider.of<TableProvider>(context, listen: false).tablesFromServer;
    floors =
        Provider.of<TableProvider>(context, listen: false).floorsFromServer;

  }

  Map<int, List<dynamic>> tempOrderType = <int, List<dynamic>>{0: <dynamic>[], 1: <dynamic>[], 2: <dynamic>[]};

  void sortBydate(int index) {
    tempOrderType[index]!.sort((dynamic a, dynamic b) {

      final int aId = int.tryParse(a.salesInvoiceId?.toString() ?? "0") ?? 0;
      final int bId = int.tryParse(b.salesInvoiceId?.toString() ?? "0") ?? 0;

      if (aId != 0 && bId != 0) {
        return bId.compareTo(aId); // Newest ID first
      }

      final adate = DateTime.tryParse((a.postedDate as String?) ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bdate = DateTime.tryParse((b.postedDate as String?) ?? "") ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bdate.compareTo(adate);
    });
  }

  Map<dynamic, dynamic> sortOrders({bool isInitial = false, OrdersProvider? provider}) {
    final orderProvider =
        provider ?? Provider.of<OrdersProvider>(context, listen: false);
    if (isInitial) {
      orderProvider.filteredCompleteServerOrders = [];
    }
    tempOrderType = <int, List<dynamic>>{0: <dynamic>[], 1: <dynamic>[], 2: <dynamic>[]};
    final apiOrders = orderProvider.filteredCompleteServerOrders.isNotEmpty
        ? orderProvider.filteredCompleteServerOrders
        : orderProvider.completeServerOrders;

    log("HOME TAB DEBUG: Sorting ${apiOrders.length} orders. (Filtered state: ${orderProvider.filteredCompleteServerOrders.isNotEmpty})");

    for (var element in apiOrders) {
      bool shown = false;
      if (element.invoiceTypeId == "10" &&
          OrderUtils.shouldShowInOngoingSection(element.vflag)) {
        tempOrderType[0]?.add(element);
        shown = true;
      } else if (element.invoiceTypeId == "20" &&
          OrderUtils.shouldShowInOngoingSection(element.vflag)) {
        tempOrderType[1]?.add(element);
        shown = true;
      } else if (element.invoiceTypeId == "30" &&
          OrderUtils.shouldShowInOngoingSection(element.vflag)) {
        tempOrderType[2]?.add(element);
        shown = true;
      }

      if (!shown) {
        log("HOME TAB DEBUG: Order ${element.invoiceNo} (ID: ${element.salesInvoiceId}) not shown in ongoing. Type: ${element.invoiceTypeId}, flag: ${element.vflag}");
      }
    }

    sortBydate(0);
    sortBydate(1);
    sortBydate(2);

    log("HOME TAB DEBUG: Sorted into Dine-in: ${tempOrderType[0]?.length}, TakeAway: ${tempOrderType[1]?.length}, Delivery: ${tempOrderType[2]?.length}");

    return tempOrderType;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Consumer<OrdersProvider>(
      builder: (context, orderProvider, child) {
        log("HOME TAB DEBUG: Consumer rebuilding. Provider orders version: ${orderProvider.completeServerOrders.length}");
        sortOrders(provider: orderProvider);
        getScreenSize(context);
        final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
        return Container(
          color: themeProvider.shadowColor,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 0),
                          child: Container(
                            height: (realHeight! - (realHeight! * .23)),
                            width: (realWidth! - (realWidth! * .06)) * .39,
                            color: themeProvider.shadowColor,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  top: 10, left: 15, right: 15,),
                              child: Provider.of<OrdersProvider>(context,
                                          listen: false,)
                                      .orderTypeModel
                                      .isEmpty
                                  ? Text(
                                      'Hey ${Provider.of<UserProvider>(context, listen: false).userData.firstName} ,',
                                      style: TextStyle(
                                          color: themeProvider
                                              .secondaryHeaderColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,),
                                    )
                                  : ListView.builder(
                                      physics: const BouncingScrollPhysics(),

                                      itemCount: Provider.of<OrdersProvider>(
                                              context,
                                              listen: false,)
                                          .orderTypeModel
                                          .length,
                                      itemBuilder: ((context, index) {
                                        return Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (index == 0) ...[
                                              Text(
                                                'Hey ${Provider.of<UserProvider>(context, listen: false).userData.firstName} ,',
                                                style: TextStyle(
                                                    color: themeProvider
                                                        .secondaryHeaderColor,
                                                    fontSize: 24.sf,
                                                    fontWeight:
                                                        FontWeight.w600,),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10,),
                                                child: Text(
                                                  'Choose the type of order you need to make.',
                                                  style: TextStyle(
                                                      color: themeProvider
                                                          .cardColor,
                                                      fontSize: 16.sf,
                                                      fontWeight:
                                                          FontWeight.w500,),
                                                ),
                                              ),
                                            ],
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 12, bottom: 6,),
                                              child: InkWell(
                                                onTap: (() {
                                                  log("${Provider.of<OrdersProvider>(
                                                              context,
                                                              listen: false,)
                                                          .orderTypeModel[index]}touched",);

                                                  fetchTables();
                                                  if (Provider.of<OrdersProvider>(
                                                                  context,
                                                                  listen: false,)
                                                              .orderTypeModel[
                                                          index] ==
                                                      'Dine-in') {
                                                    showDialog<void>(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder:
                                                            (BuildContext cxt) {
                                                          return StatefulBuilder(
                                                              builder: (context,
                                                                  setState,) {
                                                            for (int i = 0;
                                                                i <
                                                                    tables
                                                                        .length;
                                                                i++) {
                                                              tables[i]
                                                                      .isSelectedTable =
                                                                  false;
                                                            }
                                                            return CustomerDetailsPopUp(
                                                                tables: tables,
                                                                floors: floors,);
                                                          },);
                                                        },);
                                                  } else if (Provider.of<
                                                                  OrdersProvider>(
                                                              context,
                                                              listen: false,)
                                                          .orderTypeModel[index] ==
                                                      'Take Away') {
                                                    showDialog<void>(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder:
                                                            (BuildContext cxt) {
                                                          return StatefulBuilder(
                                                              builder: (context,
                                                                  setState,) {
                                                            return const TakeAwayPopUp(
                                                                ordertype: 2,);
                                                          },);
                                                        },);
                                                  } else {
                                                    showDialog<void>(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder:
                                                            (BuildContext cxt) {
                                                          return StatefulBuilder(
                                                              builder: (context,
                                                                  setState,) {
                                                            return const TakeAwayPopUp(
                                                                ordertype: 3,);
                                                          },);
                                                        },);
                                                  }
                                                }),
                                                child: Container(
                                                  height: (realHeight! -
                                                          (realHeight! * .13)) *
                                                      .12,
                                                  width: ((realWidth! -
                                                              (realWidth! *
                                                                  .06)) *
                                                          .4) *
                                                      .90,
                                                  decoration: BoxDecoration(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          themeProvider
                                                              .secondaryHeaderColor,
                                                          themeProvider
                                                              .primaryColorLight,
                                                        ],
                                                        begin:
                                                            const FractionalOffset(
                                                                0.0, 0.0,),
                                                        end:
                                                            const FractionalOffset(
                                                                3.0, 0.0,),
                                                        stops: const [0.0, 1.0],
                                                      ),
                                                      borderRadius:
                                                          const BorderRadius
                                                              .all(
                                                              Radius.circular(
                                                                  7,),),),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                left: 8,
                                                                bottom: 8,),
                                                        child: Text(
                                                          Provider.of<OrdersProvider>(
                                                                  context,
                                                                  listen: false,)
                                                              .orderTypeModel[index] as String? ?? "",
                                                          style: TextStyle(
                                                              color: themeProvider
                                                                  .colorScheme.surface,
                                                              fontSize: 22.sf,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,),
                                                        ),
                                                      ),

                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }),),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: (realHeight!),
                    width: 1,
                    color: themeProvider.secondaryHeaderColor,
                  ),
                  Container(
                      width: ((realWidth! - (realWidth! * .06)) * .6) - 1,

                      color: themeProvider.shadowColor,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (Provider.of<OrdersProvider>(context,
                                  listen: false,)
                              .orderTypeModel
                              .isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.only(top: 10, left: 36.sw),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Ongoing orders',
                                    style: TextStyle(
                                        color: themeProvider.cardColor,
                                        fontSize: 18.sf,
                                        fontWeight: FontWeight.w600,),
                                  ),

                                  SizedBox(
                                      width: 300.sw,

                                      child: TextFormField(
                                        controller: searchController,

                                        onChanged: context
                                            .read<OrdersProvider>()
                                            .changed,

                                        style: kfExtraLargeTitlem.copyWith(
                                            color: themeProvider.cardColor,),
                                        cursorColor:
                                            themeProvider.secondaryHeaderColor,
                                        decoration: InputDecoration(
                                          enabledBorder: UnderlineInputBorder(

                                            borderSide: BorderSide(
                                                width: 1,
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0, vertical: 10,),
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
                                          fillColor:
                                              themeProvider.scaffoldBackgroundColor,
                                        ),
                                      ),),

                                ],
                              ),
                            ),
                          ],
                          if (Provider.of<OrdersProvider>(context,
                                  listen: false,)
                              .orderTypeModel
                              .isNotEmpty) ...[
                            Expanded(

                              child: ListView.builder(
                                physics: const ClampingScrollPhysics(),
                                itemCount: tempOrderType.length,
                                itemBuilder: ((context, index) {
                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 15, left: 40.sw, bottom: 24,),
                                        child: Text(
                                          Provider.of<OrdersProvider>(context,
                                                  listen: false,)
                                              .orderTypeModel[index].toString(),
                                          style: TextStyle(
                                              color: themeProvider.cardColor,
                                              fontSize: 14.sf,
                                              fontWeight: FontWeight.w600,),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 20),
                                        child: InkWell(
                                          onTap: () {},
                                          child: SizedBox(
                                            height: 240.sh *

                                                ((tempOrderType[index] as List).length /
                                                        3)
                                                    .ceil(),
                                            width: (((realWidth! -
                                                            (realWidth! *
                                                                .06)) *
                                                        .6) -
                                                    1) *
                                                0.95,
                                            child: GridView.builder(
                                              padding: const EdgeInsets.all(0),
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount:

                                                  (tempOrderType[index] as List).length,
                                              gridDelegate:
                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 3,
                                              ),
                                              itemBuilder: ((context, i) {
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 7,
                                                  ),
                                                  child: onGoingOrders(
                                                    context,
                                                    index,
                                                    i,
                                                    ((((realWidth! -
                                                                    (realWidth! *
                                                                        .06)) *
                                                                .6) -
                                                            1) *
                                                        0.95),
                                                    (((realHeight! -
                                                                (realHeight! *
                                                                    .13)) -
                                                            28) *
                                                        .7),
                                                    tempOrderType,
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ],
                        ],
                      ),),
                ],
              ),
              Positioned(
                bottom: 10,
                left: 120,
                child: Text(
                  'Powered by loopsCLOUD',
                  style: TextStyle(
                    fontSize: 14.sf,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                    color: themeProvider.secondaryHeaderColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
