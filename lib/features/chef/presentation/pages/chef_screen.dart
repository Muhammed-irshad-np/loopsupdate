import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine, Orders, OrdersProvider;
import 'package:f2cflutter/features/chef/chef.dart' show ChefProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductLine;
import 'package:f2cflutter/features/products/presentation/widgets/category_card.dart' show productLineCard;
import 'package:f2cflutter/features/chef/chef.dart' show chefProductGridCard;
import 'package:flutter/material.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:provider/provider.dart';

import 'package:f2cflutter/features/products/products.dart' show Products;

class ChefScreen extends StatefulWidget {
  const ChefScreen({super.key});

  @override
  State<ChefScreen> createState() => _ChefScreenState();
}

class _ChefScreenState extends State<ChefScreen> with TickerProviderStateMixin {

  int tabIndex = 0;
  bool isLoading = false;

  String? selectedTable;
  List<Products> products = [];
  List<Orders> orders = [];
  List<Orders> serverOrders = [];
  List<OrderLine> orderLines = [];
  List<OrderLine> orderLinesUnique = [];
  List<ProductLine> productsUnique = [];
  TextEditingController searchController = TextEditingController();

  int updateBtnCheck = 0;
  double? totalqty = 0;
  int initialClick = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        fetchAndStoreProducts(context);
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchAndStoreProducts(
    BuildContext context,
  ) async {
    if (!context.mounted) return;
    final chefProvider = Provider.of<ChefProvider>(context, listen: false);
    try {
      chefProvider.changeLoaderOnOrderSubmit(status: true);
      if (!context.mounted) return;
      final contextForFetch = context;
      final contextForRead = context;
      final chefProviderForRead = contextForRead.read<ChefProvider>();
      await chefProvider.fetchProductsFromServer(contextForFetch);
      if (!context.mounted) return;
      products = chefProviderForRead.productsForChef;
      chefProviderForRead.filteredProducts.clear();

      for (var element in products) {
        element.selectedProduct = false;
      }
      await fetchOrders();
      if (!context.mounted) return;
      await isActiveOrNot();
      await fetchTableSpecificProductLines();
      if (!context.mounted) return;
      chefProvider.changeLoaderOnOrderSubmit(status: false);
    } catch (e) {
      if (context.mounted) {
        chefProvider.changeLoaderOnOrderSubmit(status: true);
      }
    }
  }

  Future<void> fetchOrders() async {
    final chefProvider = context.read<ChefProvider>();
    await chefProvider.fetchOrdersFromServerByChef();

    chefProvider.setGlobalOrder();
    if (chefProvider.globalOrder != null) {
      selectedTable = chefProvider.globalOrder!.invoiceNo?.toString();
    } else {
      selectedTable = "Select Order";
    }
  }

  Future<List<ProductLine>> fetchTableSpecificProductLines(
      {bool onUsingSelect = false,}) async {
    final chefProvider = context.read<ChefProvider>();
    if (selectedTable != null) {
      final Orders? selectedOrder =
          await chefProvider.fetchSpecificOrder(selectedTable!);

      if (selectedOrder != null && selectedOrder.invoiceNo != "Select Order") {
        productsUnique = selectedOrder.salesInvoiceLines!.cast<ProductLine>();

      }
    }

    totalqty = 0;

    updateBtnCheck = 0;
    if (onUsingSelect == false) {
      for (var i = 0; i < productsUnique.length; i++) {
        updateBtnCheck = 1;

        totalqty = totalqty! + double.parse(productsUnique[i].qty ?? "0");

      }
    } else {
      totalqty = 0;
    }
    return productsUnique;
  }

  Future<void> onQuantityPress(int index, {bool isSubtract = false}) async {
    try {
      if (isSubtract &&

          double.parse(productsUnique[index].qty!).round() == 1) {

        if (productsUnique[index].salesInvoiceLineId != null) {
          await context
              .read<ChefProvider>()
              .deleteUniquelineFromServer(productsUnique[index], context);
        }
        productsUnique.removeAt(index);
      } else {
        double qty = double.parse(productsUnique[index].qty!);
        if (isSubtract) {
          qty -= 1;
        } else {
          qty += 1;
        }
        productsUnique[index].qty = qty.toString();
      }

      setState(() {
        for (var product in products) {
          product.selectedProduct = productsUnique.any(
            (unique) => product.productId?.toString() == unique.productId,
          );
        }
      });
      await fetchTableSpecificProductLines();
    } catch (e) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try again',
          duration: const Duration(seconds: 2),
          );
    }
  }

  Future<void> isActiveOrNot() async {
    if (productsUnique.isNotEmpty) {
      for (var i = 0; i < products.length; i++) {
        final bool isContains = productsUnique.any((ProductLine e) =>
            products[i].productId.toString() == (e.productId),);
        if (isContains) {
          products[i].selectedProduct = true;
        } else {
          products[i].selectedProduct = false;
        }
      }
    } else {
      for (var element in products) {
        element.selectedProduct = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Container(
      color: themeProvider.shadowColor,
      child: AnimatedCrossFade(
          crossFadeState:
              isLoading ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          duration: const Duration(seconds: 2),
          firstChild: Container(
            color: themeProvider.shadowColor,
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Padding(
                  padding: EdgeInsets.only(top: 0.sh),

                  child: SpinKitDualRing(
                    color: themeProvider.secondaryHeaderColor,
                    size: 50,
                  ),),
            ),
          ),
          secondChild: (Provider.of<ChefProvider>(context, listen: false)
                  .productsForChef
                  .isEmpty)
              ? Center(
                  child: Text(
                    'No products found',
                    style:
                        kBodyTitleSB.copyWith(color: themeProvider.cardColor),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Provider.of<ChefProvider>(context, listen: false)
                                .isOrderApiLoading ==
                            true
                        ? Container(
                            color: themeProvider.shadowColor,
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height,
                              child: Padding(
                                  padding: EdgeInsets.only(top: 0.sh),

                                  child: SpinKitDualRing(
                                    color: themeProvider.secondaryHeaderColor,
                                    size: 50,
                                  ),),
                            ),
                          )
                        : _categoriesAndPlaceOrderSection(),
                  ],
                ),),),
    );
  }

  Widget _categoriesAndPlaceOrderSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 805.sw,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [

              if (products.isNotEmpty) ...[
                _searchSection(),
                SizedBox(height: 600.sh, child: _productSection()),
              ],
            ],
          ),
        ),

        if (context.read<ChefProvider>().isOrderApiLoading == false) ...[
          SizedBox(
            width: 310.sw,
            height: 762.sh,
            child: _placeOrderSection(),
          ),
        ],

      ],
    );
  }

  Widget _searchSection() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Padding(
        padding: EdgeInsets.only(top: 12.sw, left: 16.sw),
        child: SizedBox(
            width: 500.sw,
            height: 90.sh,
            child: kTextInputField(
                controller: searchController,
                cursorColour: themeProvider.secondaryHeaderColor,
                capitalization: TextCapitalization.none,
                onChanged: context.read<ChefProvider>().changed,
                fillColor: themeProvider.primaryColor,
                enabledColor: themeProvider.primaryColor,
                prefix: Padding(
                  padding: EdgeInsets.only(left: 10.sw),
                  child: Icon(
                    Icons.search,
                    color: themeProvider.secondaryHeaderColor,
                    size: 25,
                  ),
                ),
                titleStyle:
                    kfBodyTitleM.copyWith(color: themeProvider.cardColor),
                title: 'Search by Product Name...',),),);
  }

  Widget _productSection() {
    final filteredProducts =
        context.read<ChefProvider>().filteredProducts.isNotEmpty
            ? context.read<ChefProvider>().filteredProducts
            : products;
    return Padding(
      padding: EdgeInsets.only(top: 16.sh, left: 16.sh, right: 16.sh),
      child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 20.sw,
              crossAxisSpacing: 20.sh,
              childAspectRatio: 1.25,),
          itemCount: filteredProducts.length,
          itemBuilder: (context, int index) {
            return GestureDetector(
                onTap: () async {
                  final ProductLine line = ProductLine(
                      productId: filteredProducts[index].productId.toString(),
                      productName: filteredProducts[index].productName,
                      rate: int.tryParse(
                              filteredProducts[index].cost.toString(),) ??
                          0,
                      qty: "1",);
                  if (productsUnique.isEmpty) {

                    productsUnique.add(line);

                    filteredProducts[index].selectedProduct = true;
                  } else {
                    final matched = productsUnique.where((element) =>
                        element.productId ==
                        filteredProducts[index].productId?.toString(),);

                    if (matched.isNotEmpty) {
                      final ProductLine matchedProductLine = matched.first;
                      final int qty =
                          int.parse(matchedProductLine.qty.toString()) + 1;

                      matchedProductLine.qty = qty.toString();
                    } else {
                      productsUnique.add(line);
                      filteredProducts[index].selectedProduct = true;

                    }
                  }
                  await fetchTableSpecificProductLines();

                },
                child: chefProductGridCard(filteredProducts[index], context),);
          },),
    );
  }

  Widget _placeOrderSection() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
      padding: const EdgeInsets.all(0),
      height: 762.sh,
      color: themeProvider.primaryColor,
      child: IntrinsicWidth(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.sw, right: 8.sw, top: 7.sh),
                child: Container(
                  width: 294.sw,
                  height: 81.sh,
                  color: themeProvider.primaryColorDark,
                  child: IntrinsicHeight(
                    child: Row(
                      children: [

                        selectedTable == null
                            ? Text(
                                "Select",
                                style: TextStyle(
                                    color: themeProvider.secondaryHeaderColor,),
                              )
                            : _tableDropdown(),

                      ],
                    ),
                  ),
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
              _productLineListView(),
              Padding(
                padding: EdgeInsets.only(left: 16.sw, right: 16.sw, top: 10.sh),
                child: Divider(
                  color: themeProvider.primaryColorDark,
                  height: 0,
                ),
              ),
              SizedBox(height: 10.sh),
              _orderButtons(),
              SizedBox(height: 20.sh),
            ],),
      ),
    );
  }

  Widget _tableDropdown() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
        width: 246.sw,
        padding: EdgeInsets.symmetric(vertical: 10.sh, horizontal: 12.sw),
        child: DropdownButtonHideUnderline(
          child: Theme(
            data: Theme.of(context).copyWith(
              canvasColor: themeProvider.primaryColorLight,
            ),
            child: DropdownButton<String>(
              value: selectedTable ?? "select",
              hint: Text(
                'Select Order',
                style: kfBodyTitleM.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),
              onChanged: (newVal) async {
                setState(() {
                  selectedTable = newVal!;
                });
                if (selectedTable != "Select Order") {
                  await context
                      .read<ChefProvider>()
                      .setGlobalOrder(orderNo: selectedTable);
                  await fetchTableSpecificProductLines();
                  await isActiveOrNot();
                } else {
                  await fetchTableSpecificProductLines(onUsingSelect: true);
                  productsUnique.clear();
                  for (var element in products) {
                    element.selectedProduct = false;
                  }
                }

              },
              icon: SizedBox(
                  width: 24.sw,
                  height: 24.sh,
                  child: SvgPicture.asset('assets/svg/dropdown-icon.svg'),),
              items: context
                  .read<ChefProvider>()
                  .createdChefOrders
                  ?.map<DropdownMenuItem<String>>((data) {
                return DropdownMenuItem<String>(
                  value: data.invoiceNo?.toString(),
                  child: Text(
                    data.invoiceNo?.toString() ?? '',
                    style: kfBodyTitleM.copyWith(
                        color: themeProvider.secondaryHeaderColor,),
                  ),
                );
              }).toList(),
            ),
          ),
        ),);
  }

  Widget _productLineListView() {
    return productsUnique.isEmpty
        ? Padding(
            padding: EdgeInsets.only(left: 16.sw),
            child: SizedBox(
              height: 525.sh,
              width: 278.sw,
            ),)
        : Padding(
            padding: EdgeInsets.only(left: 16.sw),
            child: SizedBox(
              height: 525.sh,
              width: 278.sw,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,

                    itemCount: productsUnique.length,
                    itemBuilder: (BuildContext context, int index) {
                      return productLineCard(productsUnique[index],
                          onAdd: () async => onQuantityPress(index),
                          lorder: context.read<ChefProvider>().globalOrder,
                          onRefresh: () async =>
                              fetchTableSpecificProductLines(),
                          onSubtract: () async =>
                              onQuantityPress(index, isSubtract: true),);
                    },),
              ),
            ),
          );
  }

  Widget _orderButtons() {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Padding(
        padding: EdgeInsets.only(left: 80.sw, right: 16.sw),
        child: SizedBox(
          height: 44.sh,

          child: ElevatedButton(
              style: ButtonStyle(
                  backgroundColor: updateBtnCheck == 1
                      ? WidgetStateProperty.all(
                          themeProvider.secondaryHeaderColor,)
                      : WidgetStateProperty.all(
                          themeProvider.secondaryHeaderColor.withValues(alpha: 0.2),),),
              onPressed: updateBtnCheck == 1 && initialClick == 0
                  ? () async {
                      final contextForSave = context;
                      final uProvider = context.read<UserProvider>();
                      final chefProvider = context.read<ChefProvider>();

                      try {
                        chefProvider.changeLoaderOnOrderSubmit(status: true);
                        for (var i = 0; i < productsUnique.length; i++) {
                          productsUnique[i].companyId =
                              uProvider.userData.companyid.toString();
                          productsUnique[i].salesInvoiceId =
                              selectedTable ?? "0";
                          productsUnique[i].postedDate =
                              DateTime.now().toIso8601String();
                          productsUnique[i].postedUserId =
                              uProvider.userData.userId.toString();
                          productsUnique[i].postedUserName =
                              uProvider.userData.firstName.toString();
                          productsUnique[i].amount = productsUnique[i].rate;
                          productsUnique[i].deleted = 0;
                          productsUnique[i].netAmount = (int.parse(
                                  productsUnique[i].rate?.toString() ?? "1",) *
                              double.parse(productsUnique[i].qty!));
                        }

                        Orders? orderMatch;
                        if (selectedTable != null &&
                            selectedTable != "Select Order") {
                          final ordersProvider = Provider.of<OrdersProvider>(context, listen: false);
                          orderMatch = await ordersProvider.getOrderByInvoiceNo(selectedTable);
                        }

                        final Orders finalOrder = Orders(
                            companyId: uProvider.userData.companyid.toString(),
                            invoiceNo: (selectedTable != null &&
                                    selectedTable != "Select Order")
                                ? selectedTable
                                : null,
                            salesInvoiceId: (selectedTable != null &&
                                    selectedTable != "Select Order")
                                ? orderMatch?.salesInvoiceId
                                : null,
                            invoiceTypeId: "100",
                            orderTime:
                                DateFormat('hh:mm a').format(DateTime.now()),
                            invoiceDate: DateTime.now(),
                            postedUserName: uProvider.userData.firstName,
                            createdOn: DateTime.now(),
                            createdBy: uProvider.userData.userId,
                            productLines: productsUnique,);
                        try {
                          if (!context.mounted) return;
                          final http.Response resp =
                              await chefProvider.savePOSOrderWithProductLines(
                                  // ignore: use_build_context_synchronously
                                  finalOrder, contextForSave,);
                          if (resp.statusCode == 200) {
                            chefProvider.changeLoaderOnOrderSubmit(
                                status: false,);

                            uProvider.changeIndex(0);
                          } else {
                            chefProvider.changeLoaderOnOrderSubmit(
                                status: false,);
                          }
                        } catch (e) {
                          chefProvider.changeLoaderOnOrderSubmit(status: false);
                          SnackbarService.rawSnackbar(
                              backgroundColor: Colors.red,
                              message: 'Try again',
                              duration: const Duration(seconds: 2),
                              );
                        }
                      } catch (e) {
                        chefProvider.changeLoaderOnOrderSubmit(status: false);
                        SnackbarService.rawSnackbar(
                            backgroundColor: Colors.red,
                            message: 'Try again',
                            duration: const Duration(seconds: 2),
                            );
                      }
                    }
                  : null,
              child: Text(
                updateBtnCheck == 1 ? Strings.updateOrder : Strings.submitOrder,
                style: kfDisplayTitleSB,
              ),),
        ),);
  }
}
