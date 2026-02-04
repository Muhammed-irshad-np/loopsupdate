import 'dart:convert';
import 'dart:developer';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatNum;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/home/home.dart' show DropDownMenu;
import 'package:f2cflutter/features/home/home.dart' show EditOrderPopup;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns;
import 'package:f2cflutter/features/products/data/datasources/addons_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/products/data/models/category_model.dart' show Categories, SubCategories, SubCategoryItemsBasedOnCategory;
import 'package:f2cflutter/features/products/products.dart' show headerCategoryCard, subCategoryTabItem, addCustomizationsWidget, orderLineCard, voidOrderLineDialog;
import 'package:f2cflutter/features/products/products.dart' show ProductLoader;
import 'package:f2cflutter/features/products/products.dart' show Products;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/products/products.dart' show gridSubCategoryCard;
import 'package:f2cflutter/features/tables/tables.dart' show TableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show NetworkProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ScrollListeningProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/utils/internet_connectivity_check.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sticky_headers/sticky_headers.dart';

class ProductsScaleDesign extends StatefulWidget {
  const ProductsScaleDesign({super.key});

  @override
  State<ProductsScaleDesign> createState() => ProductsScaleDesignState();
}

class ProductsScaleDesignState extends State<ProductsScaleDesign>
    with TickerProviderStateMixin {

  TextEditingController searchController = TextEditingController();
  TextEditingController notesController = TextEditingController();
  FocusNode notesFocusNode = FocusNode();
  TabController? tabController;
  List<SubCategories> subCategories = [];
  List<SubCategoryItemsBasedOnCategory> subCategoryProducts = [];
  List<OrderLine> orderLines = [];
  String? selectedTable;
  String? selectedTableId;
  Orders? lorder;
  List<PosAddOns> cardSpecificAddons = [];
  List<SubCategoryItemsBasedOnCategory> selectedSubCategoryProducts = [];
  List<Orders> orders = [];
  List<Orders> serverOrders = [];
  Categories? selectedCategory;
  bool isConnecting = false;

  int initialClick = 0;
  double? totalnet = 0, totalamt = 0, totalqty = 0, totaltax = 0;
  bool printEnabled = false;
  bool isLoading = false;
  int lastSyncVersion = 0;

  @override
  void initState() {
    super.initState();
    notesController.addListener(_onNotesChanged);
    Future.delayed(const Duration(seconds: 0), () {
      log("initstate working");
      if (!mounted) return;
      fetchAndStoreProducts(context);
    });
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      context.read<ScrollListeningProvider>().listenScroll();
    });

    tabController = TabController(length: 0, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    log("didchanges working");

    fetchAndStoreOrders();

  }

  @override
  void dispose() {
    tabController!.dispose();
    notesController.removeListener(_onNotesChanged);
    notesFocusNode.dispose();
    super.dispose();
  }

  void _onNotesChanged() {
    if (lorder != null) {
      lorder!.notes = notesController.text;
    }
  }

  Future<void> fetchAndStoreOrders() async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);

    await fetchOrdersFromOrderDao();

    bool selectedOrderStillValid = false;
    if (lorder != null) {
      selectedOrderStillValid =
          orders.any((order) => order.invoiceNo == lorder!.invoiceNo);
    }

    if (lorder != null &&
        selectedOrderStillValid &&
        lorder!.vflag != "5" &&
        lorder!.vflag != "4") {

      final String orderNotes = lorder?.notes?.toString() ?? "";

      if ((!notesFocusNode.hasFocus && notesController.text != orderNotes)) {
        notesController.text = orderNotes;
      }
      setOrder(lorder?.invoiceNo as String?);
      selectedTable = (lorder!.invoiceNo as String?) ?? "";
      selectedTableId = lorder?.salesInvoiceId.toString() ?? "";
    } else if (orders.isNotEmpty) {

      uProvider.gorder = orders.last;
      lorder = uProvider.gorder;
      final String orderNotes = lorder?.notes?.toString() ?? "";
      if ((!notesFocusNode.hasFocus && notesController.text != orderNotes)) {
        notesController.text = orderNotes;
      }
      selectedTable = (lorder!.invoiceNo as String?) ?? "";
      selectedTableId = lorder?.salesInvoiceId.toString() ?? "";
    } else {

      selectedTable = null;
      selectedTableId = null;
      lorder = null;
      uProvider.gorder = null;
      if (!notesFocusNode.hasFocus) {
        notesController.clear();
      }
    }

    await fetchTableSpecificOrderLines();
  }

  Future<void> fetchAndStoreProducts(BuildContext context) async {
    final oProvider = Provider.of<OrdersProvider>(context, listen: false);
    oProvider.orderSectionVisible = true;
    lorder = Provider.of<UserProvider>(context, listen: false).gorder;
    oProvider.changeLoaderOnOrderSubmit(status: false);
    await fetchCategoriesAndProducts();
  }

  Future<void> fetchCategoriesAndProducts() async {
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    await pProvider.fetchProductsFromDb();
    await pProvider.fetchCategories();
    await fetchCategoryWiseCount();
    await fetchAndStoreOrders();
  }

  Future<void> onHeaderCategoryCardTap(Categories category) async {
    subCategories.clear();
    subCategoryProducts.clear();
    final Map<String, dynamic> checkinternet = await NetworkChecker().isAvailable as Map<String, dynamic>;
    if (!(checkinternet['status'] as bool? ?? false) &&
        (category.categoryId == "C0" || category.categoryId == "C1")) {
      return;
    }
    if (!mounted) return;
    Provider.of<ProductsProvider>(context, listen: false)
        .categories
        .map<bool>((item) => item.isSelectedCategory = false)
        .toList();

    selectedCategory = category;
    category.isSelectedCategory = true;

    subCategories = await fetchSubCategories(category);
    subCategoryProducts = await fetchCategoryWiseSubCategories(category, 'All');

    await fetchOrdersFromOrderDao();
    await fetchOrdersFromOrderLineDao();
    isActiveOrNot();
    await fetchTableSpecificOrderLines();

  }

  void isActiveOrNot() {

    final productsProvider = context.read<ProductsProvider>();
    if (productsProvider.orderLinesUnique.isNotEmpty) {
      for (var i = 0; i < subCategoryProducts.length; i++) {
        final bool isContains = productsProvider.orderLinesUnique.any((OrderLine e) =>
            subCategoryProducts[i].code?.toString() == (e.code.toString()),);

        if (isContains) {
          setState(() {
            subCategoryProducts[i].isSelectedSubCategoryItem = true;
          });
        } else {
          setState(() {
            subCategoryProducts[i].isSelectedSubCategoryItem = false;
          });
        }
      }
    }
  }

  Future<List<SubCategories>> fetchSubCategories(Categories category) async {
    final response = await Provider.of<ProductsProvider>(context, listen: false)
        .fetchSubCategories(context, category.categoryId!);

    if (response.isNotEmpty) {
      response
          .map((Products e) => subCategories.add(
              SubCategories(subCategoryName: e.subCategoryName.toString()),),)
          .toList();
      subCategories.insert(0, SubCategories(subCategoryName: "All"));
      if (category.categoryId == "C1") {
        subCategories.clear();
        subCategories.insert(0, SubCategories(subCategoryName: "All"));
        tabController = TabController(length: 1, vsync: this);
        return subCategories;
      } else {
        tabController =
            TabController(length: subCategories.length, vsync: this);
      }
      return subCategories;
    } else {
      return [];
    }
  }

  Future<void> fetchCategoryWiseCount() async {
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    for (final element in pProvider.categories) {
      final response = await pProvider.fetchCategoryWiseSubCategories(
          context, element.categoryName!, "All",);
      if (response.isNotEmpty) {
        element.count = response.length;
      } else {
        element.count = 0;
      }
    }
  }

  Future<List<SubCategoryItemsBasedOnCategory>> fetchCategoryWiseSubCategories(
      Categories category, String subCategoryName,) async {
    final response = await Provider.of<ProductsProvider>(context, listen: false)
        .fetchCategoryWiseSubCategories(
            context, category.categoryName!, subCategoryName,);
    if (response.isNotEmpty) {
      response
          .map((Products item) => subCategoryProducts.add(
              SubCategoryItemsBasedOnCategory(
                  id: item.productId.toString(),
                  productId: item.productId.toString(),
                  categoryId: item.categoryId.toString(),
                  categoryName: item.categoryName,
                  subCategoryId: item.subCategoryId.toString(),
                  subCategoryName: item.subCategoryId.toString(),
                  productAddOn: item.haveAddon == true ? "1" : "0",
                  productCondition: (item.productCondition as String?) ?? "",
                  name: item.productName,
                  code: item.productId.toString(),
                  tax: item.tax,
                  description: item.productDescription,
                  rate: item.rate.toString(),
                  deviceId: item.deviceId.toString(),
                  taxId: item.taxId.toString(),),),)
          .toList();
      return subCategoryProducts;
    } else {
      return [];
    }
  }

  Future<List<Orders>> fetchOrdersFromOrderDao() async {
    orders = await OrdersDao().queryAllRows();
    final idSet = <String>{};
    final distinct = <Orders>[];
    for (var d in orders) {

      if (d.invoiceNo != null &&
          d.vflag != "5" &&
          d.vflag != "4" &&
          (d.invoiceTypeId == "10" ||
              d.invoiceTypeId == "20" ||
              d.invoiceTypeId == "30")) {
        if (!idSet.contains(d.invoiceNo)) {
          if (idSet.add((d.invoiceNo as String?) ?? "")) {
            distinct.add(d);
          }
        }
      }
    }

    orders = distinct;
    return orders;
  }

  Future<List<OrderLine>> fetchOrdersFromOrderLineDao() async {
    orderLines = await OrderLineDao().queryAllRows();
    return orderLines;
  }

  Future<List<OrderLine>> fetchOrderLineDao(String? orderid) async {
    if (orderid == null) {
      orderLines = [];
      return orderLines;
    }
    orderLines = await OrderLineDao().queryOrderRows(orderid);
    return orderLines;
  }

  int updateBtnCheck = 0;
  int updateBtnCheckForString = 0;

  Future<List<OrderLine>> fetchTableSpecificOrderLines() async {
    final productsProvider = context.read<ProductsProvider>();
    productsProvider.orderLinesUnique.clear();
    productsProvider.orderLines.clear();

    await fetchOrdersFromOrderLineDao();
    final List<Products> productsFromServer = await ProductsDao().queryAllRows();
    for (Products product in productsFromServer) {
      for (OrderLine line in orderLines) {
        if (line.code == product.productId.toString()) {
          line.deviceId = product.deviceId.toString();
        }
      }
    }

    if (orderLines.isNotEmpty) {
      productsProvider.orderLinesUnique = orderLines
          .where(
              (element) => element.salesInvoiceId.toString() == selectedTableId,)
          .where(
              (element) => double.parse(element.qty?.toString() ?? "0.0") > 0.0,)
          .where((element) => element.deleted == 0)
          .toList();
    }

    final List<OrderLine> olineList = [];
    final Set<String> processedIds = <String>{};

    for (OrderLine line in productsProvider.orderLinesUnique) {
      if (line.salesInvoiceLineId == null) {
        olineList.add(line);
      } else {
        final String lineId = line.salesInvoiceLineId.toString();
        if (!processedIds.contains(lineId)) {
          processedIds.add(lineId);
          olineList.add(line);
        } else {

          await OrderLineDao()
              .deleteRow(line.salesInvoiceId.toString(), line.id.toString());
        }
      }
    }

    productsProvider.orderLinesUnique = olineList;
    if (mounted) {
      await Provider.of<OrdersProvider>(context, listen: false)
          .setCustomizations(
              orderLines: productsProvider.orderLinesUnique,
              orderId: selectedTableId,);
    }

    totalamt = 0;
    totalqty = 0;
    totaltax = 0;
    totalnet = 0;
    updateBtnCheck = 0;
    updateBtnCheckForString = 0;
    for (var i = 0; i < productsProvider.orderLinesUnique.length; i++) {
      if (productsProvider.orderLinesUnique[i].vflag == null) {
        updateBtnCheck = 1;
      }

      final bool hasServerLineId =
          productsProvider.orderLinesUnique[i].salesInvoiceLineId != null &&
              productsProvider.orderLinesUnique[i].salesInvoiceLineId != "";

      log("OrderLine $i: vflag = '${productsProvider.orderLinesUnique[i].vflag}', salesInvoiceLineId = '${productsProvider.orderLinesUnique[i].salesInvoiceLineId}', hasServerLineId = $hasServerLineId");

      if (hasServerLineId) {
        log("Found submitted item with salesInvoiceLineId: ${productsProvider.orderLinesUnique[i].salesInvoiceLineId} - Setting updateBtnCheckForString = 1");
        setState(() {
          updateBtnCheckForString = 1;
        });
      }

      setState(() {
        totalamt = totalamt! +
            (double.parse(
                    productsProvider.orderLinesUnique[i].amount.toString(),) *
                double.parse(
                    productsProvider.orderLinesUnique[i].qty?.toString() ??
                        "0",));
        totalqty = totalqty! +
            double.parse(
                productsProvider.orderLinesUnique[i].qty?.toString() ?? "0",);
        totaltax = totaltax! +
            double.parse(
                productsProvider.orderLinesUnique[i].taxAmount?.toString() ??
                    "0",);
        totalnet = totalnet! +
            double.parse(
                productsProvider.orderLinesUnique[i].netAmount?.toString() ??
                    "0",);
      });
    }

    log("Final button state: updateBtnCheck = $updateBtnCheck, updateBtnCheckForString = $updateBtnCheckForString");
    setState(() {});
    return productsProvider.orderLinesUnique;
  }

  Future<void> checknetwork() async {
    await Provider.of<NetworkProvider>(context, listen: false).checkInternet();
  }

  Future<void> onQuantityPress(int index, {bool isSubtract = false}) async {
    final productsProvider = context.read<ProductsProvider>();
    try {
      var taxperc = productsProvider.orderLinesUnique[index].tax?.split("/");
      taxperc ??= ["0", "0"];
      final taxperc1 = double.parse(taxperc[1]) / 100;

      if (isSubtract &&

          double.parse(productsProvider.orderLinesUnique[index].qty
                          ?.toString() ??
                      '0.0',)
                  .round() ==
              1) {
        await Provider.of<OrdersProvider>(context, listen: false)
            .changesForOrderLinesAndPosAddOns(
                context: context,
                orderLine: productsProvider.orderLinesUnique[index],
                orderNumber: lorder!.invoiceNo?.toString(),
                taxPercentage: taxperc1,);
      } else {
        await OrderLineDao().insertOrUpdateForFetchingwithOrderlineId(OrderLine(
            id: productsProvider.orderLinesUnique[index].id,
            createdOn: DateTime.now(),
            salesInvoiceId:
                productsProvider.orderLinesUnique[index].salesInvoiceId,
            companyId: Provider.of<UserProvider>(context, listen: false)
                .userData
                .companyid
                .toString(),
            categoryId: productsProvider.orderLinesUnique[index].categoryId,
            subCategoryId:
                productsProvider.orderLinesUnique[index].subCategoryId,
            deleted:
                (isSubtract && double.parse(productsProvider.orderLinesUnique[index].qty?.toString() ?? "0.0").round() == 1)
                    ? 1
                    : 0,
            postedDate: DateTime.now().toIso8601String(),
            postedUserName: Provider.of<UserProvider>(context, listen: false)
                .user
                .firstName
                .toString(),
            code: productsProvider.orderLinesUnique[index].code,
            productId: productsProvider.orderLinesUnique[index].code,
            productName: productsProvider.orderLinesUnique[index].productName,
            addOn: productsProvider.orderLinesUnique[index].addOn,
            productCondition:
                productsProvider.orderLinesUnique[index].productCondition,
            customized: productsProvider.orderLinesUnique[index].customized,
            postedUserId: Provider.of<UserProvider>(context, listen: false)
                .user
                .userId
                .toString(),
            tableName: lorder?.tableNo.toString() ?? "",
            qty: isSubtract ? '-1' : '1',
            amount: isSubtract
                ? "-${productsProvider.orderLinesUnique[index].amount ?? "0"}"
                : productsProvider.orderLinesUnique[index].amount,
            tax: productsProvider.orderLinesUnique[index].tax,
            taxPerc: taxperc[1].toString(),
            taxAmount: isSubtract
                ? -(double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") *
                    taxperc1)
                : (double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") *
                    taxperc1),
            netAmount: isSubtract
                ? -((double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") * taxperc1) + double.parse((productsProvider.orderLinesUnique[index].amount ?? "0.0")))
                : ((double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") * taxperc1) + double.parse((productsProvider.orderLinesUnique[index].amount ?? "0.0"))),
            deviceId: productsProvider.orderLinesUnique[index].deviceId,),);
        await OrdersDao().insertOrUpdateForFetching1(Orders(
            salesInvoiceId: lorder?.salesInvoiceId,
            invoiceNo: lorder?.invoiceNo,
            amount: isSubtract
                ? "-${productsProvider.orderLinesUnique[index].amount ?? "0"}"
                : productsProvider.orderLinesUnique[index].amount,
            taxAmount: isSubtract
                ? "-${double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") * taxperc1}"
                : (double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") *
                        taxperc1)
                    .toString(),
            netAmount: isSubtract
                ? "-${(double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") *
                                taxperc1) +
                            double.parse((productsProvider.orderLinesUnique[index].amount
                                .toString()),)}"
                : ((double.parse(productsProvider.orderLinesUnique[index].amount ?? "0.0") *
                            taxperc1) +
                        double.parse((productsProvider.orderLinesUnique[index].amount ?? "0.0")))
                    .toString(),),);
      }

      final List<OrderLine> orderLinesUniques = await fetchTableSpecificOrderLines();
      for (var j = 0; j < subCategoryProducts.length; j++) {
        var k = 0;
        for (var i = 0; i < orderLinesUniques.length; i++) {
          if (subCategoryProducts[j].productId?.toString() ==
              productsProvider.orderLinesUnique[i].code.toString()) {
            k = 1;
            break;
          }
        }
        if (k == 1) {
          setState(() {
            subCategoryProducts[j].isSelectedSubCategoryItem = true;
          });
        } else {
          setState(() {
            subCategoryProducts[j].isSelectedSubCategoryItem = false;
          });
        }
      }

    } catch (e) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try again',
          duration: const Duration(seconds: 2),
          );
    }
  }

  Future<void> onSubCategoryItemsTap(int index) async {
    final taxperc = subCategoryProducts[index].tax?.split("/");
    final taxperc1 = double.parse(taxperc![1]) / 100;
    if (lorder?.invoiceNo != null) {
      log("on sub category sucess");
      await OrderLineDao().insertOrUpdateForFetching(OrderLine(
          salesInvoiceId: lorder?.salesInvoiceId,
          invoiceNo: lorder?.invoiceno.toString() ?? "",
          companyId: Provider.of<UserProvider>(context, listen: false)
              .userData
              .companyid
              .toString(),
          categoryId: subCategoryProducts[index].categoryId,
          subCategoryId: subCategoryProducts[index].subCategoryId.toString(),
          deleted: 0,
          productAddOn: subCategoryProducts[index].productAddOn ?? "",

          productCondition:
              subCategoryProducts[index].productCondition.toString(),
          postedDate: DateTime.now().toIso8601String(),
          postedUserId: Provider.of<UserProvider>(context, listen: false)
              .user
              .userId
              .toString(),
          postedUserName: Provider.of<UserProvider>(context, listen: false)
              .user
              .firstName
              .toString(),
          code: subCategoryProducts[index].productId?.toString(),
          productName: subCategoryProducts[index].name,
          tableName: lorder?.tableNo.toString() ?? "",
          qty: '1',
          amount: subCategoryProducts[index].rate.toString(),
          rate: subCategoryProducts[index].rate,
          tax: subCategoryProducts[index].tax.toString(),
          taxPerc: taxperc[1].toString(),
          taxId: int.parse(taxperc[1]),
          taxAmount:
              (double.parse(subCategoryProducts[index].rate!) * taxperc1),
          netAmount:
              ((double.parse(subCategoryProducts[index].rate!) * taxperc1) +
                  double.parse((subCategoryProducts[index].rate!))),
          deviceId: subCategoryProducts[index].deviceId.toString(),),);

      await OrdersDao().insertOrUpdateForFetching1(Orders(
          salesInvoiceId: lorder?.salesInvoiceId,
          invoiceNo: lorder?.invoiceNo,

          amount: subCategoryProducts[index].rate ?? "0.0",
          taxAmount:
              (double.parse(subCategoryProducts[index].rate ?? '0') * taxperc1)
                  .toString(),
          netAmount: ((double.parse(subCategoryProducts[index].rate ?? '0') *
                      taxperc1) +
                  double.parse((subCategoryProducts[index].rate ?? '0')))
              .toString(),),);
    }
    log("on sub category error");
    await refreshOrderLine(index);

  }

  Future<void> refreshOrderLine(int index) async {
    final List<OrderLine> orderLinesUnique = await fetchTableSpecificOrderLines();
    for (final element in orderLinesUnique) {
      if (element.code.toString() ==
          subCategoryProducts[index].productId?.toString()) {
        setState(() {
          subCategoryProducts[index].isSelectedSubCategoryItem = true;
        });
      }
    }

  }

  Future<void> setOrder(String? orderid) async {
    if (!mounted) return;
    Provider.of<UserProvider>(context, listen: false).gorder =
        await OrdersDao().queryAllRowsByIds(orderid);
    if (!mounted) return;
    lorder = Provider.of<UserProvider>(context, listen: false).gorder;
    selectedTableId = lorder?.salesInvoiceId?.toString();

    final String orderNotes = lorder?.notes?.toString() ?? "";
    if (!notesFocusNode.hasFocus && notesController.text != orderNotes) {
      notesController.text = orderNotes;
    }
  }

  Future<void> onKOTPrintFromPopUp(Orders finalOrder) async {
    if (!mounted) return;
    try {
      final productsProvider =
          Provider.of<ProductsProvider>(context, listen: false);
      await productsProvider.kotPrintFromPopup(context, finalOrder);
      if (!mounted) return;
    } catch (e) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try again',
          duration: const Duration(milliseconds: 800),
          );
    }
  }

  Future<void> onSyncOrderFromPopUp(Orders finalOrder) async {
    if (!mounted) return;
    try {
      final orderProvider = Provider.of<OrdersProvider>(context, listen: false);
      final productsProvider =
          Provider.of<ProductsProvider>(context, listen: false);

      await orderProvider.syncOrderFromOrderScreen(context, finalOrder);
      if (!mounted) return;

      productsProvider.orderLinesUnique.clear();
      productsProvider.orderLines.clear();

      await setOrder(finalOrder.invoiceNo as String?);
      if (!mounted) return;

      await fetchOrdersFromOrderDao();
      await fetchOrdersFromOrderLineDao();
    } catch (e) {
      log("Error in onSyncOrderFromPopUp: $e");
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try again',
          duration: const Duration(milliseconds: 800),
          );
    }
  }

  Future<bool> checkSameLorder() async {
    final Orders? ordersFromDb =
        await OrdersDao().queryAllRowsByIds((lorder?.invoiceNo as String?) ?? "");
    final String customerName = (ordersFromDb!.customerName as String?) ?? "";
    final String vflag = ordersFromDb.vflag == null ? "null" : ordersFromDb.vflag ?? "null";
    final String orderType = ordersFromDb.invoiceTypeId ?? "";
    final String lorderVflag = lorder?.vflag ?? "null";
    if (lorder!.customerName != customerName &&
        lorderVflag != vflag &&
        lorder!.invoiceTypeId != orderType) {
      return false;
    } else {
      return true;
    }
  }

  Future<void> onOrderSubmit(Orders finalOrder) async {
    final orderProvider = Provider.of<OrdersProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final productsProvider =
        Provider.of<ProductsProvider>(context, listen: false);
    final bool ifExists = await checkSameLorder();

    if (ifExists) {

      userProvider.checkupdate = 1;
      await checknetwork();
      if (!mounted) return;
      if (Provider.of<NetworkProvider>(context, listen: false).networkStatus ==
          true) {
        try {
          orderProvider.changeLoaderOnOrderSubmit(status: true);
          final Orders? orderMatch =
              await OrdersDao().queryAllRowsByIds(lorder?.salesInvoiceId);
          final body = {
            "salesInvoiceId": int.parse(lorder?.salesInvoiceId ?? "0"),
            "proformaInvoiceId": 0,
            "quoteId": 0,
            "companyId": userProvider.userData.companyid ?? 0,
            "paxCount": lorder!.paxCount ?? 0,
            "tableMasterId": lorder!.tableMasterId ?? 0,
            "invoiceNo": lorder!.invoiceNo ?? "",
            "customerName": lorder!.customerName,
            "customerId": lorder!.customerId,
            "customerContactId": lorder!.customerContactId,
            "notes": finalOrder.notes,
            "invoiceTypeId": int.parse(lorder!.invoiceTypeId ?? "0"),
            "voucherId": null,
            "paymentTermId": null,
            "dueOn": lorder!.dueOn,
            "invoiceDate": lorder!.invoiceDate,
            "bankId": null,
            "exRate": 1,
            "currencyId": 0,
            "isPosted": false,
            "isCreditNote": false,
            "isCollected": false,
            "isActive": true,
            "isRevised": false,
            "revisionNo": 0,
            "amount": int.parse(orderMatch?.amount ?? "0"),
            "taxAmount": int.parse(orderMatch?.taxAmount ?? "0"),
            "discount": 0,
            "discountPerc": 0,
            "discountedAmount": 0,
            "collectedAmount": 0,
            "creditnoteAmount": 0,
            "tipAmount": 0,
            "netAmount": int.parse(orderMatch?.netAmount ?? "0"),
            "createdBy": lorder!.createdBy ?? userProvider.user.userId,
            "createdOn": lorder!.createdOn ?? DateTime.now().toIso8601String(),
            "modifiedBy": 0,
            "modifiedOn":
                lorder!.modifiedOn ?? DateTime.now().toIso8601String(),
            "message": "",
            "totalRecords": 0,

            "pOSSale": {
              "posSaleId": lorder?.salesInvoiceId ?? 0,
              "tableMasterId": 0,
              "salesInvoiceId": lorder?.salesInvoiceId ?? 0,
              "companyId": userProvider.userData.companyid,
              "paxCount": lorder?.paxCount,
              "isCompleted": true,
              "isActive": true,
              "createdBy": lorder?.createdBy ?? userProvider.userData.userId,
              "createdOn":
                  lorder?.createdOn ?? DateTime.now().toIso8601String(),
              "modifiedBy": 0,
              "kotNo": "string",
              "voidNo": "string",
              "kot": "string",
              "modifiedOn":
                  lorder?.modifiedOn ?? DateTime.now().toIso8601String(),
            },
            "salesInvoiceLines": await orderProvider.mergeOrderLineWithAddOns(
              lorder!,
              forVoid: false,
            ),
          };
          if (!mounted) return;

          final http.Response resp = await orderProvider.savePOSOrder(body, context);
          if (!mounted) return;

          if (resp.statusCode == 200) {
            if (!mounted) return;
            final totalOrders =
                await Provider.of<OrdersProvider>(context, listen: false)
                    .fetchSingleOrderFromServer(
                        context, resp.body, userProvider.userData.companyid!,);
            if (!mounted) return;
            if (!mounted) return;
            final Orders createdOrder =
                Orders.fromMapFromServer(jsonDecode(totalOrders.body) as Map<String, dynamic>);

            log("Server response order lines count: ${createdOrder.salesInvoiceLines?.length ?? 0}");
            if (createdOrder.salesInvoiceLines != null) {
              for (int i = 0; i < createdOrder.salesInvoiceLines!.length; i++) {
                log("Server OrderLine $i: vflag = '${createdOrder.salesInvoiceLines![i].vflag}', productName = '${createdOrder.salesInvoiceLines![i].productName}'");
              }
            }

            await OrdersDao()
                .deleteSingleOrder(lorder?.salesInvoiceId.toString() ?? '');
            if (!mounted) return;

            await OrdersDao().insertOrUpdateForFetching(createdOrder, context);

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

            lorder = createdOrder;
            userProvider.gorder = createdOrder;
            if (createdOrder.notes != null) {
              notesController.text = createdOrder.notes.toString();
            }

            if (createdOrder.messageId == "20") {
              SnackbarService.rawSnackbar(
                  backgroundColor: Colors.red,
                  message: (createdOrder.message as String?) ?? "",
                  duration: const Duration(seconds: 3),
                  );
              initialClick = 0;

              updateBtnCheck = 1;
              userProvider.checkupdate = 0;
              orderProvider.changeLoaderOnOrderSubmit(status: false);
            } else {
              if (!mounted) return;
              await productsProvider.kotPrintWithoutStatus(context, finalOrder);
              if (!mounted) return;
              orderProvider.changeLoaderOnOrderSubmit(status: false);

              await fetchTableSpecificOrderLines();

              setState(
                () {
                  initialClick = 0;
                  userProvider.checkupdate = 0;
                },
              );

            }
          } else {
            initialClick = 0;

            updateBtnCheck = 1;
            userProvider.checkupdate = 0;
          }
        } catch (e) {
          orderProvider.changeLoaderOnOrderSubmit(status: false);
          SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'Try again',
              duration: const Duration(seconds: 2),
              );
          userProvider.userupdate = 1;

        }
        updateBtnCheck = 1;
        userProvider.userupdate = 1;
        orderProvider.changeLoaderOnOrderSubmit(status: false);
      } else {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Check your network connection',
            duration: const Duration(seconds: 2),
            );
      }
    } else {
      if (!ifExists) {

        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Order details are edited',
            duration: const Duration(seconds: 2),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return AnimatedCrossFade(
      crossFadeState:
          isLoading ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      duration: const Duration(milliseconds: 100),
      firstChild: Padding(
        padding: EdgeInsets.only(top: 100.sh),
        child: Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SpinKitDualRing(
              color: themeProvider.secondaryHeaderColor,
              size: 50.0,
            ),

          ],
        ),),
      ),
      secondChild: Consumer<ProductsProvider>(
        builder: (context, data, child) {
          if (data.syncVersion != lastSyncVersion) {
            lastSyncVersion = data.syncVersion;
            log("PRODUCTS UI: Sync version changed to $lastSyncVersion. Triggering local refresh.");
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _refreshProductsUI();
              }
            });
          }
          return data.products.isEmpty
              ? Container(
                  color: themeProvider.shadowColor,
                  child: Center(
                    child: Text(
                      'No products found',
                      style: kBodyTitleSB.copyWith(
                          color: themeProvider.secondaryHeaderColor,),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Container(
                    color: themeProvider.shadowColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Provider.of<OrdersProvider>(context, listen: false)
                                .isOrderApiLoading
                            ? loaderWidget()
                            : Provider.of<OrdersProvider>(context,
                                        listen: false,)
                                    .isCustomizedProductLoading
                                ? loaderWidget(isOrder: false)
                                : _categoriesAndPlaceOrderSection(),
                      ],

                    ),
                  ),
                );
        },
      ),
    );
  }

  Widget loaderWidget({bool isOrder = true}) {
    return ProductLoader(isOrder: isOrder);
  }

  Row _categoriesAndPlaceOrderSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: themeProvider.shadowColor,

          width: context.read<OrdersProvider>().orderSectionVisible
              ?

              805.sw
              :

              1050.sw,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _categoriesListView(),
              Container(
                color: themeProvider.shadowColor,

                width: context.read<OrdersProvider>().orderSectionVisible
                    ?

                    812.sw

                    : 1060.sw,
                child: Divider(
                  height: 0,
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
              if (subCategories.isNotEmpty) ...[
                SizedBox(
                    child: _tabBarSection(
                        context.read<OrdersProvider>().orderSectionVisible,),),
              ] else ...[
                Container(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  color: themeProvider.shadowColor,
                ),
              ],
            ],
          ),
        ),
        context.watch<OrdersProvider>().orderSectionVisible
            ? SizedBox(
                width: 310.sw,
                height:

                    763.sh,
                child: _placeOrderSection(),
              )
            : InkWell(
                onTap: () =>
                    context.read<OrdersProvider>().toggleOrderSection(),
                child: Padding(
                  padding:
                      EdgeInsets.only(left: 0.sw, top: 30.sh, right: 30.sw),
                  child: Icon(
                    Icons.menu,
                    size: 30.sw,
                    color: themeProvider.secondaryHeaderColor,
                  ),
                ),
              ),
      ],
    );
  }

  Widget _categoriesListView() {
    return Container(

      height: 97.sh,

      padding: EdgeInsets.only(left: 24.sw, top: 16.sh, bottom: 17.sh),
      child: ListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: Provider.of<ProductsProvider>(context, listen: false)
              .categories
              .length,
          itemBuilder: (BuildContext context, int index) {
            return GestureDetector(
                onTap: () async {
                  await onHeaderCategoryCardTap(
                      Provider.of<ProductsProvider>(context, listen: false)
                          .categories[index],);
                },
                child: headerCategoryCard(
                    Provider.of<ProductsProvider>(context, listen: false)
                        .categories[index],),);
          },),
    );
  }

  Container _tabBarSection(bool rd) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
        color: themeProvider.shadowColor,
        padding:
            EdgeInsets.only(left: 24.sw, right: rd ? 24.sw : 0, top: 24.sw),
        child: DefaultTabController(
          length: subCategories.length,
          initialIndex: 0,
          child: StickyHeader(
            header: Container(
              color: themeProvider.primaryColor,
              child: TabBar(
                padding: EdgeInsets.all(4.sw),
                controller: tabController,
                isScrollable: true,
                unselectedLabelColor: themeProvider.scaffoldBackgroundColor,
                unselectedLabelStyle: kfDisplayTitleSB.copyWith(
                    color: themeProvider.scaffoldBackgroundColor,),
                labelStyle: kfDisplayTitleSB.copyWith(
                    color: themeProvider.primaryColor,),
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
                tabs: subCategories
                    .map(
                      (subCategory) => subCategoryTabItem(
                          categoryName: subCategory.subCategoryName,
                          context: context,
                          orderCount: 0,),
                    )
                    .toList(),
                onTap: (index) async {
                  subCategoryProducts.clear();
                  subCategoryProducts = [];
                  subCategoryProducts = await fetchCategoryWiseSubCategories(
                      selectedCategory!, subCategories[index].subCategoryName!,);

                  setState(
                    () {
                      isActiveOrNot();
                    },
                  );
                },
              ),
            ),
            content: Container(
              height: MediaQuery.of(context).size.height - 150,
              color: themeProvider.shadowColor,
              child: Padding(
                padding: EdgeInsets.only(top: 16.sw),
                child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    controller: tabController,
                    children: subCategories.map((data) {
                      return _tabPages();
                    }).toList(),),
              ),
            ),
          ),
        ),);
  }

  Widget _tabPages() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    final orderProvider = Provider.of<OrdersProvider>(context, listen: false);
    return subCategoryProducts.isEmpty
        ? Container(
            color: themeProvider.shadowColor,
          )
        : Padding(
            padding: EdgeInsets.only(bottom: 80.sh),
            child: Container(
              color: themeProvider.shadowColor,
              child: GridView.builder(
                  physics: const ScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          context.read<OrdersProvider>().orderSectionVisible
                              ? 4
                              : 6,

                      mainAxisSpacing: 20.sw,
                      crossAxisSpacing: 20.sh,
                      childAspectRatio: 1.25,),
                  itemCount: subCategoryProducts.length,
                  itemBuilder: (context, int index) {
                    log("orderSubmitVisible ${context.read<UserProvider>().orderSubmitVisible.toString()}");
                    log("ordervisible  ${context.read<UserProvider>().orderVisible.toString()}");
                    return GestureDetector(
                      onTap: lorder?.vflag == "3" ||
                              lorder?.vflag == "4" ||
                              lorder?.vflag == "5" ||
                              context.read<UserProvider>().orderSubmitVisible ==
                                      true &&
                                  context.read<UserProvider>().orderVisible ==
                                      false
                          ? null
                          : () async {
                              log("sucesss ++++++++++++++++");
                              if (subCategoryProducts[index].productAddOn ==
                                      "1" ||
                                  subCategoryProducts[index].productCondition ==
                                      "1") {
                                log("product addon sucess");

                                final List<Products> productsFromServer =
                                    await ProductsDao().queryAllRows();
                                final Products matchedProduct = productsFromServer
                                    .firstWhere((Products element) =>
                                        element.productId.toString() ==
                                        subCategoryProducts[index]
                                            .productId
                                            ?.toString(),);
                                try {

                                  if (matchedProduct.haveAddon == true) {
                                    matchedProduct.addOn =
                                        await MasterAddOnsDao()
                                            .queryAllRowsByIdAndAddOn(
                                                matchedProduct.productId
                                                    .toString(),
                                                "1",);
                                  }
                                  if (matchedProduct.productCondition == "1") {
                                    matchedProduct.conditions =
                                        await MasterAddOnsDao()
                                            .queryAllRowsByIdAndAddOn(
                                                matchedProduct.productId
                                                    .toString(),
                                                "0",);
                                  }

                                } catch (e) {
                                  orderProvider
                                      .changeLoaderOnCustomizedProduct(
                                          status: false,);
                                }
                                if (matchedProduct.conditions != null) {
                                  for (var i = 0;
                                      i < matchedProduct.conditions!.length;
                                      i++) {
                                    matchedProduct.conditions![i]
                                        .selectedPreference = false;
                                  }
                                }
                                if (matchedProduct.addOn != null) {
                                  for (var i = 0;
                                      i < matchedProduct.addOn!.length;
                                      i++) {
                                    matchedProduct.addOn![i].selectedAddOn =
                                        false;
                                    matchedProduct.addOn![i].toDeleteFromDb =
                                        false;
                                  }
                                }
                                if (!context.mounted) return;
                                await addCustomizationsWidget(
                                  matchedProduct,
                                  lorder,
                                  context1: context,
                                  refreshOrderLine: () async =>
                                      fetchTableSpecificOrderLines(),
                                );
                                if (!mounted) return;
                                await refreshOrderLine(index);
                              } else {
                                log("product addon error");
                                await onSubCategoryItemsTap(index);
                              }
                            },
                      child: index < subCategoryProducts.length
                          ? gridSubCategoryCard(subCategoryProducts[index])
                          : Container(),
                    );
                  },),
            ),
          );
  }

  Container _placeOrderSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final orderProvider = context.read<OrdersProvider>();
    final productsProvider = context.read<ProductsProvider>();
    final uProvider = context.read<UserProvider>();
    return Container(
      padding: const EdgeInsets.all(0),
      width: 310.sw,

      color: themeProvider.primaryColor,
      child: IntrinsicWidth(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                padding: EdgeInsets.only(top: 7.sh, left: 12.sw),
                child: Row(
                  children: [
                    Container(

                      height: 81.sh,
                      color: themeProvider.primaryColorDark,
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                orderProvider.toggleOrderSection();
                              },
                              child: Container(
                                  height: 81.sh,
                                  width: 40.sw,

                                  decoration: BoxDecoration(
                                    border: Border(
                                        right: BorderSide(
                                            width: 1.0,
                                            color: themeProvider
                                                .secondaryHeaderColor
                                                .withValues(alpha: 0.17),),),
                                    color: themeProvider.primaryColorDark,
                                  ),
                                  child: Icon(
                                    Icons.menu,
                                    color: themeProvider.secondaryHeaderColor,
                                  ),

                                  ),
                            ),
                            if (selectedTable != null) ...[_tableDropdown()],
                            if (selectedTable != null) ...[
                              Padding(
                                padding: EdgeInsets.only(
                                  left: 14.sw,
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: () async {
                                    showDialog<void>(
                                        barrierDismissible: true,
                                        context: context,
                                        builder: (
                                          BuildContext cxt,
                                        ) {
                                          return DropDownMenu(
                                            isVoid:
                                                (uProvider.voidOrderVisible ==
                                                        true &&
                                                    lorder!.vflag != "3" &&
                                                    lorder!.vflag != "4" &&
                                                    lorder!.vflag != "5"),
                                            isPrintKOT:
                                                !(uProvider.voidOrderVisible ==
                                                        true &&
                                                    lorder!.vflag != "3" &&
                                                    lorder!.vflag != "4" &&
                                                    lorder!.vflag != "5"),
                                            isLogout: false,
                                            children: Column(
                                              children: [
                                                if (uProvider
                                                        .editOrderVisible ==
                                                    true) ...[
                                                  ListTile(
                                                    onTap: () async {
                                                      await showDialog<void>(
                                                          barrierDismissible:
                                                              false,
                                                          context: context,
                                                          builder: (BuildContext
                                                              cxt,) {
                                                            final tableProvider =
                                                                context.read<
                                                                    TableProvider>();

                                                            int ordertype =
                                                                1; // default to dine-in
                                                            if (lorder!
                                                                    .invoiceTypeId ==
                                                                "10") {
                                                              ordertype =
                                                                  1; // Dine-in
                                                            } else if (lorder!
                                                                    .invoiceTypeId ==
                                                                "20") {
                                                              ordertype =
                                                                  2; // Take Away
                                                            } else if (lorder!
                                                                    .invoiceTypeId ==
                                                                "30") {
                                                              ordertype =
                                                                  3; // Delivery
                                                            }

                                                            return EditOrderPopup(
                                                                orderData:
                                                                    lorder,
                                                                ordertype:
                                                                    ordertype,
                                                                tables: tableProvider
                                                                    .tablesFromServer,
                                                                floors: tableProvider
                                                                    .floorsFromServer,);
                                                          },);
                                                      if (!mounted) return;

                                                      Navigator.of(context).pop();
                                                      setState(() {});
                                                      SchedulerBinding.instance
                                                          .addPostFrameCallback(
                                                              (timeStamp) async {
                                                        await fetchAndStoreOrders();
                                                      });
                                                    },
                                                    tileColor: themeProvider
                                                        .secondaryHeaderColor,
                                                    title: Text(
                                                      'Edit details',
                                                      style: kfDisplayTitleSB
                                                          .copyWith(
                                                              color: themeProvider
                                                                  .secondaryHeaderColor,),
                                                    ),
                                                  ),
                                                ],
                                                ListTile(
                                                  onTap: () async {
                                                    Navigator.of(context).pop();

                                                    showCupertinoDialog<void>(
                                                        context: context,
                                                        barrierDismissible:
                                                            false,
                                                        builder:
                                                            (BuildContext cxt) {
                                                          return CupertinoAlertDialog(
                                                              title: const Text(
                                                                  "Note!",),
                                                              content: const Text(
                                                                  "Are you sure you want to print KOT?",),
                                                              actions: [
                                                                CupertinoDialogAction(
                                                                  onPressed: productsProvider
                                                                          .deviceList
                                                                          .isNotEmpty
                                                                      ? () {
                                                                          Navigator.of(context).pop();

                                                                          printKOT();

                                                                        }
                                                                      : null,
                                                                  child:
                                                                      const Text(
                                                                          "YES",),
                                                                ),
                                                                CupertinoDialogAction(
                                                                  child:
                                                                      const Text(
                                                                          "NO",),
                                                                  onPressed:
                                                                      () {
                                                                    Navigator.of(context).pop();
                                                                  },
                                                                ),
                                                              ],);
                                                        },);
                                                  },
                                                  tileColor: themeProvider
                                                      .secondaryHeaderColor,
                                                  title: Text(
                                                    'Print KOT',
                                                    style: kfDisplayTitleSB
                                                        .copyWith(
                                                            color: themeProvider
                                                                .secondaryHeaderColor,),
                                                  ),
                                                ),
                                                if (uProvider
                                                            .voidOrderVisible ==
                                                        true &&
                                                    lorder!.vflag == null &&
                                                    updateBtnCheckForString !=
                                                        1) ...[
                                                  ListTile(
                                                    onTap: () async {
                                                      Navigator.of(context).pop();
                                                      showCupertinoDialog<void>(
                                                          context: context,
                                                          barrierDismissible:
                                                              false,
                                                          builder: (BuildContext
                                                              cxt,) {
                                                            return CupertinoAlertDialog(
                                                                title:
                                                                    const Text(
                                                                        "Note!",),
                                                                content: const Text(
                                                                    "Are you sure you want to cancel order?",),
                                                                actions: [
                                                                  CupertinoDialogAction(
                                                                    child: const Text(
                                                                        "YES",),
                                                                    onPressed:
                                                                        () async {
                                                                      Navigator.of(context).pop();
                                                                      orderProvider
                                                                              .isOrderApiLoading =
                                                                          true;

                                                                      productsProvider
                                                                          .changeLoaderOnUpdateAndComplete(
                                                                              true,);
                                                                      productsProvider
                                                                          .changeLoaderMessageOnOrderScreen(
                                                                              "Cancelling Order",);
                                                                      try {
                                                                        await orderProvider.voidOrder(
                                                                            lorder!,
                                                                            context,);
                                                                        setState(
                                                                            () {},);
                                                                      } catch (e) {
                                                                        orderProvider.isOrderApiLoading =
                                                                            false;
                                                                        productsProvider
                                                                            .changeLoaderMessageOnOrderScreen("");
                                                                        productsProvider
                                                                            .changeLoaderOnUpdateAndComplete(false);
                                                                      }
                                                                      orderProvider
                                                                              .isOrderApiLoading =
                                                                          false;
                                                                      productsProvider
                                                                          .changeLoaderMessageOnOrderScreen(
                                                                              "",);
                                                                      productsProvider
                                                                          .changeLoaderOnUpdateAndComplete(
                                                                              false,);
                                                                      uProvider
                                                                          .changeIndex(
                                                                              0,);
                                                                      setState(
                                                                          () {},);
                                                                    },
                                                                  ),
                                                                  CupertinoDialogAction(
                                                                      child: const Text(
                                                                          "NO",),
                                                                      onPressed:
                                                                          () {
                                                                        Navigator.of(context).pop();
                                                                      },),
                                                                ],);
                                                          },);
                                                    },
                                                    tileColor: themeProvider
                                                        .secondaryHeaderColor,
                                                    title: Text(
                                                      Strings.cancelOrder,
                                                      style: kfDisplayTitleSB
                                                          .copyWith(
                                                              color: themeProvider
                                                                  .secondaryHeaderColor,),
                                                    ),
                                                  ),
                                                ],
                                                if (uProvider
                                                            .voidOrderVisible ==
                                                        true &&
                                                    updateBtnCheckForString ==
                                                        1 &&
                                                    lorder!.vflag != "3" &&
                                                    lorder!.vflag != "4" &&
                                                    lorder!.vflag != "5") ...[
                                                  ListTile(
                                                    onTap: lorder == null
                                                        ? null
                                                        : (() async {
                                                            if (!mounted) return;
                                                            final Orders finalOrder =
                                                                await orderProvider
                                                                    .getFinalOrder(
                                                              lorder,
                                                              context,
                                                              voidOrder: true,
                                                            );
                                                            if (!mounted) return;
                                                            await voidOrderLineDialog(
                                                              context,
                                                              order: finalOrder,
                                                              isActive:
                                                                  isActiveOrNot,
                                                            );
                                                            isActiveOrNot();
                                                          }),
                                                    tileColor: themeProvider
                                                        .secondaryHeaderColor,
                                                    title: Text(
                                                      Strings.voidItem,
                                                      style: kfDisplayTitleSB
                                                          .copyWith(
                                                              color: themeProvider
                                                                  .secondaryHeaderColor,),
                                                    ),
                                                  ),
                                                ],
                                                ListTile(
                                                  onTap: () async {
                                                    syncOrder();
                                                    Navigator.of(context).pop();
                                                  },
                                                  tileColor: themeProvider
                                                      .secondaryHeaderColor,
                                                  title: Text(
                                                    'Sync Order',
                                                    style: kfDisplayTitleSB
                                                        .copyWith(
                                                            color: themeProvider
                                                                .secondaryHeaderColor,),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },);
                                  },
                                  child: SizedBox(
                                      width: 30.sw,
                                      height: 30.sh,

                                      child: Padding(
                                        padding: EdgeInsets.only(right: 12.sw),
                                        child: SvgPicture.asset(
                                            'assets/svg/more.svg',),
                                      ),),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16.sw, top: 17.sh),
                child: Text(
                  "${Strings.totalItems} : ${totalqty!.round()}",
                  style:
                      kfSmallTitleSB.copyWith(color: themeProvider.cardColor),
                ),
              ),
              SizedBox(height: 9.sh),
              _orderLineListView(),
              Padding(
                padding: EdgeInsets.only(left: 16.sw, right: 16.sw, top: 10.sh),
                child: Divider(
                  color: themeProvider.primaryColorDark,
                  height: 0,
                ),
              ),
              SizedBox(
                height: 60.sh,
                child: Padding(
                  padding: EdgeInsets.only(
                      left: 16.sw, right: 16.sw, top: 10.sh, bottom: 10.sh,),
                  child: kTextInputField(
                      controller: notesController,
                      focusNode: notesFocusNode,
                      cursorColour: themeProvider.secondaryHeaderColor,
                      capitalization: TextCapitalization.none,
                      fillColor: themeProvider.primaryColorDark,
                      contentPadding:
                          const EdgeInsets.only(bottom: 0.0, top: 5.0, left: 5),
                      titleStyle: kfDisplayTitleM.copyWith(
                          color: themeProvider.cardColor,),
                      title: 'Enter Notes',),
                ),
              ),
              _totalPriceSection(),
              if (context.read<UserProvider>().orderSubmitVisible == true &&
                  context.read<UserProvider>().orderVisible == true)
                _orderButtons(),
              SizedBox(height: 20.sh),
            ],),
      ),
    );
  }

  Container _tableDropdown() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
      width: 200.sw,

      padding: EdgeInsets.symmetric(vertical: 5.sh, horizontal: 5.sw),
      decoration: BoxDecoration(
        border: Border(
            right: BorderSide(
                width: 1.0,
                color: themeProvider.secondaryHeaderColor.withValues(alpha: 0.17),),),

      ),
      child: DropdownButtonHideUnderline(
        child: Theme(
          data: Theme.of(context).copyWith(
            canvasColor: themeProvider.primaryColorLight,
          ),
          child: DropdownButton<String>(
            isExpanded: true,
            value: selectedTable,
            hint: const Text('Select Table'),
            onChanged: (newVal) async {
              setState(
                () {
                  selectedTable = newVal!;
                },
              );
              await setOrder(newVal);
              if (!mounted) return;

              await onHeaderCategoryCardTap(
                  Provider.of<ProductsProvider>(context, listen: false)
                      .categories[0],);
              if (!mounted) return;
              await fetchOrderLineDao(lorder?.salesInvoiceId);
              await fetchTableSpecificOrderLines();

            },
            icon: SizedBox(
              width: 15.sw,
              height: 15.sh,
              child: SvgPicture.asset('assets/svg/dropdown-icon.svg'),
            ),
            items: orders.isNotEmpty
                ? orders.toSet().map<DropdownMenuItem<String>>((data) {
                    return DropdownMenuItem(
                      value: (data.invoiceNo as String?) ?? "",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              (data.invoiceNo as String?) ?? "select",
                              style: kfBodyTitleM.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          Expanded(

                            child: Text(
                              data.invoiceTypeId == "10"
                                  ? "(${data.paxCount ?? 0}P/T${data.tableNo})"
                                  : data.invoiceTypeId == "20"
                                      ? "(TA)"
                                      : data.invoiceTypeId == "30"
                                          ? "(DL)"
                                          : "Select",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: kfBodyTitleM.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList()
                : null,
          ),
        ),
      ),
    );
  }

  Padding _orderLineListView() {
    final productsProvider = context.read<ProductsProvider>();
    return productsProvider.orderLinesUnique.isEmpty
        ? Padding(
            padding: EdgeInsets.only(left: 16.sw),
            child: SizedBox(
              height: 425.sh,
              width: 278.sw,
            ),)
        : Padding(
            padding: EdgeInsets.only(left: 16.sw),
            child: SizedBox(
              height: 425.sh,
              width: 278.sw,
              child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: productsProvider.orderLinesUnique.length,
                  itemBuilder: (BuildContext context, int index) {
                    log(" building .....................................");
                    return orderLineCard(
                        productsProvider.orderLinesUnique[index],
                        onAdd: () async => onQuantityPress(index),
                        lorder: lorder,
                        onRefresh: () async =>
                            fetchTableSpecificOrderLines(),
                        onSubtract: () async =>
                            onQuantityPress(index, isSubtract: true),);
                  },),
            ),
          );
  }

  Padding _totalPriceSection() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Padding(
        padding: EdgeInsets.only(left: 16.sw, right: 16.sw, bottom: 11.sh),
        child: Container(
          padding: EdgeInsets.all(12.sd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: themeProvider.primaryColorDark,
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: 12.sh),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${Strings.total}     ',
                      style: kfSmallTitleSB.copyWith(
                          color: themeProvider.secondaryHeaderColor,),
                      textAlign: TextAlign.left,
                    ),
                    Text(formatNum(totalnet.toString()),
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.cardColor,),),
                  ],
                ),
              ],
            ),
          ],),
        ),);
  }

  Padding _orderButtons() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final productsProvider = context.read<ProductsProvider>();
    final orderProvider = context.read<OrdersProvider>();

    return Padding(
      padding: EdgeInsets.only(left: 16.sw, right: 16.sw),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 46.sh,
            width: 132.sw,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: updateBtnCheck == 1 && lorder?.vflag != "3"
                      ? themeProvider.secondaryHeaderColor
                      : themeProvider.secondaryHeaderColor.withValues(alpha: 0.2),),
              onPressed: productsProvider.deviceList.isNotEmpty
                  ? () async {
                      await submitorUpdate();
                    }
                  : null,
              child: Text(
                updateBtnCheckForString == 1
                    ? Strings.updateOrder
                    : Strings.submitOrder,
                style: kfDisplayTitleSB,
              ),
            ),
          ),

          SizedBox(
            height: 44.sh,
            width: 132.sw,
            child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ((lorder?.vflag == "0" ||
                              lorder?.vflag == "1" ||
                              lorder?.vflag == "2" ||
                              lorder?.vflag == "20" ||
                              lorder?.vflag == null) &&
                          lorder?.invoiceNo != null &&
                          initialClick == 0 &&
                          productsProvider.orderLinesUnique.isNotEmpty)
                      ? themeProvider.secondaryHeaderColor
                      : themeProvider.secondaryHeaderColor.withValues(alpha: 0.2),
                  disabledBackgroundColor:
                      themeProvider.secondaryHeaderColor.withValues(alpha: 0.2),
                ),
                onPressed: ((lorder?.vflag == "0" ||
                            lorder?.vflag == "1" ||
                            lorder?.vflag == "2" ||
                            lorder?.vflag == "20" ||
                            lorder?.vflag == null) &&
                        lorder?.invoiceNo != null &&
                        initialClick == 0 &&
                        productsProvider.orderLinesUnique.isNotEmpty)
                    ? () async {
                        final Orders finalOrder =
                            await orderProvider.getFinalOrder(lorder, context);
                        final bool ifExists = await checkSameLorder();
                        if (finalOrder.salesInvoiceLines != null) {
                          if (finalOrder.salesInvoiceLines!.isEmpty) {
                            return;
                          } else if (!ifExists) {
                            SnackbarService.rawSnackbar(
                                backgroundColor: Colors.red,
                                message: 'Try again,Order Updated',
                                duration: const Duration(seconds: 2),
                                );
                            return;
                          } else {
                            final bool res = finalOrder.salesInvoiceLines!.any(
                                (OrderLine element) =>
                                    element.salesInvoiceLineId == null,);
                            if (res == true) {
                              return;
                            }
                            if (!mounted) return;

                            await showCupertinoDialog<void>(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext cxt) {
                                return CupertinoAlertDialog(
                                  title: const Text("Note!"),
                                  content:
                                      const Text("Do you want to continue?"),
                                  actions: [
                                    CupertinoDialogAction(
                                        child: const Text("YES"),
                                        onPressed: () async {
                                          try {
                                            Navigator.of(context).pop();
                                            productsProvider
                                                .changeLoaderOnUpdateAndComplete(
                                                    true,);
                                            productsProvider
                                                .changeLoaderMessageOnOrderScreen(
                                                    "Completing Order",);
                                            orderProvider.isOrderApiLoading =
                                                true;

                                            await productsProvider.receiptPrint(
                                                context, finalOrder,
                                                fromComplete: true,);
                                            initialClick = 1;
                                            productsProvider
                                                .changeLoaderMessageOnOrderScreen(
                                                    "",);
                                            productsProvider
                                                .changeLoaderOnUpdateAndComplete(
                                                    false,);
                                            orderProvider.isOrderApiLoading =
                                                false;
                                          } catch (e) {
                                            productsProvider
                                                .changeLoaderOnUpdateAndComplete(
                                                    false,);
                                          }
                                        },),
                                    CupertinoDialogAction(
                                        child: const Text("NO"),
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },),
                                  ],
                                );
                              },
                            );
                          }
                        }
                      }
                    : null,
                child: Text(
                  lorder?.vflag == "3" ? "Completed" : "Complete & Print",
                  style: kfDisplayTitleSB,
                ),),
          ),

        ],
      ),
    );
  }

  Future<void> submitorUpdate() async {
    final productsProvider = context.read<ProductsProvider>();
    productsProvider.changeLoaderOnUpdateAndComplete(true);
    productsProvider.changeLoaderMessageOnOrderScreen("Updating Order");
    if (updateBtnCheck == 1 && lorder?.vflag != "3" && initialClick != 10) {
      try {
        initialClick = 1;
        if (!mounted) return;
        final Orders finalOrder =
            await Provider.of<OrdersProvider>(context, listen: false)
                .getFinalOrder(
          lorder,
          context,
          notes: notesController.text,
        );
        if (!mounted) return;

        finalOrder.salesInvoiceLines!
            .removeWhere((element) => element.vflag != null);
        await onOrderSubmit(finalOrder);
        if (!mounted) return;
        productsProvider.changeLoaderMessageOnOrderScreen("");
        productsProvider.changeLoaderOnUpdateAndComplete(false);
      } catch (e) {
        productsProvider.changeLoaderOnUpdateAndComplete(false);
      }
    } else {

      productsProvider.changeLoaderOnUpdateAndComplete(false);
    }
    productsProvider.changeLoaderOnUpdateAndComplete(false);
    setState(() {
      isActiveOrNot();
    });

    await Provider.of<OrdersProvider>(context, listen: false)
        .refreshOrderDataFromServer(context);
    if (!mounted) return;

    Navigator.of(context).pop();
  }

  Future<void> completeOrder() async {
    final productsProvider = context.read<ProductsProvider>();
    if (!mounted) return;
    final Orders finalOrder =
        await Provider.of<OrdersProvider>(context, listen: false).getFinalOrder(
      lorder,
      context,
    );
    if (!mounted) return;
    productsProvider.changeLoaderOnUpdateAndComplete(true);
    productsProvider.changeLoaderMessageOnOrderScreen("Completing Order");
    Provider.of<OrdersProvider>(context, listen: false).isOrderApiLoading =
        true;
    await productsProvider.receiptPrint(context, finalOrder,
        fromComplete: true,);
    if (!mounted) return;
    initialClick = 1;
    productsProvider.changeLoaderMessageOnOrderScreen("");
    productsProvider.changeLoaderOnUpdateAndComplete(false);
    Provider.of<OrdersProvider>(context, listen: false).isOrderApiLoading =
        false;

    await Provider.of<OrdersProvider>(context, listen: false)
        .refreshOrderDataFromServer(context);
    if (!mounted) return;

    Navigator.of(context).pop();
  }

  Future<void> printKOT() async {
    final orderProvider = context.read<OrdersProvider>();
    final productsProvider = context.read<ProductsProvider>();
    productsProvider.changeLoaderOnUpdateAndComplete(true);
    productsProvider.changeLoaderMessageOnOrderScreen("Reprinting KOT");
    orderProvider.isOrderApiLoading = true;
    final Orders finalOrder = await orderProvider.getFinalOrder(lorder, context,
        notes: notesController.text,);
    if (!mounted) return;
    finalOrder.notes = notesController.text.toString();
    await onKOTPrintFromPopUp(finalOrder);
    if (!mounted) return;
    productsProvider.changeLoaderMessageOnOrderScreen("");
    productsProvider.changeLoaderOnUpdateAndComplete(false);
    orderProvider.isOrderApiLoading = false;

    await Provider.of<OrdersProvider>(context, listen: false)
        .refreshOrderDataFromServer(context);
    if (!mounted) return;

    Navigator.of(context).pop();

  }

  Future<void> syncOrder() async {
    final orderProvider = context.read<OrdersProvider>();
    final productsProvider = context.read<ProductsProvider>();

    try {
      productsProvider.changeLoaderOnUpdateAndComplete(true);
      productsProvider.changeLoaderMessageOnOrderScreen("Syncing Order...");
      orderProvider.isOrderApiLoading = true;

      productsProvider.orderLinesUnique.clear();
      productsProvider.orderLines.clear();
      setState(() {});

      final Orders finalOrder = await orderProvider.getFinalOrder(lorder, context,
          notes: notesController.text,);
      if (!mounted) return;
      finalOrder.notes = notesController.text.toString();

      await onSyncOrderFromPopUp(finalOrder);
      if (!mounted) return;

      await fetchTableSpecificOrderLines();
      if (!mounted) return;

      if (selectedCategory != null) {
        await onHeaderCategoryCardTap(selectedCategory!);
        if (!mounted) return;
      }

      setState(() {});
    } catch (e) {
      log("Error in syncOrder: $e");
    } finally {
      productsProvider.changeLoaderMessageOnOrderScreen("");
      productsProvider.changeLoaderOnUpdateAndComplete(false);
      orderProvider.isOrderApiLoading = false;

      await Provider.of<OrdersProvider>(context, listen: false)
          .refreshOrderDataFromServer(context);
    }
  }

  Future<void> _refreshProductsUI() async {
    log("PRODUCTS UI: Refreshing local state due to sync update");
    try {
      if (selectedCategory != null) {

        final pProvider = Provider.of<ProductsProvider>(context, listen: false);
        await pProvider.fetchCategories();

        final newSelectedCategory = pProvider.categories.firstWhere(
          (c) => c.categoryId == selectedCategory!.categoryId,
          orElse: () => pProvider.categories.first,
        );
        selectedCategory = newSelectedCategory;

        String currentTabName = "All";
        if (tabController != null && subCategories.isNotEmpty) {
          currentTabName =
              subCategories[tabController!.index].subCategoryName ?? "All";
        }

        subCategories.clear();
        subCategoryProducts.clear();
        subCategories = await fetchSubCategories(selectedCategory!);
        subCategoryProducts = await fetchCategoryWiseSubCategories(
            selectedCategory!, currentTabName,);

        isActiveOrNot();
        setState(() {});
      } else {

        await fetchCategoriesAndProducts();
      }
    } catch (e) {
      log("PRODUCTS UI: Error during local refresh: $e");
    }
  }
}
