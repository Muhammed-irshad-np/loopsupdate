import 'dart:convert';
import 'dart:ui';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';

import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/customers/customers.dart' show Customer;
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/customers/customers.dart' show StaffDetails;
import 'package:f2cflutter/features/customers/customers.dart' show CustomerProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show NetworkProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/home/home.dart' show gridTableCard;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sticky_headers/sticky_headers.dart';
import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/features/home/presentation/widgets/customer_detail_popup/components/customer_popup_item.dart';

class CustomerDetailsPopUp extends StatefulWidget {
  const CustomerDetailsPopUp({
    super.key,
    required this.tables,
    required this.floors,
    this.orderData,
  });

  final List<TableModel> tables;
  final List<TableModel> floors;
  final Orders? orderData;

  @override
  State<CustomerDetailsPopUp> createState() => _CustomerDetailsPopUpState();
}

class _CustomerDetailsPopUpState extends State<CustomerDetailsPopUp>
    with TickerProviderStateMixin {

  TextEditingController guestNameController = TextEditingController();
  TextEditingController peopleCountController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailIdController = TextEditingController();
  TextEditingController tableNumberController = TextEditingController();

  TextEditingController guestNamePopupController = TextEditingController();
  TextEditingController mobileNoPopupController = TextEditingController();
  TextEditingController emailIdPopupController = TextEditingController();

  double? realHeight;
  double? realWidth;
  final bool _isTextEmpty = false;
  List<TableModel> tables = [];
  List<TableModel> floors = [];
  List<TableModel> tablesInFloors = [];
  List<TableModel> selectedTablesInFloors = [];
  int floorIndexSelected = 0;
  bool isVisible = false;
  bool isLoading = false;
  String tableErrorMessage = "";
  String peopleCountErrorMessage = "";
  String guestNameErrorMessage = "";
  Orders? createdOrder;
  Orders? orderData;
  StaffDetails? selectedAttendant;

  final _formKey = GlobalKey<FormState>();
  TabController? tablesTabController;
  @override
  void initState() {
    super.initState();

    tablesTabController = TabController(length: 0, vsync: this);
    tables = widget.tables;
    floors = widget.floors;
    orderData = widget.orderData;
    selectedTablesInFloors = [];
    setTabLength();
    setStaffData();
    fetchCustomers();
    checknetwork();
    unselectTables();
    setControllerValues();
    fetchTables();
  }

  Future<void> fetchCustomers() async {
    final customerProvider = context.read<CustomerProvider>();
    await customerProvider.fetchCustomers(context,
        isInitial: orderData != null ? false : true, orderData: orderData,);
  }

  Future<void> fetchTables() async {
    if (widget.floors.isNotEmpty) {
      await fetchTablesInRows(floors[floorIndexSelected].area);
    }
  }

  void setControllerValues() {
    final uProvider = context.read<UserProvider>();

    if (orderData != null) {
      peopleCountController =
          TextEditingController(text: orderData?.paxCount.toString() ?? "");
      mobileNoController =
          TextEditingController(text: (orderData?.mobileNo as String?) ?? "");
      emailIdController = TextEditingController(text: (orderData?.email as String?) ?? "");
      tableNumberController =
          TextEditingController(text: orderData?.tableNo ?? "");

      if (orderData?.staffId != null) {
        for (final element in uProvider.staffDetails) {
          if (element.staffId.toString() == orderData?.staffId) {
            selectedAttendant = element;
          }
        }
      }
      if (orderData?.floorNo != null && orderData!.floorNo!.isNotEmpty) {
        int floorIndex = 0;

        for (final TableModel element in floors) {
          if (element.area == orderData!.floorNo) {
            floorIndexSelected = floorIndex;
          }
          floorIndex++;
        }

        setTabLength();

        if (!orderData!.floorNo!.contains(',')) {
          for (var element in tables) {
            if (element.isSelectedTable == true) {
              element.isSelectedTable = false;
            }
          }
          for (final TableModel element in tables) {
            if (element.area == orderData!.floorNo) {
              if (element.tableNo == orderData!.tableNo) {
                setState(() {
                  element.isSelectedTable = true;
                  selectedTablesInFloors.add(element);
                });
              }
            }
          }
        } else {
          final List<String> splitFloors = orderData!.floorNo!.split(',').toList();
          final List<String> splitTables = orderData!.tableNo.split(',').toList();
          for (var element in tables) {
            for (var i = 0; i < splitFloors.length; i++) {
              if (element.area == splitFloors[i]) {
                if (element.tableNo == splitTables[i]) {
                  setState(() {
                    element.isSelectedTable = true;
                    selectedTablesInFloors.add(element);
                  });
                }
              }
            }
          }
        }
      } else {
        guestNameController.clear();
        peopleCountController.clear();
        mobileNoController.clear();
        emailIdController.clear();
        tableNumberController.clear();
      }
    } else {
      if (uProvider.staffDetails.isNotEmpty) {
        final String userName = uProvider.userData.firstName.toString();

        selectedAttendant = uProvider.staffDetails.firstWhere(
          (StaffDetails staff) => staff.staffName == userName,
          orElse: () => uProvider.staffDetails.first,
        );
      } else {
        selectedAttendant = null;
      }
    }
  }

  Future<void> checknetwork() async {
    await Provider.of<NetworkProvider>(context, listen: false).checkInternet();
  }

  void setStaffData() {
    final uProvider = context.read<UserProvider>();
    if (uProvider.staffDetails.isNotEmpty) {
      selectedAttendant = uProvider.staffDetails.first;
    }
  }

  void setTabLength() {
    tablesTabController = TabController(
        initialIndex: floorIndexSelected, length: floors.length, vsync: this,);
  }

  Future<void> unselectTables() async {
    setState(() {
      for (var element in tables) {
        element.isSelectedTable = false;
      }
      for (var element in tablesInFloors) {
        element.isSelectedTable = false;
      }
    });
    await fetchTables();
  }

  Future<void> fetchTablesInRows(String? floorNo) async {
    tablesInFloors = [];
    List<Orders> ordersList = await OrdersDao().queryAllRows();
    ordersList =
        ordersList.where((element) => element.tableNo.isNotEmpty).toList();

    for (var element in tables) {
      if (element.tobeLocked == true) {
        element.tobeLocked = false;
      }
    }

    for (var element in tables) {
      if (element.area == floorNo) {
        for (Orders order in ordersList) {
          final List<String> tableSplitted = order.tableNo.split(',').toList();
          for (String tbl in tableSplitted) {
            if (tbl == element.tableNo) {

              if (order.vflag != "3" &&
                  order.vflag != "4" &&
                  order.vflag != "5") {
                if (element.tobeLocked == false) {
                  if (orderData != null) {

                    if (orderData!.invoiceNo != order.invoiceNo!) {
                      element.tobeLocked = true;
                    }
                  } else {

                    element.tobeLocked = true;
                  }
                }
              }
            }
          }
          tableSplitted.clear();
        }

        tablesInFloors.add(element);
        setState(() {});
      }
    }
  }

  Future<bool> insertToOrderDao() async {
    final contextForUse = context;
    final contextForInsert = context;
    final contextForGorder = context;
    final uProvider = Provider.of<UserProvider>(contextForUse, listen: false).userData;
    final customerProvider = contextForUse.read<CustomerProvider>();
    await OrdersDao().insertOrUpdateForFetching(
        Orders(
            customerName: customerProvider.selectedCustomer?.customerName ?? "",
            customerId: customerProvider.selectedCustomer?.customerId ?? "",
            companyId: uProvider.companyid.toString(),
            paxCount: int.tryParse(peopleCountController.text.trim()) ?? 0,
            mobileNo: mobileNoController.text.trim(),
            email: emailIdController.text.trim(),
            tableNo: tableNumberController.text.trim(),
            invoiceDate: DateTime.now().toIso8601String(),
            postedDate: DateTime.now().toIso8601String(),
            postedUserID: uProvider.userId.toString(),
            postedUserName: uProvider.firstName,
            orderTime: DateFormat('hh:mm a').format(DateTime.now()),),
        contextForInsert,);
    final List<Orders> orders = await OrdersDao().queryAllRows();
    final List<Orders> reversedOrders = [...orders.reversed];
    if (reversedOrders.isNotEmpty) {
      if (!context.mounted) return false;
      setState(() {
        Provider.of<UserProvider>(contextForGorder, listen: false).gorder =
            reversedOrders[0];
      });

      reversedOrders[0].salesInvoiceId = reversedOrders[0].salesInvoiceId;
      reversedOrders[0].invoiceNo = reversedOrders[0].invoiceNo;
      reversedOrders[0].localId =
          "loc${reversedOrders[0].salesInvoiceId}";
      if (!context.mounted) return false;
      await OrdersDao().insertOrUpdateForFetching(reversedOrders[0], contextForInsert);
      return true;
    } else {
      return false;
    }
  }

  Future<bool> savePOSOrder() async {
    final currentContext = context;
    final contextForInsert = context;
    final userProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(currentContext, listen: false);

    final bool hasOccupiedTables = await _checkTableOccupancy();
    if (hasOccupiedTables) {
      setState(() {
        isVisible = true;
        tableErrorMessage =
            "One or more selected tables are fully occupied. Please choose available tables.";
      });
      return false;
    }

    setState(() {
      isLoading = true;
    });
    if (!context.mounted) return false;
    final ordersProvider = Provider.of<OrdersProvider>(currentContext, listen: false);
    List<OrderLine> lines = [];
    if (orderData != null) {
      lines = await ordersProvider.mergeOrderLineWithAddOns(
          orderData!,
          forVoid: false,);
    }

    final body = {
      "salesInvoiceId": orderData?.salesInvoiceId ?? 0,
      "proformaInvoiceId": null,
      "quoteId": null,
      "companyId": userProvider.userData.companyid,
      "paxCount": int.parse(peopleCountController.text.trim()),
      "tableMasterId": int.tryParse(selectedTablesInFloors
              .map((e) => e.tableMasterId)
              .toList()
              .join(','),) ??
          0,
      "invoiceNo": orderData?.invoiceNo ?? "",
      "customerName": customerProvider.selectedCustomer?.customerName ?? "",
      "customerId":
          int.tryParse(customerProvider.selectedCustomer?.customerId ?? "") ??
              0,
      "customerContactId": 0,
      "notes": "",
      "invoiceTypeId": 10,
      "voucherId": null,
      "paymentTermId": null,
      "dueOn": DateTime.now().toIso8601String(),
      "invoiceDate": DateTime.now().toIso8601String(),
      "bankId": null,
      "exRate": 1,
      "currencyId": 0,
      "isPosted": false,
      "isCreditNote": false,
      "isCollected": false,
      "isActive": true,
      "isRevised": false,
      "revisionNo": 0,
      "amount": 0,
      "taxAmount": 0,
      "discount": 0,
      "discountPerc": 0,
      "discountedAmount": 0,
      "collectedAmount": 0,
      "creditnoteAmount": 0,
      "tipAmount": 0,
      "netAmount": 0,
      "createdBy": userProvider.user.userId,
      "createdOn": DateTime.now().toIso8601String(),
      "modifiedBy": 0,
      "modifiedOn": DateTime.now().toIso8601String(),
      "message": "",
      "totalRecords": 0,
      "pOSSale": {
        "posSaleId": orderData?.salesInvoiceId ?? 0,
        "tableMasterId": int.tryParse(selectedTablesInFloors
                .map((e) => e.tableMasterId)
                .toList()
                .join(','),) ??
            0,
        "salesInvoiceId": orderData?.salesInvoiceId ?? 0,
        "companyId": userProvider.userData.companyid,
        "paxCount": int.parse(peopleCountController.text.trim()),
        "isCompleted": false,
        "isActive": true,
        "createdBy": userProvider.userData.userId,
        "createdOn": DateTime.now().toIso8601String(),
        "modifiedBy": userProvider.userData.userId,
        "modifiedOn": DateTime.now().toIso8601String(),
      },
      "salesInvoiceLines": orderData?.salesInvoiceId == null
          ? null
          : List<dynamic>.from(lines.map((x) => x.toJson())),
    };

    if (!context.mounted) return false;
    final http.Response res =
        await ordersProvider.savePOSOrder(body, currentContext);
    if (!context.mounted) return false;
    if (res.statusCode == 200) {
      if (!context.mounted) return false;
      final totalOrders =
          await ordersProvider.fetchSingleOrderFromServer(
                  currentContext, res.body, userProvider.userData.companyid!,);
      if (!context.mounted) return false;
      createdOrder = Orders.fromMapFromServer(jsonDecode(totalOrders.body) as Map<String, dynamic>);
      if (createdOrder?.messageId == "20") {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: createdOrder?.message as String?,
            duration: const Duration(seconds: 3),
            );
        setState(() {
          isLoading = false;
        });
        return false;
      } else {
        if (!context.mounted) return false;
        if (orderData?.salesInvoiceId != null) {
          OrdersDao().insertOrUpdateForFetching(createdOrder!, contextForInsert);
        } else {
          await OrdersDao().insertOrders(createdOrder!, contextForInsert);
        }

        userProvider.gorder = createdOrder;
        setState(() {
          isLoading = false;
        });
        return true;
      }
    } else {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Error occurred!",
          duration: const Duration(seconds: 3),
          );
      setState(() {
        isLoading = false;
      });
      return false;
    }
  }

  Future<void> addCustomer({bool isEdit = false}) async {
    if (guestNamePopupController.text != "") {
      await context.read<CustomerProvider>().addCustomer(context,
          isEdit: isEdit,
          name: guestNamePopupController.text,
          mobile: mobileNoPopupController.text,
          email: emailIdPopupController.text,);
      mobileNoController.text = mobileNoPopupController.text;
      emailIdController.text = emailIdPopupController.text;
    } else {
      SnackbarService.rawSnackbar(
          message: 'Fill Customer name', backgroundColor: Colors.red,);
    }
  }

  Future<bool> _checkTableOccupancy() async {
    if (selectedTablesInFloors.isEmpty) {
      return false;
    }

    List<Orders> ordersList = await OrdersDao().queryAllRows();
    ordersList =
        ordersList.where((element) => element.tableNo.isNotEmpty).toList();

    for (var selectedTable in selectedTablesInFloors) {

      for (Orders order in ordersList) {
        final List<String> tableSplitted = order.tableNo.split(',').toList();
        for (String tbl in tableSplitted) {
          if (tbl == selectedTable.tableNo) {

            if (order.vflag != "3" &&
                order.vflag != "4" &&
                order.vflag != "5") {

              if (orderData != null &&
                  orderData!.invoiceNo == order.invoiceNo) {
                continue;
              }

              return true;
            }
          }
        }
      }
    }

    return false;
  }

  void getScreenSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    realHeight = height;
    realWidth = width;
  }

  @override
  void dispose() {
    guestNameController.dispose();
    peopleCountController.dispose();
    mobileNoController.dispose();
    emailIdController.dispose();
    tableNumberController.dispose();
    guestNamePopupController.dispose();
    mobileNoPopupController.dispose();
    emailIdPopupController.dispose();
    tablesTabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    getScreenSize(context);

    return ScreenUtilInit(
        designSize: const Size(1194, 834),
        builder: (BuildContext context, Widget? child) {
          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Align(
                  alignment: Alignment.center,
                  child: Material(
                      color: themeProvider.shadowColor,
                      child: Consumer<NetworkProvider>(
                          builder: (context, data, child) {
                        return SizedBox(
                          height: data.networkStatus == true
                              ? (realHeight!) * 0.98
                              : (realHeight!) * 0.65,
                          width: realWidth! * .7,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                    left: 25.w, top: 25.h, right: 25.w,),
                                child: Row(
                                  children: [
                                    Text(
                                      'Enter Details',
                                      style: TextStyle(
                                          color: themeProvider
                                              .secondaryHeaderColor,
                                          fontSize: 22.sp,
                                          fontWeight: FontWeight.w500,),
                                      textScaler: const TextScaler.linear(1),
                                    ),
                                    const Spacer(),
                                    InkWell(
                                      onTap: () async {
                                        final navigatorContext = context;
                                        selectedTablesInFloors = [];
                                        await unselectTables();
                                        if (!context.mounted) return;
                                        Navigator.of(navigatorContext).pop();
                                      },
                                      child: SvgPicture.asset(
                                        'assets/svg/close-square.svg',
                                        width: 40.w,
                                        height: 40.h,

                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(
                                color: themeProvider.secondaryHeaderColor,
                                thickness: .5,
                              ),
                              Padding(
                                padding:
                                    EdgeInsets.only(left: 24.w, right: 24.w),
                                child: Row(
                                  children: [
                                    if (selectedAttendant != null) ...[
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Attendant',
                                            style: kfDisplayTitleSB.copyWith(
                                                fontSize: 14.sp,
                                                color: themeProvider.cardColor,),
                                          ),
                                          Padding(
                                              padding: EdgeInsets.only(
                                                  top: 8.h, right: 32.w,),
                                              child: Container(
                                                  height: 60.h,
                                                  width: 280.w,
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 5.h,
                                                      horizontal: 5.w,),
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: themeProvider
                                                              .primaryColor,),
                                                      borderRadius:
                                                          const BorderRadius
                                                              .all(
                                                        Radius.circular(3.5),
                                                      ),
                                                      color: themeProvider
                                                          .colorScheme.surface,

                                                      ),
                                                  child:
                                                      DropdownButtonHideUnderline(
                                                    child: Theme(
                                                      data: Theme.of(context)
                                                          .copyWith(
                                                        canvasColor:
                                                            themeProvider
                                                                .colorScheme.surface,
                                                      ),
                                                      child: DropdownButton<
                                                          StaffDetails>(
                                                        value:
                                                            selectedAttendant!,
                                                        hint: const Text(
                                                            'Select Attendant',),
                                                        onChanged:
                                                            (newVal) async {
                                                          setState(() {
                                                            selectedAttendant =
                                                                newVal!;
                                                          });
                                                        },
                                                        icon: SizedBox(
                                                            width: 12.w,
                                                            height: 12.h,
                                                            child: SvgPicture.asset(
                                                                'assets/svg/dropdown-icon.svg',),),
                                                        items: uProvider
                                                            .staffDetails
                                                            .map<
                                                                DropdownMenuItem<
                                                                    StaffDetails>>((data) {
                                                          return DropdownMenuItem(
                                                              value: data,
                                                              child: Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Text(
                                                                    data.staffName ??
                                                                        "select",
                                                                    style: kfDisplayTitleM
                                                                        .copyWith(
                                                                            color:
                                                                                themeProvider.cardColor,),
                                                                  ),
                                                                ],
                                                              ),);
                                                        }).toList(),
                                                      ),
                                                    ),
                                                  ),),),
                                        ],
                                      ),
                                    ],
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        RichText(
                                          text: TextSpan(
                                            text: "No. of people ",
                                            style: kfDisplayTitleSB.copyWith(
                                                fontSize: 14.sp,
                                                color: themeProvider.cardColor,),
                                            children: <TextSpan>[
                                              TextSpan(
                                                  text: '*',
                                                  style:
                                                      kfDisplayTitleSB.copyWith(
                                                          fontSize: 15.sp,
                                                          color: Colors.red,),),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 8.h, right: 8.w,),
                                          child: Container(
                                              height: 60.h,
                                              width: 286.w,
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                              child: Center(
                                                child: kTextInputField(
                                                    cursorColour: themeProvider
                                                        .secondaryHeaderColor,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      LengthLimitingTextInputFormatter(
                                                          4,),
                                                      FilteringTextInputFormatter
                                                          .deny(
                                                        RegExp(
                                                            r'^0+',), //users can't type 0 at 1st position
                                                      ),
                                                    ],
                                                    keyboard:
                                                        TextInputType.number,
                                                    enabledColor: themeProvider
                                                        .primaryColor,
                                                    controller:
                                                        peopleCountController,
                                                    fillColor: themeProvider
                                                        .colorScheme.surface,
                                                    titleStyle: kfDisplayTitleM
                                                        .copyWith(
                                                            color: themeProvider
                                                                .cardColor,),
                                                    title: _isTextEmpty
                                                        ? ''
                                                        : 'Enter total no. of people',),
                                              ),),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                    left: 24.w, top: 24.h, right: 24.w,),
                                child: Row(
                                  children: [
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            RichText(
                                              text: TextSpan(
                                                text: "Guest name ",
                                                style:
                                                    kfDisplayTitleSB.copyWith(
                                                        fontSize: 14.sp,
                                                        color: themeProvider
                                                            .cardColor,),
                                                children: <TextSpan>[
                                                  TextSpan(
                                                      text: '*',
                                                      style: kfDisplayTitleSB
                                                          .copyWith(
                                                              fontSize: 15.sp,
                                                              color:
                                                                  Colors.red,),),
                                                ],
                                              ),
                                            ),
                                            if (customerProvider
                                                    .selectedCustomer
                                                    ?.customerId !=
                                                "00") ...[
                                              SizedBox(width: 50.w),
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                  padding: EdgeInsets.zero,
                                                  minimumSize:
                                                      const Size(50, 10),
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                ),
                                                onPressed: () async {
                                                  if (customerProvider
                                                          .selectedCustomer!
                                                          .customerId !=
                                                      "00") {
                                                    guestNamePopupController
                                                            .text =
                                                        customerProvider
                                                            .selectedCustomer!
                                                            .customerName!;

                                                    mobileNoPopupController
                                                        .text = customerProvider
                                                            .selectedCustomer!
                                                            .mobileNo ??
                                                        "";
                                                    emailIdPopupController
                                                        .text = customerProvider
                                                            .selectedCustomer!
                                                            .emailId ??
                                                        "";
                                                    await _addCustomerDialog(
                                                        isEdit: true,);
                                                  }
                                                },
                                                child: Text(
                                                  "Edit",
                                                  style: kfSmallTitleSB.copyWith(
                                                      color: themeProvider
                                                          .secondaryHeaderColor,),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 8.h, right: 32.w,),
                                          child: Container(
                                              height: 60.h,
                                              width: 286.w,
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                              child: Center(
                                                child: DropdownSearch<Customer>(
                                                    asyncItems:
                                                        (String filter) async {
                                                      final all = customerProvider
                                                          .customers;
                                                      if (filter.isEmpty) {
                                                        return all;
                                                      }
                                                      return all
                                                          .where((c) =>
                                                              c.customerName!
                                                                  .toLowerCase()
                                                                  .contains(filter
                                                                      .toLowerCase(),) ||
                                                              (c.mobileNo ?? "")
                                                                  .toLowerCase()
                                                                  .contains(filter
                                                                      .toLowerCase(),),)
                                                          .toList();
                                                    },
                                                    selectedItem: context
                                                        .watch<
                                                            CustomerProvider>()
                                                        .selectedCustomer,
                                                    itemAsString: (Customer
                                                            u,) =>
                                                        "${u.customerName} ${u.mobileNo ?? ""}",
                                                    compareFn: (i, s) =>
                                                        (i.customerId) ==
                                                        (s.customerId),
                                                    popupProps: PopupProps.menu(
                                                        showSelectedItems: true,
                                                        isFilterOnline: true,
                                                        menuProps: MenuProps(
                                                          backgroundColor:
                                                              themeProvider
                                                                  .colorScheme.surface,
                                                          elevation: 0,
                                                        ),
                                                        itemBuilder:
                                                            _customerPopupItemBuilder,
                                                        showSearchBox: true,),

                                                    dropdownDecoratorProps:
                                                        DropDownDecoratorProps(
                                                      dropdownSearchDecoration:
                                                          InputDecoration(
                                                        hintText:
                                                            "Add Customer",
                                                        contentPadding:
                                                            EdgeInsets.all(8.w),

                                                        isCollapsed: true,
                                                        hintStyle: kfDisplayTitleM
                                                            .copyWith(
                                                                letterSpacing:
                                                                    0,),
                                                        border:
                                                            InputBorder.none,
                                                      ),
                                                      baseStyle: kfDisplayTitleSB
                                                          .copyWith(
                                                              color:
                                                                  themeProvider
                                                                      .cardColor,
                                                              letterSpacing:
                                                                  -0.3,),
                                                    ),
                                                    onChanged:
                                                        (Customer? user) async {
                                                      customerProvider
                                                          .setCustomer(user!);

                                                      if (customerProvider
                                                              .selectedCustomer!
                                                              .customerId ==
                                                          "00") {
                                                        guestNameController
                                                            .text = "";
                                                        mobileNoController
                                                            .text = "";
                                                        emailIdController.text =
                                                            "";
                                                        guestNamePopupController
                                                            .text = "";
                                                        mobileNoPopupController
                                                            .text = "";
                                                        emailIdPopupController
                                                            .text = "";
                                                        _addCustomerDialog();
                                                      } else {
                                                        mobileNoController
                                                            .text = customerProvider
                                                                .selectedCustomer!
                                                                .mobileNo ??
                                                            "";
                                                        emailIdController.text =
                                                            customerProvider
                                                                    .selectedCustomer!
                                                                    .emailId ??
                                                                "";
                                                      }
                                                    },),

                                              ),),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Mobile number',
                                          style: kfDisplayTitleSB.copyWith(
                                              fontSize: 14.sp,
                                              color: themeProvider.cardColor,),
                                        ),
                                        Padding(
                                            padding: EdgeInsets.only(
                                                top: 8.h, right: 32.w,),
                                            child: Container(
                                              height: 60.h,
                                              width: 286.w,
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                              child: Center(
                                                  child:
                                                      DropdownSearch<Customer>(
                                                asyncItems:
                                                    (String filter) async {
                                                  final all = customerProvider
                                                      .customers;
                                                  if (filter.isEmpty) {
                                                    return all;
                                                  }
                                                  return all
                                                      .where((c) =>
                                                          c.customerName!
                                                              .toLowerCase()
                                                              .contains(filter
                                                                  .toLowerCase(),) ||
                                                          (c.mobileNo ?? "")
                                                              .toLowerCase()
                                                              .contains(filter
                                                                  .toLowerCase(),),)
                                                      .toList();
                                                },
                                                selectedItem: context
                                                    .watch<CustomerProvider>()
                                                    .selectedCustomer,
                                                itemAsString: (Customer u) =>
                                                    u.mobileNo ?? "",
                                                compareFn: (i, s) =>
                                                    (i.customerId) ==
                                                    (s.customerId),
                                                popupProps: PopupProps.menu(
                                                    showSelectedItems: true,
                                                    isFilterOnline: true,
                                                    menuProps: MenuProps(
                                                      backgroundColor:
                                                          themeProvider
                                                              .colorScheme.surface,
                                                      elevation: 0,
                                                    ),
                                                    searchFieldProps:
                                                        TextFieldProps(
                                                      keyboardType:
                                                          TextInputType.number,
                                                      inputFormatters: [
                                                        FilteringTextInputFormatter
                                                            .digitsOnly,
                                                      ],
                                                    ),
                                                    itemBuilder:
                                                        _customerPopupItemBuilder,
                                                    showSearchBox: true,),
                                                dropdownDecoratorProps:
                                                    DropDownDecoratorProps(
                                                  dropdownSearchDecoration:
                                                      InputDecoration(
                                                    hintText:
                                                        "Search Mobile No",
                                                    contentPadding:
                                                        EdgeInsets.all(8.w),
                                                    isCollapsed: true,
                                                    hintStyle: kfDisplayTitleM
                                                        .copyWith(
                                                            letterSpacing: 0,),
                                                    border: InputBorder.none,
                                                  ),
                                                  baseStyle:
                                                      kfDisplayTitleSB.copyWith(
                                                          color: themeProvider
                                                              .cardColor,
                                                          letterSpacing: -0.3,),
                                                ),
                                                onChanged:
                                                    (Customer? user) async {
                                                  customerProvider
                                                      .setCustomer(user!);

                                                  if (customerProvider
                                                          .selectedCustomer!
                                                          .customerId ==
                                                      "00") {
                                                    guestNameController.text =
                                                        "";
                                                    mobileNoController.text =
                                                        "";
                                                    guestNamePopupController
                                                        .text = "";
                                                    mobileNoPopupController
                                                        .text = "";
                                                    emailIdPopupController
                                                        .text = "";
                                                    _addCustomerDialog();
                                                  } else {
                                                    mobileNoController
                                                        .text = customerProvider
                                                            .selectedCustomer!
                                                            .mobileNo ??
                                                        "";
                                                  }
                                                },
                                              ),),
                                            ),),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (selectedAttendant != null) ...[
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 24.w, top: 24.h, right: 24.w,),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Email ID',
                                            style: kfDisplayTitleSB.copyWith(
                                                color: themeProvider.cardColor,),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(
                                                top: 8.h, right: 8.w,),
                                            child: Container(
                                                height: 60.h,
                                                width: 286.w,
                                                color: themeProvider
                                                    .colorScheme.surface,
                                                child: Center(
                                                  child: kTextInputField(
                                                      cursorColour: themeProvider
                                                          .secondaryHeaderColor,
                                                      controller:
                                                          emailIdController,

                                                      enabled: false,
                                                      enabledColor:
                                                          themeProvider
                                                              .primaryColor,
                                                      fillColor: themeProvider
                                                          .colorScheme.surface,
                                                      titleStyle: kfDisplayTitleM
                                                          .copyWith(
                                                              color: themeProvider
                                                                  .cardColor,),
                                                      title: _isTextEmpty
                                                          ? ''
                                                          : 'Enter email ID here',),
                                                ),),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              Padding(
                                padding: EdgeInsets.only(left: 24.w, top: 24.h),
                                child: RichText(
                                  text: TextSpan(
                                    text: data.networkStatus == true
                                        ? ' Choose table '
                                        : "Enter table Number ",
                                    style: kfDisplayTitleSB.copyWith(
                                        fontSize: 14.sp,
                                        color: themeProvider.cardColor,),
                                    children: <TextSpan>[
                                      TextSpan(
                                          text: '*',
                                          style: kfDisplayTitleSB.copyWith(
                                              fontSize: 15.sp,
                                              color: Colors.red,),),
                                    ],
                                  ),
                                ),
                              ),
                              if (data.networkStatus == true)
                                _tableSection()
                              else
                                Padding(
                                  padding: EdgeInsets.only(
                                      top: 16.h,
                                      right: 8.w,
                                      left: 24.w,
                                      bottom: 24.h,),
                                  child: Container(
                                      height: 60.h,
                                      width: 286.w,
                                      color: themeProvider.scaffoldBackgroundColor,
                                      child: Center(
                                        child: kTextInputField(
                                            cursorColour: themeProvider
                                                .secondaryHeaderColor,
                                            inputFormatters: [
                                              LengthLimitingTextInputFormatter(
                                                  4,),
                                            ],
                                            controller: tableNumberController,

                                            enabledColor:
                                                themeProvider.primaryColor,
                                            fillColor:
                                                themeProvider.scaffoldBackgroundColor,
                                            titleStyle:
                                                kfDisplayTitleM.copyWith(
                                                    color: themeProvider
                                                        .cardColor,),
                                            title: _isTextEmpty
                                                ? ''
                                                : 'Enter table number here',),
                                      ),),
                                ),
                              Padding(
                                padding: EdgeInsets.only(
                                    top: data.networkStatus == true ? 50.h : 0,),
                                child: Divider(
                                  height: 0,
                                  color: themeProvider.secondaryHeaderColor,
                                  thickness: .5,
                                ),
                              ),
                              Visibility(
                                visible: isVisible,
                                child: Text(
                                  guestNameErrorMessage != ""
                                      ? '* $guestNameErrorMessage'
                                      : peopleCountErrorMessage != ""
                                          ? '* $peopleCountErrorMessage'
                                          : '* $tableErrorMessage',
                                  style:
                                      kfSmallTitleR.copyWith(color: Colors.red),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding:
                                        EdgeInsets.only(right: 24.w, top: 5.h),
                                    child: isLoading
                                        ? CircularProgressIndicator(
                                            color: themeProvider
                                                .secondaryHeaderColor,
                                            strokeWidth: 3,
                                          )
                                        : SizedBox(
                                            height: 60.h,
                                            width: 122.w,
                                            child: kSolidButton(
                                                onPress: () async {
                                                  if (customerProvider
                                                          .selectedCustomer!
                                                          .customerId ==
                                                      "00") {
                                                    setState(() {
                                                      isVisible = true;
                                                      guestNameErrorMessage =
                                                          "Select guest name ";
                                                    });
                                                    return;
                                                  } else {
                                                    guestNameErrorMessage = "";
                                                  }
                                                  if (peopleCountController
                                                      .text.isEmpty) {
                                                    setState(() {
                                                      isVisible = true;
                                                      peopleCountErrorMessage =
                                                          "Enter total number of people ";
                                                    });
                                                    return;
                                                  } else {
                                                    peopleCountErrorMessage =
                                                        "";
                                                  }

                                                  if (data.networkStatus ==
                                                      false) {
                                                    Navigator.of(context).pop();
                                                    SnackbarService.showSnackbar(
                                                        message: "No internet!",
                                                        backgroundColor:
                                                            Colors.red,
                                                        textColor: themeProvider
                                                            .cardColor,
                                                        width: 700.w,);

                                                  } else {
                                                    if (selectedTablesInFloors
                                                        .isEmpty) {
                                                      setState(() {
                                                        isVisible = true;
                                                        tableErrorMessage =
                                                            "Choose table to proceed";
                                                      });
                                                    } else {
                                                      final currentContext = context;
                                                      final result =
                                                          await savePOSOrder();
                                                      if (!context.mounted) return;
                                                      if (result) {
                                                        if (!context.mounted) return;
                                                        Provider.of<OrdersProvider>(
                                                                currentContext,
                                                                listen: false,)
                                                            .fetchAndStoreCompleteData(
                                                                currentContext,);

                                                        Provider.of<UserProvider>(
                                                                currentContext,
                                                                listen: false,)
                                                            .changeIndex(uProvider
                                                                    .tablist
                                                                    .contains(
                                                                        Rights
                                                                            .order,)
                                                                ? uProvider
                                                                    .tablist
                                                                    .indexOf(Rights
                                                                        .order,)
                                                                : 0,);
                                                        Navigator.of(currentContext).pop();
                                                      }
                                                    }
                                                  }
                                                },
                                                backgroundColor: themeProvider
                                                    .secondaryHeaderColor,
                                                suffixIcon: Padding(
                                                  padding: EdgeInsets.only(
                                                      right: 8.w,),
                                                  child: Icon(
                                                    Icons.arrow_forward,
                                                    size: 15.sp,
                                                    color: themeProvider
                                                        .colorScheme.surface,
                                                  ),
                                                ),
                                                titleStyle: TextStyle(
                                                    color: themeProvider
                                                        .colorScheme.surface,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14.sp,),
                                                title: 'Continue',),
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },),),
                ),
              ),
            ),
          );
        },);
  }

  Widget _tableSection() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return floors.isEmpty
        ? const SizedBox()
        : Container(
            height: 208.h,
            padding: EdgeInsets.only(top: 16.h),
            child: DefaultTabController(
              length: floors.length,
              initialIndex: 0,
              child: StickyHeader(
                  header: SizedBox(
                    child: TabBar(
                      controller: tablesTabController,
                      isScrollable: true,
                      unselectedLabelColor:
                          themeProvider.scaffoldBackgroundColor,
                      unselectedLabelStyle: kfDisplayTitleM.copyWith(
                          color: themeProvider.scaffoldBackgroundColor,),
                      labelStyle: kfBodyTitleM.copyWith(
                          color: themeProvider.secondaryHeaderColor,),
                      labelColor: themeProvider.secondaryHeaderColor,
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorColor: themeProvider.secondaryHeaderColor,
                      tabs: floors
                          .map((floor) => Text(
                                " ${floor.area ?? ''}",
                              ),)
                          .toList(),
                      onTap: (index) async {
                        await fetchTablesInRows(floors[index].area!);

                      },
                    ),
                  ),
                  content: tableList(),),
            ),);
  }

  Widget tableList() {
    return SizedBox(
      height: MediaQuery.of(context).size.height - 150,
      child: Padding(
        padding: EdgeInsets.only(top: 16.w, left: 24.w),
        child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: tablesTabController,
            children: floors.map((data) {
              return tableGridview(data.count);
            }).toList(),),
      ),
    );
  }

  Widget tableGridview(int count) {
    return tablesInFloors.isEmpty
        ? Container()
        : GridView.builder(
            physics: const ScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,

                mainAxisSpacing: 20.w,
                crossAxisSpacing: 20.h,
                childAspectRatio: 1.5,),
            itemCount: count,
            itemBuilder: (context, int index) {
              return GestureDetector(
                  onTap: tablesInFloors[index].tobeLocked == true
                      ? () {

                          setState(() {
                            isVisible = true;
                            tableErrorMessage =
                                "Table ${tablesInFloors[index].tableNo} is fully occupied. Please choose an available table.";
                          });
                        }
                      : () async {
                          setState(() {
                            tablesInFloors[index].isSelectedTable =
                                !tablesInFloors[index].isSelectedTable;

                            isVisible = false;
                            tableErrorMessage = "";
                          });

                          if (tablesInFloors[index].isSelectedTable == true) {
                            selectedTablesInFloors.add(tablesInFloors[index]);
                          } else {
                            selectedTablesInFloors
                                .remove(tablesInFloors[index]);
                          }
                          await fetchTablesInRows(tablesInFloors[index].area);
                        },
                  child: gridTableCard(tablesInFloors[index], context),);
            },);
  }

  Widget _customerPopupItemBuilder(
    BuildContext context,
    Customer? item,
    bool isSelected,
  ) {
    return CustomerPopupItem.builder(context, item, isSelected);
  }

  Future<dynamic> _addCustomerDialog({bool isEdit = false}) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Builder(builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
              title: Row(
                children: [
                  Text(
                    isEdit ? "Edit Customer" : "Add Customer",
                    style: kfDisplayTitleSB.copyWith(
                        fontSize: 16.sp, color: themeProvider.cardColor,),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: SvgPicture.asset(
                      'assets/svg/close-square.svg',
                      width: 40.w,
                      height: 40.h,
                    ),
                  ),
                ],
              ),
              backgroundColor: themeProvider.shadowColor,
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: "Customer name ",
                        style: kfDisplayTitleSB.copyWith(
                            fontSize: 14.sp, color: themeProvider.cardColor,),
                        children: <TextSpan>[
                          TextSpan(
                              text: '*',
                              style: kfDisplayTitleSB.copyWith(
                                  fontSize: 15.sp, color: Colors.red,),),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Container(
                          height: 60.h,
                          width: 286.w,
                          color: themeProvider.scaffoldBackgroundColor,
                          child: Center(
                            child: kTextInputField(
                                controller: guestNamePopupController,
                                cursorColour:
                                    themeProvider.secondaryHeaderColor,
                                fillColor: themeProvider.scaffoldBackgroundColor,
                                enabledColor: themeProvider.primaryColor,
                                titleStyle: kfDisplayTitleM.copyWith(
                                    color: themeProvider.cardColor,),
                                title: 'Enter Customer name',),
                          ),),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: RichText(
                        text: TextSpan(
                          text: "Mobile number ",
                          style: kfDisplayTitleSB.copyWith(
                              fontSize: 14.sp, color: themeProvider.cardColor,),
                        ),
                      ),
                    ),
                    Container(
                        height: 60.h,
                        width: 286.w,
                        color: themeProvider.scaffoldBackgroundColor,
                        child: Center(
                          child: kTextInputField(
                              controller: mobileNoPopupController,
                              cursorColour: themeProvider.secondaryHeaderColor,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(15),
                              ],
                              keyboard: TextInputType.number,
                              fillColor: themeProvider.scaffoldBackgroundColor,
                              enabledColor: themeProvider.primaryColor,
                              titleStyle: kfDisplayTitleM.copyWith(
                                  color: themeProvider.cardColor,),
                              title: 'Enter Mobile number',),
                        ),),
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: RichText(
                        text: TextSpan(
                          text: "Email ",
                          style: kfDisplayTitleSB.copyWith(
                              fontSize: 14.sp, color: themeProvider.cardColor,),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Container(
                          height: 60.h,
                          width: 286.w,
                          color: themeProvider.scaffoldBackgroundColor,
                          child: Center(
                            child: kTextInputField(
                                controller: emailIdPopupController,
                                cursorColour:
                                    themeProvider.secondaryHeaderColor,
                                fillColor: themeProvider.scaffoldBackgroundColor,
                                enabledColor: themeProvider.primaryColor,
                                titleStyle: kfDisplayTitleM.copyWith(
                                    color: themeProvider.cardColor,),
                                title: 'Enter Email Id',),
                          ),),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                context.watch<CustomerProvider>().isLoading
                    ? CircularProgressIndicator(
                        color: themeProvider.secondaryHeaderColor,
                        strokeWidth: 3,
                      )
                    : SizedBox(
                        height: 50.h,
                        width: 100.w,
                        child: kSolidButton(
                            backgroundColor: themeProvider.secondaryHeaderColor,
                            onPress: () async {
                              await addCustomer(isEdit: isEdit);
                            },
                            titleStyle: TextStyle(
                                color: themeProvider.scaffoldBackgroundColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,),
                            title: 'Save',),
                      ),
              ],);
        },);
      },),
    );
  }
}
