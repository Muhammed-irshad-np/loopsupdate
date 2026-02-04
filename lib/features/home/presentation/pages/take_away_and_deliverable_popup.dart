import 'dart:convert';
import 'dart:developer';
import 'dart:ui';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

class TakeAwayPopUp extends StatefulWidget {
  const TakeAwayPopUp({super.key, this.orderData, this.ordertype});

  final Orders? orderData;
  final int? ordertype;
  @override
  State<TakeAwayPopUp> createState() => _TakeAwayPopUpState();
}

class _TakeAwayPopUpState extends State<TakeAwayPopUp>
    with TickerProviderStateMixin {

  TextEditingController guestNameController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController codeController = TextEditingController();

  TextEditingController guestNamePopupController = TextEditingController();
  TextEditingController mobileNoPopupController = TextEditingController();
  TextEditingController emailIdPopupController = TextEditingController();

  double? realHeight;
  double? realWidth;

  bool isLoading = false;
  String mobileErrorMessage = "";
  String addressErrorMessage = "";
  String guestNameErrorMessage = "";
  Orders? createdOrder;
  Orders? orderData;
  StaffDetails? selectedAttendant;
  void getScreenSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    realHeight = height;
    realWidth = width;
  }

  final _formKey = GlobalKey<FormState>();

  String selectedMode = "";

  @override
  void initState() {
    super.initState();

    selectedMode = kDeliveryModes[0];
    orderData = widget.orderData;
    setStaffData();
    fetchCustomers();
    setControllerValues();

    checknetwork();
  }

  Future<void> fetchCustomers() async {
    final customerProvider = context.read<CustomerProvider>();
    await customerProvider.fetchCustomers(context,
        isInitial: orderData != null ? false : true, orderData: orderData,);
  }

  void setControllerValues() {
    final uProvider = context.read<UserProvider>();
    if (orderData != null) {
      guestNameController =
          TextEditingController(text: (orderData?.customerName ?? "") as String);
      mobileNoController =
          TextEditingController(text: (orderData?.mobileNo ?? "") as String);
      addressController = TextEditingController(text: (orderData?.email ?? "") as String);
      codeController =
          TextEditingController(text: orderData?.paxCount.toString() ?? "");
      selectedMode = orderData?.mode ?? kDeliveryModes[0];
      if (orderData?.staffId != null) {
        for (final element in uProvider.staffDetails) {
          if (element.staffId.toString() == orderData?.staffId.toString()) {
            selectedAttendant = element;
          }
        }
      }
    } else {
      final String userName = uProvider.userData.firstName!;
      uProvider.staffDetails.firstWhere((StaffDetails staff) {
        if (staff.staffName == userName) {
          selectedAttendant = staff;
          return true;
        } else {
          return false;
        }
      }, orElse: () {
        selectedAttendant = uProvider.staffDetails.first;
        return selectedAttendant!;
      },);
    }
  }

  void setStaffData() {
    final uProvider = context.read<UserProvider>();
    if (uProvider.staffDetails.isNotEmpty) {
      selectedAttendant = uProvider.staffDetails.first;
    }
  }

  Future<void> checknetwork() async {
    await Provider.of<NetworkProvider>(context, listen: false).checkInternet();
  }

  Future<void> insertToOrderDao() async {
    final contextForUse = context;
    final contextForInsert = context;
    final customerProvider = contextForUse.read<CustomerProvider>();
    final userProvider = Provider.of<UserProvider>(contextForUse, listen: false);
    await OrdersDao().insertOrUpdateForFetching(
        Orders(
            customerName: customerProvider.selectedCustomer?.customerName ?? "",
            customerId: customerProvider.selectedCustomer?.customerId ?? "",
            companyId: userProvider
                .userData
                .companyid
                .toString(),
            mobileNo: mobileNoController.text.trim(),
            email: widget.ordertype == 3
                ? codeController.text.trim()
                : addressController.text.trim(),
            invoiceTypeId: widget.ordertype.toString(),
            invoiceDate: DateTime.now().toIso8601String(),
            mode: selectedMode,
            postedUserID: userProvider
                .userData
                .userId
                .toString(),
            postedUserName: userProvider
                .userData
                .firstName,
            postedDate: DateTime.now().toIso8601String(),
            orderTime: DateFormat('hh:mm a').format(DateTime.now()),),
        contextForInsert,);
    final List<Orders> orders = await OrdersDao().queryAllRows();
    final List<Orders> reversedOrders = [...orders.reversed];
    if (reversedOrders.isNotEmpty) {
      setState(() {
        Provider.of<UserProvider>(contextForUse, listen: false).gorder =
            reversedOrders[0];
      });

      reversedOrders[0].salesInvoiceId = reversedOrders[0].salesInvoiceId;
      reversedOrders[0].invoiceNo = reversedOrders[0].invoiceNo.toString();
      reversedOrders[0].localId =
          "loc${reversedOrders[0].salesInvoiceId}";
      if (!context.mounted) return;
      await OrdersDao().insertOrUpdateForFetching(reversedOrders[0], contextForInsert);
      return;
    } else {
      return;
    }
  }

  Future<dynamic> savePOSOrder() async {
    final contextForUse = context;
    final contextForSave = context;
    final contextForFetch = context;
    final contextForInsert = context;
    final contextForUser = context;
    final customerProvider =
        Provider.of<CustomerProvider>(contextForUse, listen: false);
    setState(() {
      isLoading = true;
    });
    if (!context.mounted) return false;
    final userProvider = Provider.of<UserProvider>(contextForUse, listen: false);
    final ordersProvider = Provider.of<OrdersProvider>(contextForUse, listen: false);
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
      "paxCount": (orderData?.invoiceTypeId == "30" || widget.ordertype == 3)
          ? int.tryParse(codeController.text.trim()) ?? 0
          : 0,
      "tableMasterId": 0,
      "invoiceNo": orderData?.invoiceNo ?? "",
      "customerName": customerProvider.selectedCustomer?.customerName ?? "",
      "customerId":
          int.tryParse(customerProvider.selectedCustomer?.customerId ?? "") ??
              0,
      "customerContactId": 0,
      "notes": "",
      "invoiceTypeId": widget.ordertype == 3 ? 30 : 20,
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
        "tableMasterId": 0,
        "salesInvoiceId": orderData?.salesInvoiceId ?? 0,
        "companyId": userProvider.userData.companyid,
        "paxCount": (orderData?.invoiceTypeId == "30" || widget.ordertype == 3)
            ? int.tryParse(codeController.text.trim()) ?? 0
            : 0,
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
        await ordersProvider.savePOSOrder(body, contextForSave);
    if (!context.mounted) return false;
    if (res.statusCode == 200) {
      if (!context.mounted) return false;
      final totalOrders =
          await ordersProvider.fetchSingleOrderFromServer(
                  contextForFetch, res.body, userProvider.userData.companyid!,);

      createdOrder = Orders.fromMapFromServer(jsonDecode(totalOrders.body) as Map<String, dynamic>);
      if (createdOrder!.invoiceNo == null) {
        return false;
      }
      if (!context.mounted) return false;
      if (orderData?.salesInvoiceId != null) {
        await OrdersDao().insertOrUpdateForFetching(createdOrder!, contextForInsert);
      } else {
        OrdersDao().insertOrders(createdOrder!, contextForInsert);
      }
      if (!context.mounted) return false;
      Provider.of<UserProvider>(contextForUser, listen: false).gorder = createdOrder;

      setState(() {
        isLoading = false;
      });
      return true;
    } else {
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
    } else {
      SnackbarService.rawSnackbar(
          message: 'Fill Customer name', backgroundColor: Colors.red,);
    }
  }

  @override
  void dispose() {
    guestNameController.dispose();
    mobileNoController.dispose();
    addressController.dispose();
    codeController.dispose();
    guestNamePopupController.dispose();
    mobileNoPopupController.dispose();
    emailIdPopupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    getScreenSize(context);
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Align(
            alignment: Alignment.center,
            child: Material(
                color: themeProvider.shadowColor,
                child:
                    Consumer<NetworkProvider>(builder: (context, data, child) {
                  return SizedBox(
                    width: realWidth! * .65,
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
                        ),
                        if (selectedAttendant != null) ...[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 24.sh, right: 24.sw,),
                            child: Row(
                              children: [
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
                                                    .scaffoldBackgroundColor,

                                                ),
                                            child: DropdownButtonHideUnderline(
                                              child: Theme(
                                                data:
                                                    Theme.of(context).copyWith(
                                                  canvasColor: themeProvider
                                                      .scaffoldBackgroundColor,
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
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        RichText(
                                          text: TextSpan(
                                            text: "Guest name ",
                                            style: kfDisplayTitleSB.copyWith(
                                                color: themeProvider.cardColor,),
                                            children: <TextSpan>[
                                              TextSpan(
                                                  text: '*',
                                                  style:
                                                      kfDisplayTitleSB.copyWith(
                                                          fontSize: 15.sf,
                                                          color: Colors.red,),),
                                            ],
                                          ),
                                        ),
                                        if (customerProvider
                                                .selectedCustomer?.customerId !=
                                            "00") ...[
                                          SizedBox(width: 50.sw),
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(50, 10),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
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
                                                              .scaffoldBackgroundColor,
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
                                                },),
                                          ),),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],

                        if (widget.ordertype == 3) ...[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 24.sh, right: 24.sw,),
                            child: Row(children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mobile number',
                                    style: kfDisplayTitleSB.copyWith(
                                        color: themeProvider.cardColor,),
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
                                          asyncItems: (String filter) async {
                                            final all =
                                                customerProvider.customers;
                                            if (filter.isEmpty) return all;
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
                                              (i.customerId) == (s.customerId),
                                          popupProps: PopupProps.menu(
                                              showSelectedItems: true,
                                              isFilterOnline: true,
                                              menuProps: MenuProps(
                                                backgroundColor: themeProvider
                                                    .scaffoldBackgroundColor,
                                                elevation: 0,
                                              ),
                                              itemBuilder:
                                                  _customerPopupItemBuilder,
                                              showSearchBox: true,),
                                          dropdownDecoratorProps:
                                              DropDownDecoratorProps(
                                            dropdownSearchDecoration:
                                                InputDecoration(
                                              hintText: "Search Mobile No",
                                              contentPadding:
                                                  EdgeInsets.all(8.sw),
                                              isCollapsed: true,
                                              hintStyle: kfDisplayTitleM
                                                  .copyWith(letterSpacing: 0),
                                              border: InputBorder.none,
                                            ),
                                            baseStyle:
                                                kfDisplayTitleSB.copyWith(
                                                    color:
                                                        themeProvider.cardColor,
                                                    letterSpacing: -0.3,),
                                          ),
                                          onChanged: (Customer? user) async {
                                            customerProvider.setCustomer(user!);

                                            if (customerProvider
                                                    .selectedCustomer!
                                                    .customerId ==
                                                "00") {
                                              guestNameController.text = "";
                                              mobileNoController.text = "";
                                              guestNamePopupController.text =
                                                  "";
                                              mobileNoPopupController.text = "";
                                              emailIdPopupController.text = "";
                                              _addCustomerDialog();
                                            } else {
                                              mobileNoController.text =
                                                  customerProvider
                                                          .selectedCustomer!
                                                          .mobileNo ??
                                                      "";
                                            }
                                          },
                                        ),),),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Code',
                                    style: kfDisplayTitleSB.copyWith(
                                        color: themeProvider.cardColor,),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 8.sh, right: 32.sw,),
                                    child: Container(
                                        height: 60.sh,
                                        width: 286.sw,
                                        color: themeProvider.scaffoldBackgroundColor,
                                        child: Center(
                                          child: kTextInputField(
                                              cursorColour: themeProvider
                                                  .secondaryHeaderColor,
                                              controller: codeController,
                                              keyboard: TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                                FilteringTextInputFormatter
                                                    .deny(RegExp(r'^0+')),
                                              ],

                                              enabledColor:
                                                  themeProvider.primaryColor,
                                              fillColor:
                                                  themeProvider.scaffoldBackgroundColor,
                                              titleStyle:
                                                  kfDisplayTitleM.copyWith(
                                                      color: themeProvider
                                                          .cardColor,),
                                              title: 'Enter Code here',),
                                        ),),
                                  ),
                                ],
                              ),
                            ],),
                          ),
                        ],
                        if (widget.ordertype == 3) ...[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 24.sw, top: 24.sh, right: 24.sw,),
                            child: Row(children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Address',
                                    style: kfDisplayTitleSB.copyWith(
                                        color: themeProvider.cardColor,),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 8.sh, right: 32.sw,),
                                    child: Container(
                                        height: 60.sh,
                                        width: 286.sw,
                                        color: themeProvider.scaffoldBackgroundColor,
                                        child: Center(
                                          child: kTextInputField(
                                              cursorColour: themeProvider
                                                  .secondaryHeaderColor,
                                              controller: addressController,
                                              keyboard:
                                                  TextInputType.visiblePassword,

                                              enabledColor:
                                                  themeProvider.primaryColor,
                                              fillColor:
                                                  themeProvider.scaffoldBackgroundColor,
                                              titleStyle:
                                                  kfDisplayTitleM.copyWith(
                                                      color: themeProvider
                                                          .cardColor,),
                                              title: 'Enter Address here',),
                                        ),),
                                  ),
                                ],
                              ),
                            ],),
                          ),
                        ],
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Divider(
                            height: 0,
                            color: themeProvider.secondaryHeaderColor,
                            thickness: .5,
                          ),
                        ),
                        Visibility(
                          visible: guestNameErrorMessage != "",
                          child: Padding(
                            padding: EdgeInsets.only(left: 24.sw, top: 5.sh),
                            child: Text(
                              '* $guestNameErrorMessage',
                              style: kfSmallTitleR.copyWith(color: Colors.red),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: mobileErrorMessage != "",
                          child: Padding(
                            padding: EdgeInsets.only(left: 24.sw, top: 5.sh),
                            child: Text(
                              '* $mobileErrorMessage',
                              style: kfSmallTitleR.copyWith(color: Colors.red),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: addressErrorMessage != "",
                          child: Padding(
                            padding: EdgeInsets.only(left: 24.sw, top: 5.sh),
                            child: Text(
                              '* $addressErrorMessage',
                              style: kfSmallTitleR.copyWith(color: Colors.red),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                  right: 24.sw, top: 5.sh, bottom: 5.sh,),
                              child: isLoading
                                  ? CircularProgressIndicator(
                                      color: themeProvider.secondaryHeaderColor,
                                      strokeWidth: 3,)
                                  : SizedBox(
                                      height: 60.sh,
                                      width: 122.sw,
                                      child: kSolidButton(
                                          onPress: () async {
                                            final contextForFetch = context;
                                            final navigatorContext = context;
                                            log("onPress");
                                            mobileErrorMessage = "";
                                            addressErrorMessage = "";
                                            guestNameErrorMessage = "";
                                            if (customerProvider
                                                    .selectedCustomer
                                                    ?.customerId ==
                                                "00") {
                                              setState(() {
                                                guestNameErrorMessage =
                                                    "Select guest name ";
                                              });
                                              return;
                                            }

                                            if (data.networkStatus == false) {
                                              Navigator.of(navigatorContext).pop();
                                              SnackbarService.showSnackbar(
                                                  message: "No internet!",
                                                  backgroundColor: Colors.red,
                                                  textColor:
                                                      themeProvider.cardColor,);
                                            } else {
                                              final result =
                                                  await savePOSOrder();
                                              if (!context.mounted) return;
                                              if (result as bool) {
                                                if (!context.mounted) return;
                                                Provider.of<OrdersProvider>(
                                                        contextForFetch,
                                                        listen: false,)
                                                    .fetchAndStoreCompleteData(
                                                        contextForFetch,);

                                                Provider.of<UserProvider>(
                                                        contextForFetch,
                                                        listen: false,)
                                                    .changeIndex(uProvider
                                                            .tablist
                                                            .contains(
                                                                Rights.order,)
                                                        ? uProvider.tablist
                                                            .indexOf(
                                                                Rights.order,)
                                                        : 0,);

                                                if (!context.mounted) return;
                                                Navigator.of(navigatorContext).pop();
                                              } else {
                                                SnackbarService.showSnackbar(
                                                    message: "error",
                                                    backgroundColor: Colors.red,
                                                    textColor:
                                                        themeProvider.cardColor,
                                                    width: 700.sw,);
                                              }
                                            }
                                          },
                                          backgroundColor: themeProvider
                                              .secondaryHeaderColor,
                                          suffixIcon: Padding(
                                            padding:
                                                EdgeInsets.only(right: 8.sw),
                                            child: Icon(
                                              Icons.arrow_forward,
                                              size: 15.sf,
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                            ),
                                          ),
                                          titleStyle: TextStyle(
                                              color:
                                                  themeProvider.scaffoldBackgroundColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14.sf,),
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
  }

  Future<void> _addCustomerDialog({bool isEdit = false}) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return showDialog<void>(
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
}
