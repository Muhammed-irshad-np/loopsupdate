import 'dart:convert';
import 'dart:developer';

import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/status_codes.dart' as status_code_constants;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show CompleteOrderData, OrderLine, Orders, PosAddOns, ordersFromJson, completeOrderDataFromJson;
import 'package:f2cflutter/features/products/products.dart' show AddOn;
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/features/chef/chef.dart' show ChefProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/products/products.dart' show Products;

class OrdersProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  List<Orders> ordersFromServer = [];
  List<OrderLine> orderLinesFromServer = [];
  List<OrderLine> orderLinesFromDB = [];
  List<PosAddOns> posAddonsFromServer = [];
  List<TableModel> tablesInFloors = [];
  String? localOrderLineId;
  bool tableLoader = false;
  CompleteOrderData? completeData;
  List<Orders> completeServerOrders = [];
  List<OrderLine> completeServerOrderLines = [];
  List<PosAddOns> completeServerPosAddOns = [];
  bool isOrderApiLoading = false;
  bool isCustomizedProductLoading = false;
  List<Orders> flagBasedOrders = [];
  List<String> orderTypeModel = [];
  bool orderSectionVisible = true;
  List<Orders> filteredCompleteServerOrders = [];

  Future<void> fetchOrdersFromServer(BuildContext context, String orderId) async {
    final currentContext = context;
    final String companyId = Provider.of<UserProvider>(currentContext, listen: false)
        .userData
        .companyid
        .toString();
    final Response response = await _provider.get(
      '/POSOrder/GetById?Id=$orderId&CompanyId=$companyId',
    ) as Response;

    if (response.statusCode == status_code_constants.StatusCodes.success) {
      final List<Orders> orders = ordersFromJson(response.body);
      if (!currentContext.mounted) return;
      await OrdersDao().insertOrUpdateForFetching(orders[0], currentContext);
    }
  }

  Future<void> syncOrderFromOrderScreen(BuildContext context, Orders order) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);

    await OrdersDao().deleteSingleOrder(order.salesInvoiceId.toString());
    await OrderLineDao()
        .deleteCompleteRowsbyOrderId(order.salesInvoiceId.toString());
    await PosAddOnsDao()
        .deleteCompletePosRowsbyOrderId(order.salesInvoiceId.toString());
    if (!currentContext.mounted) return;

    await fetchAndStoreSingleOrderData(currentContext, order.salesInvoiceId!);

    final ss = await OrdersDao().queryAllRowsByIds(order.invoiceNo as String?);
    if (ss != null) {
      uProvider.setGorder(passedOrder: ss);
    }
  }

  Future<void> fetchAndStoreSingleOrderData(
      BuildContext context, String orderId,) async {
    log("ORDER DEBUG: fetchAndStoreSingleOrderData called for OrderID: $orderId");
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final companyId = uProvider.userData.companyid!;
    final response = await fetchSingleOrderFromServer(
        currentContext, orderId, companyId,);
    if (!currentContext.mounted) return;

    log("ORDER DEBUG: API Response for OrderID: $orderId - StatusCode: ${response.statusCode}");
    if (response.statusCode == status_code_constants.StatusCodes.success) {

      try {
        final Orders createdOrder =
            Orders.fromMapFromServer(jsonDecode(response.body) as Map<String, dynamic>);

        log("ORDER DEBUG: Parsed Order object: ${createdOrder.salesInvoiceId} - ${createdOrder.invoiceNo}");
        if (!currentContext.mounted) return;

        await OrdersDao().insertOrUpdateForFetching(createdOrder, currentContext);
        log("ORDER DEBUG: Inserted/Updated Order in DB");

        if (createdOrder.salesInvoiceLines != null) {
          for (var orderLine in createdOrder.salesInvoiceLines!) {
            await OrderLineDao().insertOrUpdateForFetching(orderLine);
          }
          log("ORDER DEBUG: Inserted ${createdOrder.salesInvoiceLines!.length} OrderLines");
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
          log("ORDER DEBUG: Processed AddOns");
        }
      } catch (e) {
        log("ORDER DEBUG: Error parsing/inserting order: $e");
      }
    } else {
      log("ORDER DEBUG: Failed to fetch order. Status: ${response.statusCode}, Body: ${response.body}");
    }
  }

  void fetchOrderTypeModels(BuildContext context) {
    final List<String> tempOrderTypes = [];

    tempOrderTypes.add("Dine-in");

    tempOrderTypes.add("Take Away");

    tempOrderTypes.add("Delivery");

    orderTypeModel = [...tempOrderTypes];
  }

  Future<List<OrderLine>> fetchOrderLinesFromDB(
      String? orderNumber, String? productCode,) async {
    orderLinesFromDB =
        await OrderLineDao().queryAllRowsById(orderNumber, productCode);
    return orderLinesFromDB;
  }

  Future<List<OrderLine>> fetchOrderLinesFromDBvflag(
      String? orderNumber, String? productCode,) async {
    orderLinesFromDB =
        await OrderLineDao().queryAllRowsByIdVflag(orderNumber, productCode);
    return orderLinesFromDB;
  }

  Future<String?> fetchLastRowOfOrderLine() async {
    final List<OrderLine> orderlines = await OrderLineDao().queryAllRows();
    if (orderlines.isEmpty) {
      localOrderLineId = null;
      notifyListeners();
      return null;
    }
    localOrderLineId = orderlines.last.id.toString();
    notifyListeners();
    return localOrderLineId;
  }

  Future<List<OrderLine>> fetchOrderLinesFromDBwithId(String? orderNumber, String? productCode, String? lineid) async {
    if (lineid == null) {
      log('lineid is null in fetchOrderLinesFromDBwithId');
      return [];
    }
    final parsedLineId = int.tryParse(lineid);
    if (parsedLineId == null) {
      log('Failed to parse lineid: $lineid');
      return [];
    }
    orderLinesFromDB = await OrderLineDao()
        .queryAllRowsByParentId(orderNumber, productCode, parsedLineId);
    return orderLinesFromDB;
  }

  Future<Response> savePOSOrder(
      Map<String, dynamic> body, BuildContext context,) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId;

    final Response res = await _provider
        .post('/SalesInvoiceAPI/SaveSalesInvoice', jsonEncode(body), headers: {
      'Content-Type': 'application/json',
      'Accept': '*/*',
      'Authorization': 'Bearer $token',
      'userid': '$userId',
    },) as Response;
    if (res.statusCode == 200) {
      notifyListeners();

      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Try Again',
      duration: const Duration(seconds: 2),);
      return Response('', status_code_constants.StatusCodes.badRequest);
  }

  Future<Response> fetchSingleOrderFromServer(
      BuildContext context, String orderId, int companyId,) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId;
    final Response res = await _provider.get(
        '/SalesInvoiceAPI/GetSalesInvoice?SalesInvoiceId=$orderId&CompanyId=$companyId',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'userid': '$userId',
        },) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Try Again',
      duration: const Duration(seconds: 2),);
      return Response('', status_code_constants.StatusCodes.badRequest);
  }

  Future<Response> saveReturnOrderWithOrderLines(
      Orders body, BuildContext context,) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId;

    final selectedLines = body.salesInvoiceLines
            ?.where((line) =>
                double.tryParse(line.displayRemaining ?? "0") != 0.0 &&
                line.displayRemaining != null,)
            .toList() ??
        [];

    final Map<String, dynamic> requestBody = {
      "salesInvoiceId": int.tryParse(body.salesInvoiceId ?? "0") ?? 0,
      "creditNoteId": 0,
      "quoteId": 0,
      "companyId": int.tryParse(body.companyId?.toString() ?? "0") ?? 0,
      "invoiceNo": body.invoiceNo ?? "",
      "customerName": body.customerName ?? "",
      "customerContactName": "",
      "salesMan": "",
      "terms": "",
      "customerAddress": "",
      "customerId": body.customerId ?? 0,
      "customerContactId": body.customerContactId ?? 0,
      "notes": body.notes ?? "",
      "invoiceTypeId": int.tryParse(body.invoiceTypeId ?? "0") ?? 0,
      "voucherId": 0,
      "paymentTermId": 0,
      "dueOn": body.dueOn?.toString() ?? DateTime.now().toIso8601String(),
      "invoiceDate":
          body.invoiceDate?.toString() ?? DateTime.now().toIso8601String(),
      "dueOn1": "",
      "invoiceDate1": "",
      "bankId": 0,
      "exRate": body.exRate ?? 0,
      "currencyId": body.currencyId ?? 0,
      "isPosted": false, // New credit note should not be posted initially
      "isCreditNote": true, // Force to true for credit note/return
      "isCollected": false, // New credit note should not be collected initially
      "isActive": true, // Credit note should be active
      "isRevised": false, // New credit note is not a revision
      "revisionNo": 0, // New credit note starts with revision 0
      "amount": double.tryParse(body.amount ?? "0") ?? 0,
      "taxAmount": double.tryParse(body.taxAmount) ?? 0,
      "discount": body.discount ?? 0,
      "discountPerc": body.discountPerc ?? 0,
      "discountedAmount": body.discountedAmount ?? 0,
      "collectedAmount": 0, // New credit note has no collected amount initially
      "creditnoteAmount": 0, // Leave as 0 for new credit note
      "netAmount": double.tryParse(body.netAmount) ?? 0,
      "createdBy": uProvider.userData.userId ?? 0, // Use current user ID
      "createdOn": DateTime.now()
          .toIso8601String(), // Use current timestamp for new credit note
      "modifiedBy": uProvider.userData.userId ?? 0, // Use current user ID
      "modifiedOn": DateTime.now().toIso8601String(), // Use current timestamp
      "message": "",
      "totalRecords": 0,
      "creditNoteLines": selectedLines
          .map((line) => {
                "creditnoteLineId": 0,
                "salesInvoiceLineId":
                    int.tryParse(line.salesInvoiceLineId ?? "0") ?? 0,
                "productId": int.tryParse(line.code ?? "0") ?? 0,
                "taxId": line.taxId ?? 0,
                "rate": double.tryParse(line.rate ?? "0") ?? 0,
                "productName": line.productName ?? "",
                "amount": double.tryParse(line.amount ?? "0") ?? 0,
                "description": line.remarks ?? "",
                "qty": double.tryParse(line.displayRemaining ?? "0") ?? 0,
                "taxAmount": line.taxAmount ?? 0,
                "discount": line.discount ?? 0,
                "discountedAmount": line.discountedAmount ?? 0,
                "discountPerc": line.discountPerc ?? 0,
                "creditnoteAmount": 0, // Leave as 0 for new credit note line
                "netAmount": line.netAmount ?? 0,
                "createdBy":
                    uProvider.userData.userId ?? 0, // Use current user ID
                "createdOn": DateTime.now().toIso8601String(),
                "modifiedBy":
                    uProvider.userData.userId ?? 0, // Use current user ID
                "modifiedOn":
                    DateTime.now().toIso8601String(), // Use current timestamp
                "binId": line.binId ?? 0,
                "isActive": true,
                "addOn": line.addOn
                        ?.map((addon) => {
                              "salesInvoiceLineId": int.tryParse(
                                      addon.salesInvoiceLineId?.toString() ??
                                          "0",) ??
                                  0,
                              "salesInvoiceLineAddonId":
                                  addon.salesInvoiceLineAddonId ?? 0,
                              "salesInvoiceId": int.tryParse(
                                      addon.salesInvoiceId?.toString() ??
                                          "0",) ??
                                  0,
                              "productId": int.tryParse(
                                      addon.productId?.toString() ?? "0",) ??
                                  0,
                              "taxId": addon.taxId ?? 0,
                              "rate": addon.rate ?? 0,
                              "amount":
                                  double.tryParse(addon.amount ?? "0") ?? 0,
                              "description": addon.description ?? "",
                              "qty": addon.qty ?? 0,
                              "taxAmount": addon.taxAmount ?? 0,
                              "discount": addon.discount ?? 0,
                              "discountedAmount": addon.discountedAmount ?? 0,
                              "discountPerc": addon.discountPerc ?? 0,
                              "creditnoteAmount": addon.creditnoteAmount ?? 0,
                              "netAmount": addon.netAmount ?? 0,
                              "createdBy": uProvider.userData.userId ??
                                  0, // Use current user ID
                              "createdOn": DateTime.now()
                                  .toIso8601String(), // Use current timestamp
                              "modifiedBy": uProvider.userData.userId ??
                                  0, // Use current user ID
                              "modifiedOn": DateTime.now()
                                  .toIso8601String(), // Use current timestamp
                              "binId": addon.binId ?? 0,
                            },)
                        .toList() ??
                    [],
              },)
          .toList(),
    };

    final Response res = await _provider.post(
        '/CreditNoteAPI/SaveCreditNote', jsonEncode(requestBody),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer $token',
          'userid': '$userId',
        },) as Response;

    if (res.statusCode == 200) {
      return res;
    }

    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);
      return Response('', status_code_constants.StatusCodes.badRequest);
  }

  Future<void> duplicateOrderLineWithDifferentAddOns(
      {required Orders order,
      required BuildContext context,
      required num taxPercentage,
      required num taxPerc,
      Products? customProduct,
      int? quantity,
      String? remarks,
      required List<PosAddOns> posAddOns,
      required bool isEdit,}) async {
    await OrderLineDao().duplicateOrderLineWithDifferentAddOns(
      OrderLine(
          deleted: 0,
          code: customProduct?.productId.toString(),
          productName: customProduct?.productName,
          productAddOn: customProduct?.haveAddon == true ? '1' : '0',
          productCondition: customProduct?.productCondition is String ? customProduct?.productCondition as String? : (customProduct?.productCondition?.toString() ?? '0'),
          qty: quantity?.toString(),
          amount: customProduct?.rate.toString() ?? "",
          rate: customProduct?.rate,
          taxId: customProduct?.taxId ?? 0,
          taxAmount: (double.parse(customProduct?.rate.toString() ?? '0.0') *
              (taxPercentage) *
              quantity!),
          netAmount: (((double.parse(customProduct?.rate.toString() ?? '0.0') *
                      (taxPercentage)) +
                  double.parse((customProduct?.rate.toString() ?? '0.0'))) *
              (quantity as num)),
          customized: customProduct?.productCondition == "1" ? "1" : "",
          remarks: remarks,
          addOn: posAddOns,),
    );

    notifyListeners();
  }

  Future<void> insertIntoOrderLine(
      {required OrderLine? orderLine,
      required Orders? order,
      required BuildContext context,
      required Products customizedProduct,
      int? customQuantity = 1,
      num? taxPercentage,
      required num taxPerc,
      int? quantity = 1,
      String? remarks,
      List<PosAddOns>? posAddOns,
      required bool isEditMode,}) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    await OrderLineDao().insertOrUpdateForFetching(
        OrderLine(
            id: orderLine?.id ?? "",
            salesInvoiceId: order?.salesInvoiceId,
            invoiceNo: order?.invoiceNo as String?,
            companyId: uProvider.userData.companyid.toString(),
            categoryId: customizedProduct.categoryId.toString(),
            subCategoryId: customizedProduct.subCategoryId.toString(),
            deleted: 0,
            postedDate: DateTime.now().toIso8601String(),
            postedUserName: uProvider.user.firstName.toString(),
            postedUserId: uProvider.user.userId.toString(),
            code: customizedProduct.productId.toString(),
            productId: customizedProduct.productId.toString(),
            productName: customizedProduct.productName,
            tableName: order!.tableNo.toString(),
            productAddOn: customizedProduct.haveAddon == true ? '1' : '0',
            productCondition: (customizedProduct.productCondition as String?) ?? '0',
            qty: customQuantity.toString(),
            amount: (customizedProduct.rate!).toString(),
            rate: customizedProduct.rate.toString(),
            tax: customizedProduct.tax.toString(),
            taxPerc: taxPerc.toString(),
            taxAmount: (double.parse(customizedProduct.rate.toString()) *
                (taxPercentage as num) *
                quantity!),
            netAmount: (((double.parse(customizedProduct.rate.toString()) *
                        (taxPercentage)) +
                    double.parse((customizedProduct.rate.toString()))) *
                (quantity as num)),
            customized: customizedProduct.productCondition == "1" ? "1" : "",
            remarks: remarks,
            addOn: posAddOns,),
        isEdit: isEditMode,);
    notifyListeners();
  }

  Future<void> insertIntoPosAddOnDao(
      {required List<AddOn> addOns,
      required BuildContext context,
      required Orders order,
      required Products customProduct,
      required num taxPercentage,
      required String? remarks,
      int? quantity = 1,}) async {
    final currentContext = context;
    await fetchLastRowOfOrderLine();
    if (!currentContext.mounted) return;
    final List<PosAddOns> posAddOns = [];
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    if (addOns.isEmpty) {
      posAddOns.add(PosAddOns(
          companyId: uProvider.userData.companyid.toString(),
          productCode:
              "7890987698763566", //---->setting some dEFAULT code if no customizable addOns
          productName: "test",
          amount: "0",
          qty: 1,
          deleted: 0,
          toDeleteFromDb: false,
          masterProductID: customProduct.productId.toString(),
          localOrderLinesID: localOrderLineId.toString(),
          postedDate: DateTime.now().toIso8601String(),
          postedUserName: uProvider.user.firstName.toString(),
          postedUserId: uProvider.user.userId.toString(),
          orderId: order.invoiceNo as String?,
          orderNo: order.invoiceNo as String?,),);
    } else {
      for (var addon in addOns) {
        posAddOns.add(PosAddOns(
            companyId: uProvider.userData.companyid.toString(),
            productCode: addon.productId.toString(),
            productName: addon.productName,
            amount: addon.rate.toString(),
            qty: 1,
            deleted: 0,
            toDeleteFromDb: addon.toDeleteFromDb,
            masterProductID: customProduct.productId.toString(),
            localOrderLinesID: localOrderLineId.toString(),
            postedDate: DateTime.now().toIso8601String(),
            postedUserName: uProvider.user.firstName.toString(),
            postedUserId: uProvider.user.userId.toString(),
            salesInvoiceId: int.tryParse(order.salesInvoiceId ?? ''),
            orderId: order.invoiceNo as String?,
            orderNo: order.invoiceNo as String?,),);
      }
    }

    for (PosAddOns posAddOn in posAddOns) {
      if (!currentContext.mounted) return;
      await PosAddOnsDao()
          .insertOrUpdateForFetching(posAddOn, context: currentContext);
    }

    if (posAddOns.isNotEmpty) {
      var amt = double.parse(customProduct.rate!);
      for (var i = 0; i < posAddOns.length; i++) {
        amt += double.parse(posAddOns[i].amount?.toString() ?? "0.0");
      }

      if (localOrderLineId == null) {
        log('localOrderLineId is null in queryUpdateRowsOnAddOn');
        return;
      }
      final String nonNullLocalOrderLineId = localOrderLineId!;
      final String? orderIdValue = order.salesInvoiceId?.toString();
      final String? productIdValue = customProduct.productId?.toString();
      final String amountStr = amt.toString();
      await OrderLineDao().queryUpdateRowsOnAddOn(
          id: int.parse(nonNullLocalOrderLineId),
          orderId: orderIdValue,
          productId: productIdValue,
          amount: amountStr,
          remarks: remarks == null || remarks == "null" ? null : remarks as String?,
          quantity: quantity!.toDouble(),
          taxamount:
              ((double.parse(amt.toString()) * (taxPercentage) * (quantity as num))),
          netAmount: ((double.parse(amt.toString()) * (taxPercentage)) +
                  double.parse(amt.toString())) *
              (quantity as num),);
    }

    await OrdersDao().insertOrUpdateForFetching1(Orders(
        invoiceNo: order.invoiceNo as String?,
        amount: customProduct.rate!,
        taxAmount:
            (double.parse(customProduct.rate!) * (taxPercentage)).toString(),
        netAmount: ((double.parse(customProduct.rate!) * (taxPercentage)) +
                double.parse(customProduct.rate!))
            .toString(),),);
    notifyListeners();
  }

  Future<void> changesForOrderLinesAndPosAddOns(
      {required OrderLine orderLine,
      required BuildContext context,
      required String? orderNumber,
      required num taxPercentage,}) async {

    await OrdersDao().insertOrUpdateForFetching1(Orders(
        salesInvoiceId: orderNumber,
        invoiceNo: orderNumber,
        amount: "-${orderLine.amount ?? "0"}",
        taxAmount: "-${double.parse(orderLine.amount ?? "0.0") * (taxPercentage)}",
        netAmount: "-${(double.parse(orderLine.amount ?? "0.0") * (taxPercentage)) +
                    double.parse(orderLine.amount ?? "0.0")}",),);

    await OrderLineDao().deleteRow(
        orderLine.salesInvoiceId.toString(), orderLine.id.toString(),);
    await PosAddOnsDao().deleteRow({
      'orderNo': orderLine.salesInvoiceId.toString(),
      'localOrderLinesID': orderLine.id.toString(),
      'productCode': orderLine.code.toString(),
    });

    notifyListeners();
  }

  Future<void> deleteOrderLineFromServer(OrderLine orderLine, BuildContext context) async {
    if (orderLine.salesInvoiceLineId != null) {
      await deletePosAddOnFromServer(
          status: '',
          id: orderLine.salesInvoiceLineId.toString(),
          orderNo: orderLine.invoiceNo.toString(),
          context: context,);
    }

    await OrderLineDao().deleteRow(
        orderLine.id.toString(), orderLine.salesInvoiceId.toString(),);
  }

  Future<void> deletePosAddOnFromServer(
      {String? id, String? orderNo, required String? status, BuildContext? context,}) async {
    if (context == null) return;
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();
    await _provider.post(
      '/POSOrder/deletePOSOrderstatus?id=$id&CompanyId=$companyId&OrderId=&OrderNo=$orderNo&Status=$status',
      null,
    );

    notifyListeners();
  }

  Future<void> orderLineWithNewId(Response response, BuildContext context,
      {bool isChef = false,}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final chefProvider = isChef ? currentContext.read<ChefProvider>() : null;
    final completeData1 = completeOrderDataFromJson(response.body);

    if (completeData1.orders!.isNotEmpty) {
      if (completeData1.orders![0].invoiceNo != null) {
        final completeServerOrders1 = completeData1.orders ?? [];
        final completeServerOrderLines1 = completeData1.orderLines ?? [];
        final completeServerPosAddOns1 = completeData1.addOns ?? [];

        if (completeServerOrders1.isNotEmpty) {
          for (Orders data in completeServerOrders1) {
            await OrdersDao().insertOrUpdateForFetching(data, currentContext);
          }
          if (isChef == false) {
            await OrdersDao().queryAllRows();
            uProvider.setGorder();
          }
          if (completeServerOrderLines1.isNotEmpty) {
            for (OrderLine data in completeServerOrderLines1) {
              data.qty = data.qty ?? data.qty?.toString();
              data.netAmount = double.tryParse(
                      data.remainingNetAmount?.toString() ?? "0.0",) ??
                  data.netAmount;
              data.amount = data.remainingAmount ?? data.amount;
              data.taxAmount = data.remainingTaxAmount ?? data.taxAmount;
              await OrderLineDao().insertOrUpdateForFetching(data);
            }
            if (completeServerPosAddOns1.isNotEmpty) {
              for (PosAddOns data in completeServerPosAddOns1) {
                await PosAddOnsDao().insert(data.toMapToDb());
              }
              await PosAddOnsDao().updateLocalIds();
            }
          }
        }

        completeServerOrders = await OrdersDao().queryAllRows();
        if (isChef == true && chefProvider != null) {
          chefProvider.fetchOrdersFromServerByChef();
        }
        notifyListeners();
      }
    }
  }

  Future<void> fetchUpdatedOrders() async {
    completeServerOrders = await OrdersDao().queryAllRows();
    log("ORDER DEBUG: fetchUpdatedOrders finished. Found ${completeServerOrders.length} orders in DAO.");

    filteredCompleteServerOrders = [];
    notifyListeners();
  }

  Future<void> refreshOrderData() async {
    await fetchUpdatedOrders();
  }

  Future<void> refreshOrderDataFromServer(BuildContext context) async {
    try {
      await fetchAndStoreCompleteData(context);
    } catch (e) {
      log('Error refreshing order data from server: $e');
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Failed to refresh order data. Please try again.',
        duration: const Duration(seconds: 2),
      );
      await fetchUpdatedOrders();
    }
  }

  Future<void> fetchAndStoreCompleteData(BuildContext context) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final String companyId = uProvider.userData.companyid.toString();
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId;

    final body = {
      "compid": companyId,
      "pageNumber": 1,
      "rowsPerPage": 80000,
      "startDate": null,
      "endDate": null,
      "filterValue": "",
      "flag": 0,
    };
    final Response response = await _provider.post(
      '/SalesInvoiceAPI/GetSalesInvoiceCompleteList',
      jsonEncode(body),
      headers: {
        'Content-Type': 'application/json',
        'Accept': '*/*',
        'Authorization': 'Bearer $token',
        'userid': '$userId',
      },
    ) as Response;
    if (response.statusCode == status_code_constants.StatusCodes.success) {
      completeData = completeOrderDataFromJson(response.body);
      completeServerOrders = completeData!.orders ?? [];
      completeServerOrderLines = completeData!.orderLines ?? [];
      completeServerPosAddOns = completeData!.addOns ?? [];
    }

    if (completeServerOrders.isNotEmpty) {

      completeServerOrders = completeServerOrders.reversed.toList();
      await OrdersDao().deleteCompleteRows();
      for (Orders data in completeServerOrders) {
        if (!currentContext.mounted) return;
        await OrdersDao().insertOrUpdateForFetching(data, currentContext);
      }

    }

    if (completeServerOrderLines.isNotEmpty) {
      await OrderLineDao().deleteCompleteRows();
      for (OrderLine data in completeServerOrderLines) {
        await OrderLineDao().duplicateOrderLineWithDifferentAddOns(data);
      }
      final orderlines = await OrderLineDao().queryAllRows();

      log(jsonEncode(orderlines).toString());
    }
    if (completeServerPosAddOns.isNotEmpty) {
      await PosAddOnsDao().deleteCompleteRows();
      for (PosAddOns data in completeServerPosAddOns) {
        await PosAddOnsDao().insert(data.toMapToDb());
      }
      await PosAddOnsDao().updateLocalIds();
    }
    final List<Orders> orders = await OrdersDao().queryAllRows();
    if (orders.isNotEmpty) {
      uProvider.gorder = orders.last;
    }

    notifyListeners();
  }

  void changeLoaderOnOrderSubmit({bool? status = false}) {
    isOrderApiLoading = status!;
    notifyListeners();
  }

  void changeLoaderOnCustomizedProduct({bool? status = false}) {
    isCustomizedProductLoading = status!;
    notifyListeners();
  }

  Future<void> fetchAndStoreOrderData(BuildContext context, String? id,
      {bool isChef = false, bool isSplit = false,}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final String companyId = uProvider.userData.companyid.toString();
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId;

    final body = {
      "compid": companyId,
      "pageNumber": 1,
      "rowsPerPage": 80000,
      "startDate": null,
      "endDate": null,
      "filterValue": id,
      "flag": 0,
    };

    final Response response = await _provider.post(
      '/SalesInvoiceAPI/GetSalesInvoiceCompleteList',
      jsonEncode(body),
      headers: {
        'Content-Type': 'application/json',
        'Accept': '*/*',
        'Authorization': 'Bearer $token',
        'userid': '$userId',
      },
    ) as Response;

    if (response.statusCode == status_code_constants.StatusCodes.success) {
      if (!currentContext.mounted) return;
      await orderLineWithNewId(response, currentContext, isChef: isChef);
    }
  }

  Future<void> setCustomizations(
      {required List<OrderLine> orderLines, required String? orderId,}) async {
    for (var i = 0; i < orderLines.length; i++) {

      final Object? orderLineId = orderLines[i].id;
      final String orderLineIdStr = orderLineId?.toString() ?? "";
      final String? orderIdStr = orderId?.toString();
      final List<PosAddOns> posAddOns = await PosAddOnsDao()

          .queryAllRowsByOrderLine(orderIdStr, orderLineIdStr);
      final List<PosAddOns> finalAddons = [];
      for (var element in posAddOns) {
        if (finalAddons.isEmpty) {
          finalAddons.add(element);
        } else {
          if (element.ids == null) {
            finalAddons.add(element);
          } else {
            final bool matched = finalAddons.any((x) => x.ids != null && x.ids == element.ids);
            if (!matched) {
              finalAddons.add(element);
            }
          }
        }
      }

      if (i >= 0 && i < orderLines.length) {
        if (finalAddons.isNotEmpty) {
          orderLines[i].customizedAddOns = finalAddons;
          orderLines[i].customizations = [];
          orderLines[i].customizationsWithPrice = [];
          for (var j = 0; j < finalAddons.length; j++) {
            orderLines[i].customizations!.add(finalAddons[j].productName);
            if (finalAddons[j].productName != "dummy" &&
                finalAddons[j].productName != "test") {

              orderLines[i].customizationsWithPrice!.add(
                  "${finalAddons[j].productName!}(${finalAddons[j].amount!})",);
            }
          }
        }
      }
    }
  }

  Future<List<PosAddOns>> fetchAllPosOrdersFromPosAddOnDao(
      OrderLine matchedLine, Orders lorder,) async {
    final List<PosAddOns> posAddOns = await PosAddOnsDao().queryAllRowsByOrderLine(
        lorder.salesInvoiceId, matchedLine.localids.toString(),);

    return posAddOns;
  }

  Future<List<OrderLine>> mergeOrderLineWithAddOns(Orders lorder,
      {bool? forVoid,}) async {
    List<OrderLine> orderLines = forVoid == true
        ? await OrderLineDao()
            .queryNotNullOrderRowsServer(lorder.salesInvoiceId?.toString() ?? '')
        : await OrderLineDao().queryAllOrderRowsServer(lorder.salesInvoiceId?.toString() ?? '');
    final List<Products> productsFromServer = await ProductsDao().queryAllRows();

    for (Products product in productsFromServer) {
      for (OrderLine line in orderLines) {
        if (line.code == product.productId.toString()) {
          line.taxId = product.taxId;
          line.taxAmount =
              generateDoublePrecised(line.taxAmount ?? 0.0, decimalPoints);
          line.deviceId = product.deviceId.toString();
          if (line.salesInvoiceLineId == null) {
            line.amount = (double.parse(line.qty?.toString() ?? '1') *
                    double.parse(line.amount ?? '0'))
                .toString();
          }
        }
      }
    }
    for (var i = 0; i < orderLines.length; i++) {
      final List<PosAddOns> fetchedPosOrders =
          await fetchAllPosOrdersFromPosAddOnDao(orderLines[i], lorder);
      if (fetchedPosOrders.isNotEmpty) {
        orderLines[i].addOn = fetchedPosOrders
            .map((addon) => PosAddOns(
                salesInvoiceLineId: int.parse((addon.orderLinesID as String?) ?? "0"),
                salesInvoiceLineAddonId: addon.salesInvoiceLineAddonId ?? 0,
                salesInvoiceId: int.parse(addon.orderId ?? "0"),
                productId: int.parse(addon.productCode ?? "0"),
                taxId: addon.taxId ?? 0,
                rate: 0,
                amount: addon.amount ?? "0",
                description: addon.description ?? "",
                qty: addon.qty ?? 0,
                taxAmount: addon.taxAmount ?? 0,
                discount: addon.discount ?? 0,
                discountedAmount: addon.discountedAmount,
                discountPerc: addon.discountPerc,
                creditnoteAmount: addon.creditnoteAmount,
                netAmount: addon.netAmount,
                createdBy: addon.createdBy ?? 0,
                createdOn: addon.createdOn,
                modifiedBy: addon.modifiedBy,
                modifiedOn: addon.modifiedOn,
                binId: addon.binId ?? 0,),)
            .toList();
      }
      log("order liness");
      log(jsonEncode(orderLines[i].addOn));
    }

    orderLines.removeWhere(
        (element) => double.parse(element.qty?.toString() ?? "0.0") < 0.0,);

    orderLines = orderLines.map((orderLine) {
      orderLine.taxId ??= 0;
      orderLine.createdBy ??= 0;
      orderLine.createdOn ??= DateTime.now();
      orderLine.binId ??= 0;

      orderLine.vflag = orderLine.vflag == "null" ? null : orderLine.vflag;

      if (orderLine.salesInvoiceLineId == null ||
          orderLine.salesInvoiceLineId == "null") {
        orderLine.salesInvoiceLineId = 0.toString();
      } else {
        orderLine.salesInvoiceLineId = orderLine.salesInvoiceLineId.toString();
      }
      if (orderLine.salesInvoiceId == null ||
          orderLine.salesInvoiceId == "null") {
        orderLine.salesInvoiceId = 0.toString();
      } else {
        orderLine.salesInvoiceId = orderLine.salesInvoiceId.toString();
      }

      return orderLine;

    }).toList();
    return orderLines;
  }

  Future<Orders> getFinalOrder(Orders? lorder, BuildContext context,
      {bool voidOrder = false, String notes = "",}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false).userData;
    final Orders? orderMatch = await OrdersDao().queryAllRowsByIds(lorder?.invoiceNo as String?);
    final Orders finalOrder = Orders(
      salesInvoiceId: lorder?.salesInvoiceId,
      companyId: uProvider.companyid.toString(),
      customerId: lorder?.customerId,
      paxCount: int.tryParse(lorder?.paxCount?.toString() ?? "0"),
      customerName: lorder?.customerName,
      mobileNo: lorder?.mobileNo,
      email: lorder?.email,
      invoiceNo: lorder?.invoiceNo,
      tableNo: lorder?.tableNo.toString() ?? "",
      floorNo: lorder?.floorNo,
      invoiceTypeId: lorder?.invoiceTypeId,
      amount: orderMatch?.amount ?? "0",
      taxAmount: orderMatch?.taxAmount ?? '0',
      netAmount: orderMatch?.netAmount ?? "0",
      invoiceDate: lorder?.invoiceDate,
      orderTime: lorder?.orderTime.toString() ?? "",
      postedDate: (lorder?.createdOn as String?) ?? DateTime.now().toIso8601String(),
      postedUserID: uProvider.userId.toString(),
      postedUserName: uProvider.firstName,
      orderCompletedDate: lorder?.orderCompletedDate,
      orderCompletedUserName: lorder?.orderCompletedUserName,
      notes: notes,
      kotNo: lorder?.kotNo ?? "",
      salesInvoiceLines: await mergeOrderLineWithAddOns(
        lorder!,
        forVoid: voidOrder,
      ),
    );
    return finalOrder;
  }

  Future<List<Orders>> fetchDataBasedOnFlag() async {
    flagBasedOrders = await OrdersDao().queryRowsBasedOnFlag();
    return flagBasedOrders;
  }

  Future<void> voidOrder(Orders order, BuildContext context) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    try {
      final Response res2 = await _provider.post(
        '/SalesInvoiceAPI/UpdateStatus',
        jsonEncode({
          "id": 0,
          "salesInvoiceId": order.salesInvoiceId,
          "companyId": uProvider.userData.companyid,
          "status": 5,
          "userId": uProvider.userData.userId,
          "value1": "",
          "value2": "",
          "value3": "",
          "value4": "",
          "value5": "",
          "value6": "",
          "value7": "",
          "value8": "",
          "value9": "",
          "value10": "",
          "value11": "",
          "value12": "",
          "value13": "",
          "value14": "",
          "value15": "",
          "value16": "",
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.userData.token}',
          'userid': '${uProvider.userData.userId}',
        },
      ) as Response;
      if (res2.statusCode == 200) {

        await OrdersDao().updateStatus((order.invoiceNo as String?) ?? '', OrderStatus.cancelled);
        uProvider.gorder = null;
        notifyListeners();

    SnackbarService.rawSnackbar(
      backgroundColor: Colors.green,
      message: "Success",
      duration: const Duration(seconds: 2),);
      }
    } catch (e) {
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Cancel order Failed",
        duration: const Duration(seconds: 2),);
    }
  }

  void toggleOrderSection() {
    orderSectionVisible = !orderSectionVisible;
    notifyListeners();
  }

  void changed(String query) {
    filteredCompleteServerOrders = completeServerOrders
        .where((e) => ((e.invoiceNo.toString().toLowerCase())
                .contains(query.toLowerCase()) ||
            (e.tableNo.toString().toLowerCase())
                .contains(query.toLowerCase()) ||
            (e.customerName.toString().toLowerCase())
                .contains(query.toLowerCase())),)
        .toList();
    notifyListeners();
  }

  Future<void> fetchAndStoreSplitData(
    BuildContext context,
    String? id,
  ) async {
    final currentContext = context;
    final String companyId = Provider.of<UserProvider>(currentContext, listen: false)
        .userData
        .companyid
        .toString();
    final Response response = await _provider.get(
      '/POSOrder/GetCompletePOSSplit?Id=$id&CompanyId=$companyId',
    ) as Response;
    if (response.statusCode == status_code_constants.StatusCodes.success) {
      if (!currentContext.mounted) return;
      await orderLineWithNewId(
        response,
        currentContext,
      );
    }
  }

  /// Delete all orders, order lines, and pos addons from database
  Future<void> deleteAllOrders() async {
    try {
      await OrdersDao().deleteCompleteRows();
      await OrderLineDao().deleteCompleteRows();
      await PosAddOnsDao().deleteCompleteRows();
    } catch (e) {
      log('Error deleting all orders: $e');
      rethrow;
    }
  }

  /// Get order by invoice number
  Future<Orders?> getOrderByInvoiceNo(String? invoiceNo) async {
    try {
      return await OrdersDao().queryAllRowsByIds(invoiceNo);
    } catch (e) {
      log('Error getting order by invoice number: $e');
      return null;
    }
  }

  @override
  void disposeValues() {
    isOrderApiLoading = false;
    orderSectionVisible = true;
    ordersFromServer = [];
    orderLinesFromServer = [];
    orderLinesFromDB = [];
    posAddonsFromServer = [];
    tablesInFloors = [];
    // localOrderLineId cleared
    completeServerOrders = [];
    completeServerOrderLines = [];
    completeServerPosAddOns = [];
    orderTypeModel = [];
    orderSectionVisible = true;

  }
}
