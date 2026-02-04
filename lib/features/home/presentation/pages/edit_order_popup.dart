import 'dart:convert';
import 'dart:ui';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/customers/customers.dart' show Customer;
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/customers/customers.dart' show StaffDetails;
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/features/customers/customers.dart' show CustomerProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show NetworkProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:provider/provider.dart';
import 'package:sticky_headers/sticky_headers.dart';
import 'package:http/http.dart' as http;

import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns;

class EditOrderPopup extends StatefulWidget {
  const EditOrderPopup(
      {super.key,
      this.tables,
      this.floors,
      required this.orderData,
      required this.ordertype,});
  final List<TableModel>? tables;
  final List<TableModel>? floors;
  final Orders? orderData;
  final int ordertype;
  @override
  State<EditOrderPopup> createState() => _EditOrderPopupState();
}

enum OrderType { dineIn, takeAway, delivery }

class _EditOrderPopupState extends State<EditOrderPopup>
    with TickerProviderStateMixin {

  TextEditingController guestNameController = TextEditingController();
  TextEditingController peopleCountController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailIdController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController tableNumberController = TextEditingController();
  TextEditingController codeController = TextEditingController();

  TextEditingController guestNamePopupController = TextEditingController();
  TextEditingController mobileNoPopupController = TextEditingController();
  TextEditingController emailIdPopupController = TextEditingController();

  String guestNameErrorMessage = "";
  String tableErrorMessage = "";
  String peopleCountErrorMessage = "";
  Orders? createdOrder;
  Orders? orderData;
  StaffDetails? selectedAttendant;
  List<TableModel> tables = [];
  List<TableModel> floors = [];
  List<TableModel> tablesInFloors = [];
  List<TableModel> selectedTablesInFloors = [];
  int floorIndexSelected = 0;
  int? orderType;
  TabController? tablesTabController;
  OrderType? orderTypeSwitch;
  String selectedMode = "";
  bool isVisible = false;
  bool isLoading = false;
  @override
  void initState() {
    super.initState();

    tablesTabController =
        TabController(length: widget.floors?.length ?? 0, vsync: this);
    tables = widget.tables ?? [];
    floors = widget.floors ?? [];
    orderType = widget.ordertype;
    orderData = widget.orderData;
    selectedTablesInFloors = [];
    fetchDatas();
  }

  Future<void> fetchDatas() async {
    setOrderType();

    setTabLength();
    await unselectTables();
    setControllerValues();

    await fetchCustomers();
  }

  void setOrderType() {
    if (orderType == 1) {
      orderTypeSwitch = OrderType.dineIn;
    } else if (orderType == 2) {
      orderTypeSwitch = OrderType.takeAway;
    } else {
      orderTypeSwitch = OrderType.delivery;
    }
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
      tables.every((element) => element.isSelectedTable = false);
      tablesInFloors.every((element) => element.isSelectedTable = false);
    });
    await fetchTables();
  }

  Future<void> fetchTables() async {
    if (floors.isNotEmpty) {
      await fetchTablesInRows(floors[floorIndexSelected].area);
      setState(() {});
    }
  }

  Future<void> fetchTablesInRows(String? floorNo) async {
    tablesInFloors = [];
    List<Orders> ordersList = await OrdersDao().queryAllRows();
    ordersList =
        ordersList.where((element) => element.tableNo.isNotEmpty).toList();

    tables.every((element) {
      if (element.tobeLocked == true) {
        element.tobeLocked = false;
      }
      return true;
    });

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

  Future<void> fetchCustomers() async {
    final customerProvider = context.read<CustomerProvider>();
    await customerProvider.fetchCustomers(context,
        isInitial: orderData != null ? false : true, orderData: orderData,);
  }

  void setControllerValues() {
    final uProvider = context.read<UserProvider>();
    if (orderData != null) {
      peopleCountController.text = (orderData?.paxCount?.toString() ?? "");
      guestNameController.text = (orderData?.customerName ?? "") as String;
      mobileNoController.text = (orderData?.mobileNo ?? "") as String;
      emailIdController.text = (orderData?.email ?? "") as String;
      if (orderData?.invoiceTypeId == "30") {
        addressController.text = (orderData?.email ?? "") as String;
      } else {
        addressController.text = "";
      }

      codeController.text = "";

      selectedMode = (orderData?.mode ?? kDeliveryModes[0]);

      if (orderData?.staffId != null) {
        for (final element in uProvider.staffDetails) {
          if (element.staffId.toString() == orderData?.staffId.toString()) {
            selectedAttendant = element;
          }
        }
      } else if (uProvider.staffDetails.isNotEmpty) {
        selectedAttendant = uProvider.staffDetails.first;
      }
      if (orderData?.floorNo != null && orderData!.floorNo != null && orderData!.floorNo!.isNotEmpty) {
        int floorIndex = 0;
        for (final TableModel element in floors) {
          if (element.area == orderData!.floorNo) {
            floorIndexSelected = floorIndex;
          }
          floorIndex++;
        }

        if (!orderData!.floorNo!.contains(',')) {
          tables.every((element) {
            if (element.isSelectedTable == true) {
              element.isSelectedTable = false;
            }
            return true;
          });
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
          for (final TableModel element in tables) {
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
      }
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

  Future<void> editOrder() async {
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    guestNameErrorMessage = "";
    peopleCountErrorMessage = "";
    if (customerProvider.selectedCustomer?.customerId == "00") {
      setState(() {
        isVisible = true;
        guestNameErrorMessage = "Select guest name ";
      });
      return;
    }
    if (peopleCountController.text.isEmpty &&
        orderTypeSwitch == OrderType.dineIn) {
      setState(() {
        isVisible = true;
        peopleCountErrorMessage = "Enter total number of people ";
      });
      return;
    }
    if (selectedTablesInFloors.isEmpty && orderTypeSwitch == OrderType.dineIn) {
      setState(() {
        isVisible = true;
        tableErrorMessage = "Choose table to proceed";
      });
      return;
    }

    final result = await savePOSOrder();
    if (!mounted) return;
    if (result as bool) {
      Provider.of<UserProvider>(context, listen: false).changeIndex(
          uProvider.tablist.contains(Rights.order)
              ? uProvider.tablist.indexOf(Rights.homescreen)
              : 0,);
      Navigator.of(context).pop();
    }
  }

  Future<dynamic> savePOSOrder() async {
    final contextForUse = context;
    final contextForProvider = context;
    final contextForSave = context;
    final contextForFetch = context;
    final contextForInsert = context;
    final contextForInsert2 = context;
    final userProvider = Provider.of<UserProvider>(contextForUse, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(contextForUse, listen: false);
    setState(() {
      isLoading = true;
    });

    final originalOrder = orderData!;

    originalOrder.customerId = customerProvider.selectedCustomer!.customerId;
    originalOrder.customerName =
        customerProvider.selectedCustomer!.customerName;
    originalOrder.mobileNo = mobileNoController.text.trim();
    originalOrder.email = orderTypeSwitch != OrderType.dineIn
        ? addressController.text.trim()
        : emailIdController.text.trim();
    originalOrder.invoiceTypeId = orderTypeSwitch == OrderType.dineIn
        ? "10"
        : orderTypeSwitch == OrderType.takeAway
            ? "20"
            : "30";
    originalOrder.paxCount = orderTypeSwitch == OrderType.dineIn
        ? int.tryParse(peopleCountController.text.trim()) ?? 0
        : 0;
    if (orderTypeSwitch == OrderType.dineIn) {
      originalOrder.tableNo = selectedTablesInFloors
          .map((e) => e.tableNo)
          .toList()
          .join(',')
          .toString();
      originalOrder.floorNo = selectedTablesInFloors
          .map((e) => e.area)
          .toList()
          .join(',')
          .toString();
      originalOrder.tableMasterId = (selectedTablesInFloors.isNotEmpty
          ? selectedTablesInFloors.first.tableMasterId
          : originalOrder.tableMasterId) as int?;
    } else {
      originalOrder.tableNo = "";
      originalOrder.floorNo = "";
      originalOrder.tableMasterId = 0;
    }
    originalOrder.staffId = selectedAttendant?.staffId.toString();

    List<OrderLine> lines = [];
    if (orderData != null) {
      if (!context.mounted) return;
      lines = await contextForProvider.read<OrdersProvider>().mergeOrderLineWithAddOns(
          originalOrder,
          forVoid: false,);
    }
    if (orderTypeSwitch == OrderType.takeAway) {
      setState(() {
        emailIdController.text = "";
        peopleCountController.text = "";
        addressController.text = "";
        mobileNoController.text = "";
        codeController.text = "";
      });
    } else if (orderTypeSwitch == OrderType.delivery) {
      setState(() {
        peopleCountController.text = "";
      });
    }

    final body = {
      "salesInvoiceId": originalOrder.salesInvoiceId ?? 0,
      "proformaInvoiceId": originalOrder.proformaInvoiceId ?? 0,
      "quoteId": originalOrder.quoteId ?? 0,
      "companyId": userProvider.userData.companyid ?? 0,
      "paxCount": originalOrder.paxCount ?? 0,
      "tableMasterId": originalOrder.tableMasterId ?? 0,
      "invoiceNo": originalOrder.invoiceNo ?? "",
      "customerName": originalOrder.customerName,
      "customerId": originalOrder.customerId,
      "customerContactId": originalOrder.customerContactId,
      "notes": originalOrder.notes,
      "invoiceTypeId": int.tryParse(originalOrder.invoiceTypeId ?? "0"),
      "voucherId": originalOrder.voucherId,
      "paymentTermId": originalOrder.paymentTermId,
      "dueOn": originalOrder.dueOn,
      "invoiceDate": originalOrder.invoiceDate,
      "bankId": originalOrder.bankId,
      "exRate": originalOrder.exRate ?? 1,
      "currencyId": originalOrder.currencyId ?? 0,
      "isPosted": originalOrder.isPosted ?? false,
      "isCreditNote": originalOrder.isCreditNote ?? false,
      "isCollected": originalOrder.isCollected ?? false,
      "isActive": originalOrder.isActive ?? true,
      "isRevised": originalOrder.isRevised ?? false,
      "revisionNo": originalOrder.revisionNo ?? 0,
      "amount": double.tryParse(originalOrder.amount ?? '0'),
      "taxAmount": double.tryParse(originalOrder.taxAmount),
      "discount": originalOrder.discount ?? 0,
      "discountPerc": originalOrder.discountPerc ?? 0,
      "discountedAmount": originalOrder.discountedAmount ?? 0,
      "collectedAmount": originalOrder.collectedAmount ?? 0,
      "creditnoteAmount": originalOrder.creditnoteAmount ?? 0,
      "tipAmount": originalOrder.tipAmount ?? 0,
      "netAmount": double.tryParse(originalOrder.netAmount),
      "createdBy": originalOrder.createdBy ?? userProvider.user.userId,
      "createdOn": originalOrder.createdOn ?? DateTime.now().toIso8601String(),
      "modifiedBy": userProvider.user.userId,
      "modifiedOn": DateTime.now().toIso8601String(),
      "message": "",
      "totalRecords": 0,
      "pOSSale": {
        "posSaleId": originalOrder.salesInvoiceId ?? 0,
        "tableMasterId": originalOrder.tableMasterId,
        "salesInvoiceId": originalOrder.salesInvoiceId ?? 0,
        "companyId": userProvider.userData.companyid,
        "paxCount": originalOrder.paxCount,
        "isCompleted": true,
        "isActive": true,
        "createdBy": originalOrder.createdBy ?? userProvider.userData.userId,
        "createdOn":
            originalOrder.createdOn ?? DateTime.now().toIso8601String(),
        "modifiedBy": userProvider.user.userId,
        "kotNo": "string",
        "voidNo": "string",
        "kot": "string",
        "modifiedOn": DateTime.now().toIso8601String(),
      },
      "salesInvoiceLines": List<dynamic>.from(lines.map((x) => x.toJson())),
    };

    if (!context.mounted) return false;
    final ordersProvider = Provider.of<OrdersProvider>(contextForProvider, listen: false);
    if (!context.mounted) return false;
    final http.Response res =
        await ordersProvider.savePOSOrder(body, contextForSave);
    if (!context.mounted) return false;
    if (res.statusCode == 200) {
      if (!context.mounted) return false;
      final totalOrders =
          await ordersProvider.fetchSingleOrderFromServer(
                  contextForFetch, res.body, userProvider.userData.companyid!,);
      if (!context.mounted) return false;
      final Orders createdOrder =
          Orders.fromMapFromServer(jsonDecode(totalOrders.body) as Map<String, dynamic>);
      await OrdersDao()
          .deleteSingleOrder(orderData?.salesInvoiceId.toString() ?? '');
      if (!context.mounted) return false;
      await OrdersDao().insertOrUpdateForFetching(createdOrder, contextForInsert);

      if (createdOrder.salesInvoiceLines != null) {
        for (var orderLine in createdOrder.salesInvoiceLines!) {
          await OrderLineDao().insertOrUpdateForFetching(orderLine);
        }
      }

      if (createdOrder.salesInvoiceLines != null &&
          createdOrder.salesInvoiceLines!.isNotEmpty) {
        for (var orderLine in createdOrder.salesInvoiceLines!) {
          if (orderLine.addOn != null && orderLine.addOn!.isNotEmpty) {
            for (PosAddOns addon in orderLine.addOn!) {
              await PosAddOnsDao().insertOrUpdateForFetching(addon);
            }
          }
        }
      }
      if (createdOrder.messageId == "20") {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: createdOrder.message as String?,
            duration: const Duration(seconds: 3),
            );
        setState(() {
          isLoading = false;
        });
        return false;
      } else {
        if (orderData?.salesInvoiceId != null) {
          if (!context.mounted) return false;
          await OrdersDao().insertOrUpdateForFetching(createdOrder, contextForInsert2);
        } else {
          if (!context.mounted) return false;
          await OrdersDao().insertOrders(createdOrder, contextForInsert2);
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

  @override
  Widget build(BuildContext context) {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    return SingleChildScrollView(
        child: Form(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Align(
          alignment: Alignment.center,
          child: Material(
            color: themeProvider.shadowColor,
            child: Consumer<NetworkProvider>(
              builder: (context, data, child) {
                return SizedBox(
                    height: orderTypeSwitch == OrderType.dineIn
                        ? height
                        : orderTypeSwitch == OrderType.delivery
                            ? height * .8
                            : height * .5,
                    width: width * .7,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                              left: 25.sw, top: 25.sh, right: 25.sw,),
                          child: Row(
                            children: [
                              Text(
                                'Enter Details',
                                style: TextStyle(
                                    color: themeProvider.secondaryHeaderColor,
                                    fontSize: 22.sf,
                                    fontWeight: FontWeight.w500,),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).pop();
                                },
                                child: SvgPicture.asset(
                                  'assets/svg/close-square.svg',
                                  width: 40.sw,
                                  height: 40.sh,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: themeProvider.secondaryHeaderColor,
                          thickness: .5,
                          height: 0,
                        ),
                        Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 0.sh, right: 24.sw,),
                            child: RadioGroup<OrderType>(
                              groupValue: orderTypeSwitch,
                              onChanged: (OrderType? value) {
                                setState(() {
                                  orderTypeSwitch = value;
                                });
                                if (orderTypeSwitch == OrderType.dineIn) {
                                  emailIdController.text =
                                      context.read<CustomerProvider>().selectedCustomer?.emailId ??
                                          "";
                                  mobileNoController.text =
                                      context.read<CustomerProvider>().selectedCustomer?.mobileNo ??
                                          "";
                                }
                                if (orderTypeSwitch == OrderType.delivery) {
                                  mobileNoController.text =
                                      context.read<CustomerProvider>().selectedCustomer?.mobileNo ??
                                          "";
                                }
                              },
                              child: Row(children: [
                                radioTiles(
                                    title: "DineIn", type: OrderType.dineIn,),
                                radioTiles(
                                    title: "TakeAway", type: OrderType.takeAway,),
                                radioTiles(
                                    title: "Delivery", type: OrderType.delivery,),
                              ],),
                            ),),
                        Padding(
                          padding: EdgeInsets.only(
                              left: 24.sw, top: 0.sh, right: 24.sw,),
                          child: Row(
                            children: [
                              if (selectedAttendant != null) ...[
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Attendant',
                                      style: kfDisplayTitleSB.copyWith(
                                          color: themeProvider.cardColor,),
                                    ),
                                    Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.sh, right: 32.sw,),
                                        child: Container(
                                            width: 286.sw,
                                            height: 60.sh,
                                            padding: EdgeInsets.symmetric(
                                                vertical: 5.sh,
                                                horizontal: 5.sw,),
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: themeProvider
                                                        .primaryColor,),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(3.5),),
                                                color: themeProvider
                                                    .colorScheme.surface,

                                                ),
                                            child: DropdownButtonHideUnderline(
                                              child: Theme(
                                                data:
                                                    Theme.of(context).copyWith(
                                                  canvasColor: themeProvider
                                                      .colorScheme.surface,
                                                ),
                                                child: DropdownButton<
                                                    StaffDetails>(
                                                  value: selectedAttendant,
                                                  hint: const Text(
                                                      'Select Attendant',),
                                                  onChanged: (newVal) async {
                                                    setState(() {
                                                      selectedAttendant =
                                                          newVal!;
                                                    });
                                                  },
                                                  icon: SizedBox(
                                                      width: 12.sw,
                                                      height: 12.sh,
                                                      child: SvgPicture.asset(
                                                          'assets/svg/dropdown-icon.svg',),),
                                                  items: uProvider.staffDetails
                                                      .map<
                                                              DropdownMenuItem<
                                                                  StaffDetails>>(
                                                          (data) {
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
                                                                      color: themeProvider
                                                                          .cardColor,),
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
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      headers(
                                          title: "Guest name ",
                                          isRequired: true,),
                                      if (customerProvider
                                              .selectedCustomer?.customerId !=
                                          "00") ...[
                                        SizedBox(width: 50.sw),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(50, 10),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          onPressed: () async {
                                            if (customerProvider
                                                    .selectedCustomer!
                                                    .customerId !=
                                                "00") {
                                              guestNamePopupController.text =
                                                  customerProvider
                                                      .selectedCustomer!
                                                      .customerName!;

                                              mobileNoPopupController.text =
                                                  customerProvider
                                                          .selectedCustomer!
                                                          .mobileNo ??
                                                      "";
                                              emailIdPopupController.text =
                                                  customerProvider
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
                                        top: 8.sh, right: 32.sw,),
                                    child: Container(
                                        height: 60.sh,
                                        width: 286.sw,
                                        color: themeProvider.scaffoldBackgroundColor,
                                        child: Center(
                                          child: DropdownSearch<Customer>(
                                              asyncItems:
                                                  (String filter) async {
                                                return customerProvider
                                                    .customers;
                                              },
                                              selectedItem: context
                                                  .watch<CustomerProvider>()
                                                  .selectedCustomer,
                                              itemAsString: (Customer u) =>
                                                  "${u.customerName} ${u.mobileNo ?? ""}",
                                              compareFn: (i, s) =>
                                                  (i.customerId) ==
                                                  (s.customerId),
                                              popupProps: PopupProps.menu(
                                                  showSelectedItems: true,
                                                  isFilterOnline: false,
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
                                                  hintText: "Add Customer",
                                                  contentPadding:
                                                      EdgeInsets.all(8.sw),

                                                  isCollapsed: true,
                                                  hintStyle:
                                                      kfDisplayTitleM.copyWith(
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
                                                  guestNameController.text = "";
                                                  mobileNoController.text = "";
                                                  emailIdController.text = "";
                                                  guestNamePopupController
                                                      .text = "";
                                                  mobileNoPopupController.text =
                                                      "";
                                                  emailIdPopupController.text =
                                                      "";
                                                  _addCustomerDialog();
                                                } else {
                                                  mobileNoController.text =
                                                      customerProvider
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
                            ],
                          ),
                        ),
                        Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 20.sh, right: 24.sw,),
                            child: Row(children: [
                              Visibility(
                                visible: orderTypeSwitch == OrderType.dineIn,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    headers(
                                        title: "No. of people ",
                                        isRequired: true,),
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top: 8.sh, right: 8.sw,),
                                      child: Container(
                                          height: 60.sh,
                                          width: 286.sw,
                                          color: themeProvider.scaffoldBackgroundColor,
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
                                                keyboard: TextInputType.number,
                                                enabledColor:
                                                    themeProvider.primaryColor,
                                                controller:
                                                    peopleCountController,
                                                fillColor: themeProvider
                                                    .colorScheme.surface,
                                                titleStyle:
                                                    kfDisplayTitleM.copyWith(
                                                        color: themeProvider
                                                            .cardColor,),
                                                title:
                                                    'Enter total no. of people',),
                                          ),),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: orderTypeSwitch == OrderType.dineIn,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(top: 8.sh, left: 32.sw),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Email ID',
                                        style: kfDisplayTitleSB.copyWith(
                                            color: themeProvider.cardColor,),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.sh, right: 8.sw,),
                                        child: Container(
                                            height: 60.sh,
                                            width: 286.sw,
                                            color:
                                                themeProvider.scaffoldBackgroundColor,
                                            child: Center(
                                              child: kTextInputField(
                                                  cursorColour: themeProvider
                                                      .secondaryHeaderColor,
                                                  controller: emailIdController,

                                                  enabled: false,
                                                  enabledColor: themeProvider
                                                      .primaryColor,
                                                  fillColor: themeProvider
                                                      .colorScheme.surface,
                                                  titleStyle:
                                                      kfDisplayTitleM.copyWith(
                                                          color: themeProvider
                                                              .cardColor,),
                                                  title: 'Enter email ID here',),
                                            ),),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],),),
                        Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 20.sh, right: 24.sw,),
                            child: Row(children: [
                              Visibility(
                                visible: orderTypeSwitch == OrderType.dineIn ||
                                    orderTypeSwitch == OrderType.delivery,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    headers(
                                      title: "Mobile number ",
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top: 8.sh, right: 8.sw,),
                                      child: Container(
                                          height: 60.sh,
                                          width: 286.sw,
                                          color: themeProvider.scaffoldBackgroundColor,
                                          child: Center(
                                            child: kTextInputField(
                                                controller: mobileNoController,
                                                inputFormatters: [
                                                  LengthLimitingTextInputFormatter(
                                                      15,),
                                                ],
                                                enabled: false,
                                                cursorColour: themeProvider
                                                    .secondaryHeaderColor,
                                                keyboard: TextInputType.number,
                                                fillColor: themeProvider
                                                    .colorScheme.surface,
                                                enabledColor:
                                                    themeProvider.primaryColor,
                                                titleStyle:
                                                    kfDisplayTitleM.copyWith(
                                                        color: themeProvider
                                                            .cardColor,),
                                                title:
                                                    'Enter mobile number here',),
                                          ),),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: orderTypeSwitch == OrderType.delivery,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(top: 8.sh, left: 32.sw),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      headers(
                                        title: "Address ",
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.sh, right: 8.sw,),
                                        child: Container(
                                            height: 60.sh,
                                            width: 286.sw,
                                            color:
                                                themeProvider.scaffoldBackgroundColor,
                                            child: Center(
                                              child: kTextInputField(
                                                  cursorColour: themeProvider
                                                      .secondaryHeaderColor,
                                                  controller: addressController,

                                                  enabledColor: themeProvider
                                                      .primaryColor,
                                                  fillColor: themeProvider
                                                      .colorScheme.surface,
                                                  titleStyle:
                                                      kfDisplayTitleM.copyWith(
                                                          color: themeProvider
                                                              .cardColor,),
                                                  title: 'Enter Address here',),
                                            ),),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],),),
                        if (orderTypeSwitch != OrderType.dineIn)
                          Padding(
                              padding: EdgeInsets.only(
                                  left: 24.sw, top: 24.sh, right: 24.sw,),
                              child: Row(children: [

                                Visibility(
                                  visible:
                                      orderTypeSwitch == OrderType.delivery,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 8.sh),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        headers(
                                          title: 'Code',
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 8.sh, right: 32.sw,),
                                          child: Container(
                                              height: 60.sh,
                                              width: 286.sw,
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                              child: Center(
                                                child: kTextInputField(
                                                    cursorColour: themeProvider
                                                        .secondaryHeaderColor,
                                                    controller: codeController,
                                                    keyboard:
                                                        TextInputType.number,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      FilteringTextInputFormatter
                                                          .deny(RegExp(r'^0+')),
                                                    ],

                                                    enabledColor: themeProvider
                                                        .primaryColor,
                                                    fillColor: themeProvider
                                                        .colorScheme.surface,
                                                    titleStyle: kfDisplayTitleM
                                                        .copyWith(
                                                            color: themeProvider
                                                                .cardColor,),
                                                    title: 'Enter Code here',),
                                              ),),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],),),
                        Visibility(
                          visible: orderTypeSwitch == OrderType.dineIn,
                          child: Padding(
                              padding: EdgeInsets.only(
                                  left: 24.sw, top: 24.sh, right: 24.sw,),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    headers(
                                        title: 'Choose table',
                                        isRequired: true,),
                                    _tableSection(),
                                  ],),),
                        ),
                        Visibility(
                          visible: isVisible,
                          child: Padding(
                            padding: EdgeInsets.only(top: 8.sh),
                            child: Text(
                              guestNameErrorMessage != ""
                                  ? '* $guestNameErrorMessage'
                                  : peopleCountErrorMessage != "" &&
                                          orderTypeSwitch == OrderType.dineIn
                                      ? '* $peopleCountErrorMessage'
                                      : tableErrorMessage != "" &&
                                              orderTypeSwitch ==
                                                  OrderType.dineIn
                                          ? '* $tableErrorMessage'
                                          : '',
                              style: kfSmallTitleR.copyWith(color: Colors.red),
                            ),
                          ),
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding:
                                      EdgeInsets.only(right: 24.sw, top: 5.sh),
                                  child: isLoading
                                      ? CircularProgressIndicator(
                                          color: themeProvider
                                              .secondaryHeaderColor,
                                          strokeWidth: 3,
                                        )
                                      : SizedBox(
                                          height: 50.sh,
                                          width: 100.sw,
                                          child: kSolidButton(
                                              onPress: () async {
                                                await editOrder();
                                              },
                                              backgroundColor: themeProvider
                                                  .secondaryHeaderColor,
                                              suffixIcon: Padding(
                                                padding: EdgeInsets.only(
                                                    right: 8.sw,),
                                                child: Icon(
                                                  Icons.arrow_forward,
                                                  size: 15.sf,
                                                  color: themeProvider
                                                      .colorScheme.surface,
                                                ),
                                              ),
                                              titleStyle: TextStyle(
                                                  color: themeProvider
                                                      .colorScheme.surface,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.sf,),
                                              title: 'Continue',),),),
                            ],),
                      ],
                    ),);
              },
            ),
          ),
        ),
      ),
    ),);
  }

  Widget radioTiles({required String title, required OrderType type}) {
    return Expanded(
      child: RadioListTile<OrderType>(
        title: Text(title),
        value: type,
        contentPadding: const EdgeInsets.all(0),
        activeColor:
            context.read<ThemeProvider>().currentTheme.secondaryHeaderColor,
      ),
    );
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
                        fontSize: 16.sf, color: themeProvider.cardColor,),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: SvgPicture.asset(
                      'assets/svg/close-square.svg',
                      width: 40.sw,
                      height: 40.sh,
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
                            fontSize: 14.sf, color: themeProvider.cardColor,),
                        children: <TextSpan>[
                          TextSpan(
                              text: '*',
                              style: kfDisplayTitleSB.copyWith(
                                  fontSize: 15.sf, color: Colors.red,),),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 8.sh),
                      child: Container(
                          height: 60.sh,
                          width: 286.sw,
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
                      padding: EdgeInsets.only(top: 12.sh),
                      child: RichText(
                        text: TextSpan(
                          text: "Mobile number ",
                          style: kfDisplayTitleSB.copyWith(
                              fontSize: 14.sf, color: themeProvider.cardColor,),
                        ),
                      ),
                    ),
                    Container(
                        height: 60.sh,
                        width: 286.sw,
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
                      padding: EdgeInsets.only(top: 12.sh),
                      child: RichText(
                        text: TextSpan(
                          text: "Email ",
                          style: kfDisplayTitleSB.copyWith(
                              fontSize: 14.sf, color: themeProvider.cardColor,),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 8.sh),
                      child: Container(
                          height: 60.sh,
                          width: 286.sw,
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
                        height: 50.sh,
                        width: 100.sw,
                        child: kSolidButton(
                            backgroundColor: themeProvider.secondaryHeaderColor,
                            onPress: () async {
                              await addCustomer(isEdit: isEdit);
                            },
                            titleStyle: TextStyle(
                                color: themeProvider.scaffoldBackgroundColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sf,),
                            title: 'Save',),
                      ),
              ],);
        },);
      },),
    );
  }

  Widget headers({bool isRequired = false, required String title}) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return RichText(
      text: TextSpan(
        text: title,
        style: kfDisplayTitleSB.copyWith(
            fontSize: 14.sf, color: themeProvider.cardColor,),
        children: <TextSpan>[
          if (isRequired)
            TextSpan(
                text: '*',
                style: kfDisplayTitleSB.copyWith(
                    fontSize: 15.sf, color: Colors.red,),),
        ],
      ),
    );
  }

  Widget _customerPopupItemBuilder(
    BuildContext context,
    Customer? item,
    bool isSelected,
  ) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: !isSelected
          ? null
          : BoxDecoration(
              border: Border.all(color: themeProvider.secondaryHeaderColor),
              borderRadius: BorderRadius.circular(5),
              color: Colors.white,
            ),
      child: ListTile(
        selected: isSelected,
        selectedColor: themeProvider.secondaryHeaderColor,
        title: item?.mobileNo != null
            ? Text("${item?.customerName} (${item?.mobileNo})")
            : Text("${item?.customerName}"),
      ),
    );
  }

  Widget _tableSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return floors.isEmpty
        ? const SizedBox()
        : Container(
            height: 208.sh,
            padding: EdgeInsets.only(top: 4.sh),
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
        padding: EdgeInsets.only(top: 10.sw, left: 24.sw),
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

                mainAxisSpacing: 20.sw,
                crossAxisSpacing: 20.sh,
                childAspectRatio: 1.5,),
            itemCount: count,
            itemBuilder: (context, int index) {
              return GestureDetector(
                  onTap: tablesInFloors[index].tobeLocked == true
                      ? null
                      : () async {
                          setState(() {
                            tablesInFloors[index].isSelectedTable =
                                !tablesInFloors[index].isSelectedTable;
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

  Widget gridTableCard(TableModel item, BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return StatefulBuilder(builder: (context, setState) {
            return Container(
                padding:
                    EdgeInsets.symmetric(vertical: 12.sh, horizontal: 16.sw),

                decoration: BoxDecoration(
                    color: item.isSelectedTable
                        ? Colors.green.shade100
                        : themeProvider.primaryColor,
                    borderRadius: BorderRadius.circular(3),),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment
                          .spaceBetween, // ignore: prefer_const_literals_to_create_immutables
                      children: [
                        Expanded(
                          child: Text(
                            '${item.tableNo} / ${item.area}',
                            softWrap: false,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: kfBodyTitleM.copyWith(
                                color: themeProvider.scaffoldBackgroundColor,),
                          ),
                        ),
                        item.tobeLocked == true
                            ? Icon(
                                Icons.lock,
                                color: themeProvider.secondaryHeaderColor,
                              )
                            : item.isSelectedTable == true
                                ? SizedBox(
                                    width: 20.sw,
                                    height: 20.sh,
                                    child: SvgPicture.asset(
                                        'assets/svg/square-checkbox-selected.svg',),)
                                : SizedBox(
                                    width: 20.sw,
                                    height: 20.sh,
                                    child: SvgPicture.asset(
                                      'assets/svg/square-unselected.svg',
                                      colorFilter: ColorFilter.mode(themeProvider.primaryColorDark, BlendMode.srcIn),
                                    ),),
                      ],
                    ),
                    const Spacer(),
                    Text('Available :${item.maxCount}',
                        style: kfSmallerTitleL.copyWith(
                            color: themeProvider.secondaryHeaderColor,),),
                  ],
                ),);
          },);
  }
}
