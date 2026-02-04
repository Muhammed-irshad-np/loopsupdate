import 'dart:developer';

import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns;
import 'package:f2cflutter/features/products/products.dart' show AddOn;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/products/products.dart' show sizeCard, addOnCard;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

import 'package:f2cflutter/features/products/products.dart' show Products;

Future<void> addCustomizationsWidget(Products customizedProduct, Orders? lorder,
    {VoidCallback? onFinalAdd,
    OrderLine? orderLine,
    VoidCallback? refreshOrderLine,
    bool isEditMode = false,
    int quantity = 1,
    required BuildContext context1,}) async {
  List<PosAddOns> fetchedPosAddOns = [];
  OrderLine? matchedOrderLine;
  void setQty(BuildContext context) {
    Provider.of<ProductsProvider>(context, listen: false)
        .changeQuantity(quantity);
  }

  void onSubtractTap(BuildContext context) {
    quantity -= 1;
    Provider.of<ProductsProvider>(context, listen: false)
        .changeQuantity(quantity);
  }

  void onAddTap(BuildContext context) {
    quantity += 1;
    Provider.of<ProductsProvider>(context, listen: false)
        .changeQuantity(quantity);
  }

  Future<void> fetchPosAddOnData({required int? orderlineId}) async {
    fetchedPosAddOns = await PosAddOnsDao().queryAllRowsByOrderLine(
        lorder?.salesInvoiceId, orderlineId.toString(),);
  }

  Future<void> selectAndUnselect() async {
    log("selectAndUnselect");

    if (orderLine != null) {
      await fetchPosAddOnData(
          orderlineId: orderLine.ids ?? int.tryParse(orderLine.id.toString()),);

      if (isEditMode && fetchedPosAddOns.isNotEmpty) {
        for (var i = 0; i < customizedProduct.addOn!.length; i++) {
          var temp = 0;
          customizedProduct.addOn![i].selectedAddOn = false;
          for (var j = 0; j < fetchedPosAddOns.length; j++) {
            if (fetchedPosAddOns[j].masterProductID.toString() ==
                customizedProduct.addOn![i].productId.toString()) {
              temp = 1;
              break;
            }
          }
          if (temp == 1) {
            customizedProduct.addOn![i].selectedAddOn = true;
          }
        }
      }
      if (!context1.mounted) return;

      await context1.read<ProductsProvider>().setPreference(
          isEditMode: isEditMode,
          customizedProduct: customizedProduct,
          orderLine: orderLine,);
    }
  }

  Future<OrderLine?> findOrderLine(String? orderNo, String productCode, String? remarks,
      List<String> selectedAddOns, int qty,) async {
    return OrderLineDao()
        .matchOrderlines(orderNo!, productCode, remarks, selectedAddOns, qty);
  }

  Future<void> onAddPress({int? customQuantity = 1, required BuildContext context}) async {
    final taxperc = customizedProduct.tax?.split("/");
    final taxperc1 = double.parse(taxperc![1]) / 100;
    String? remarks;
    String? localOrderLineId;
    final List<String> addonlist = [];
    List<AddOn> selectedAddOns = [];
    final List<PosAddOns> posAddOns = [];
    if (customizedProduct.conditions != null) {
      if (customizedProduct.conditions!.isNotEmpty) {
        final List<AddOn> remarksList = customizedProduct.conditions!
            .where((AddOn element) => element.selectedPreference == true)
            .toList();
        if (remarksList.isNotEmpty) {
          remarks = remarksList[0].description;
        }
      }
    }
    if (customizedProduct.addOn != null) {
      selectedAddOns = customizedProduct.addOn!
          .where((AddOn element) => element.selectedAddOn == true)
          .toList();
      for (AddOn element in selectedAddOns) {
        addonlist.add(element.productId.toString());
      }
    }
    if (lorder?.invoiceNo != null) {
      try {
        if (!context.mounted) return;
        final ordersProvider = Provider.of<OrdersProvider>(context, listen: false);
        final List<OrderLine> dbOrderLine = (isEditMode == true)
            ? await ordersProvider.fetchOrderLinesFromDBwithId(lorder?.salesInvoiceId,
                customizedProduct.productId, orderLine!.id,)
            : await ordersProvider.fetchOrderLinesFromDBvflag(lorder?.salesInvoiceId,
                customizedProduct.productId.toString(),);
        if (!context.mounted) return;

        if (dbOrderLine.isNotEmpty && !isEditMode) {
          matchedOrderLine = await findOrderLine(
              lorder?.salesInvoiceId,
              customizedProduct.productId.toString(),
              remarks,
              addonlist,
              quantity,);
          if (matchedOrderLine?.id == null) {
            if (!context.mounted) return;
            await Provider.of<OrdersProvider>(context, listen: false)
                .duplicateOrderLineWithDifferentAddOns(
                    order: lorder!,
                    context: context,
                    taxPercentage: taxperc1,
                    taxPerc: double.parse(taxperc[1]),
                    customProduct: customizedProduct,
                    remarks: remarks,
                    isEdit: false,
                    posAddOns: posAddOns,
                    quantity: customQuantity ?? 1,);
            if (!context.mounted) return;

            await Provider.of<OrdersProvider>(context, listen: false)
                .insertIntoPosAddOnDao(
                    order: lorder,
                    customProduct: customizedProduct,
                    taxPercentage: taxperc1,
                    quantity: customQuantity ?? 1,
                    remarks: remarks,
                    addOns: selectedAddOns,
                    context: context,);
            if (!context.mounted) return;
            Navigator.of(context).pop();
            return;
          }
          localOrderLineId = matchedOrderLine!.id.toString();

          matchedOrderLine?.addOn = fetchedPosAddOns;
          if (!context.mounted) return;
          final uProviderForThisLoop = Provider.of<UserProvider>(context, listen: false);
          for (var addon in selectedAddOns) {
            posAddOns.add(PosAddOns(
                companyId: addon.companyId ?? "",
                productCode: addon.productId.toString(),
                productName: addon.productName,
                productId: addon.productId,
                amount: addon.rate.toString(),
                qty: 1,
                deleted: 0,
                toDeleteFromDb: addon.toDeleteFromDb,
                masterProductID: customizedProduct.productId.toString(),
                localOrderLinesID: localOrderLineId,
                postedDate: DateTime.now().toIso8601String(),
                postedUserName: uProviderForThisLoop.user.firstName!,
                salesInvoiceId: int.parse(lorder!.salesInvoiceId.toString()),
                salesInvoiceLineId: int.tryParse(
                    matchedOrderLine?.salesInvoiceLineId.toString() ?? "0",),
                salesInvoiceLineAddonId: int.tryParse(
                    matchedOrderLine?.salesInvoiceLineAddonId.toString() ??
                        "0",),
                taxId: customizedProduct.taxId,
                orderId: (lorder.invoiceNo as String?) ?? "",
                orderNo: (lorder.invoiceNo as String?) ?? "",
                description: addon.productName,
                taxAmount: double.parse(addon.rate.toString()) * taxperc1,
                discount: 0,
                discountedAmount: 0,
                discountPerc: 0,
                creditnoteAmount: 0,
                netAmount: double.parse(addon.rate.toString()),
                createdBy: uProviderForThisLoop.user.userId,
                createdOn: DateTime.now().toIso8601String(),
                modifiedBy: uProviderForThisLoop.user.userId,
                modifiedOn: DateTime.now(),
                binId: 0,),);
          }

          if (matchedOrderLine!.id != null) {
            await OrderLineDao().queryUpdateRowsById(

                int.tryParse(matchedOrderLine!.id.toString()),
                matchedOrderLine!.salesInvoiceId.toString(),
                customizedProduct.productId.toString(),
                (double.parse(matchedOrderLine!.amount ?? "0.0") *
                    taxperc1 *
                    (customQuantity ?? 1)),
                (((double.parse(matchedOrderLine!.amount ?? "0.0") * taxperc1) +
                        double.parse((matchedOrderLine!.amount ?? "0.0"))) *
                    (customQuantity ?? 1)),
                double.parse(customQuantity.toString()),
                0,);

            await OrdersDao().insertOrUpdateForFetching1(Orders(
                salesInvoiceId: lorder?.salesInvoiceId,
                invoiceNo: lorder?.invoiceNo,
                amount: customizedProduct.rate,
                taxAmount: (double.parse(matchedOrderLine!.amount ?? "0.0") *
                        taxperc1 *
                        (customQuantity ?? 1))
                    .toString(),
                netAmount: (((double.parse(matchedOrderLine!.amount ?? "0.0") *
                                taxperc1) +
                            double.parse((matchedOrderLine!.amount ?? "0.0"))) *
                        (customQuantity ?? 1))
                    .toString(),),);
          } else {
            if (!context.mounted) return;
            await Provider.of<OrdersProvider>(context, listen: false)
                .duplicateOrderLineWithDifferentAddOns(
                    order: lorder!,
                    context: context,
                    taxPercentage: taxperc1,
                    taxPerc: double.parse(taxperc[1]),
                    customProduct: customizedProduct,
                    remarks: remarks,
                    isEdit: false,
                    posAddOns: posAddOns,
                    quantity: customQuantity ?? 1,);
            if (!context.mounted) return;

            await Provider.of<OrdersProvider>(context, listen: false)
                .insertIntoPosAddOnDao(
                    order: lorder,
                    customProduct: customizedProduct,
                    taxPercentage: taxperc1,
                    quantity: customQuantity ?? 1,
                    addOns: selectedAddOns,
                    remarks: remarks,
                    context: context,);
          }
          if (!context.mounted) return;

          Navigator.of(context).pop();
        } else {
          if (dbOrderLine.isEmpty) {
            if (!context.mounted) return;
            await Provider.of<OrdersProvider>(context, listen: false)
                .insertIntoOrderLine(
                    orderLine: orderLine,
                    order: lorder,
                    context: context,
                    customQuantity: customQuantity,
                    quantity: quantity,
                    taxPerc: double.parse(taxperc[1]),
                    taxPercentage: taxperc1,
                    remarks: remarks,
                    posAddOns: posAddOns,
                    isEditMode: isEditMode,
                    customizedProduct: customizedProduct,);
          }
          final List<OrderLine> orderlines = await OrderLineDao().queryAllRows();
          localOrderLineId = dbOrderLine.isNotEmpty
              ? dbOrderLine[0].id.toString()
              : orderlines.last.id.toString();
          final List<PosAddOns> toBeDeletedOrders = [];
          if (isEditMode && orderLine != null && fetchedPosAddOns.isNotEmpty) {
            for (var i = 0; i < customizedProduct.addOn!.length; i++) {
              for (var j = 0; j < fetchedPosAddOns.length; j++) {
                if (fetchedPosAddOns[j].productId ==
                    customizedProduct.addOn![i].productId) {
                  customizedProduct.addOn![i].toDeleteFromDb = false;
                  if (customizedProduct.addOn![i].selectedAddOn == false) {
                    toBeDeletedOrders.add(fetchedPosAddOns[j]);
                    customizedProduct.addOn![i].toDeleteFromDb = true;
                    selectedAddOns.add(customizedProduct.addOn![i]);
                  }
                }
              }
            }
          }
          if (toBeDeletedOrders.isNotEmpty) {
            for (final element in toBeDeletedOrders) {
              if (!context.mounted) return;
              await Provider.of<OrdersProvider>(context, listen: false)
                  .deletePosAddOnFromServer(
                      status: '1',
                      id: element.ids.toString(),
                      orderNo: element.salesInvoiceLineId.toString(),
                      context: context,);
            }
          }
          if (!context.mounted) return;
          final uProviderForLoop = Provider.of<UserProvider>(context, listen: false);

          for (var addon in selectedAddOns) {
            posAddOns.add(PosAddOns(
                companyId: uProviderForLoop.userData.companyid.toString(),
                productCode: addon.addonProductId.toString(),
                productName: addon.productName,
                amount: addon.rate.toString(),
                qty: 1,
                deleted: 0,
                toDeleteFromDb: addon.toDeleteFromDb,
                masterProductID: customizedProduct.productId.toString(),
                orderLinesID: dbOrderLine.isNotEmpty
                    ? dbOrderLine[0].salesInvoiceLineId
                    : null,
                localOrderLinesID: localOrderLineId,
                postedDate: DateTime.now().toIso8601String(),
                postedUserName: uProviderForLoop.user.firstName.toString(),
                postedUserId: uProviderForLoop.user.userId.toString(),
                salesInvoiceId:
                    int.tryParse(lorder?.salesInvoiceId?.toString() ?? ""),
                orderId: lorder?.salesInvoiceId?.toString() ?? "",
                orderNo: (lorder!.invoiceNo as String?),
                salesInvoiceLineId: 0,
                salesInvoiceLineAddonId: 0,
                productId: int.tryParse(addon.productId.toString()) ?? 0,
                taxId: 0,
                rate: double.tryParse(addon.rate.toString()) ?? 0,
                description: addon.description ?? "",
                taxAmount: 0,
                discount: 0,
                discountedAmount: 0,
                discountPerc: 0,
                creditnoteAmount: 0,
                netAmount: double.tryParse(addon.rate.toString()) ?? 0,
                createdBy: int.tryParse(uProviderForLoop.user.userId.toString()) ?? 0,
                createdOn: DateTime.now().toIso8601String(),
                modifiedBy: int.tryParse(uProviderForLoop.user.userId.toString()) ?? 0,
                modifiedOn: DateTime.now(),
                binId: 0,),);
          }
          if (selectedAddOns.isEmpty) {
            posAddOns.add(PosAddOns(
                companyId: uProviderForLoop.userData.companyid.toString(),
                productCode: "7890987698763566",
                productName: "dummy",
                amount: "0",
                qty: 1,
                deleted: 0,
                toDeleteFromDb: false,
                masterProductID: customizedProduct.productId.toString(),
                orderLinesID: dbOrderLine.isNotEmpty
                    ? dbOrderLine[0].salesInvoiceLineId
                    : null,
                localOrderLinesID: localOrderLineId,
                postedDate: DateTime.now().toIso8601String(),
                postedUserName: uProviderForLoop.user.firstName.toString(),
                postedUserId: uProviderForLoop.user.userId.toString(),
                salesInvoiceId:
                    int.tryParse(lorder!.salesInvoiceId?.toString() ?? ""),
                orderId: lorder.salesInvoiceId?.toString() ?? "",
                orderNo: lorder.invoiceNo as String?,),);
          }

          for (PosAddOns posAddOn in posAddOns) {
            if (!context.mounted) return;
            await PosAddOnsDao()
                .insertOrUpdateForFetching(posAddOn, context: context);
          }
          final List<PosAddOns> x = [];
          for (var i = 0; i < posAddOns.length; i++) {
            if (posAddOns[i].toDeleteFromDb == false) {
              x.add(posAddOns[i]);
            }
          }

          var amt = double.parse(customizedProduct.rate.toString());
          if (x.isNotEmpty) {
            for (var i = 0; i < x.length; i++) {
              amt += double.parse(x[i].amount ?? "0");
            }
          }

          await OrderLineDao().queryUpdateRowsOnAddOn(
              id: int.parse(localOrderLineId),
              remarks: remarks == null || remarks == "null" ? null : remarks,
              orderId: lorder?.salesInvoiceId,
              productId: customizedProduct.productId.toString(),
              amount: amt.toString(),
              quantity: double.parse(customQuantity.toString()),
              taxamount: ((double.parse(amt.toString()) * taxperc1 * quantity)),
              netAmount: ((double.parse(amt.toString()) * taxperc1) +
                      double.parse(amt.toString())) *
                  quantity,);

          await OrdersDao().insertOrUpdateForFetching1(Orders(
              salesInvoiceId: lorder?.salesInvoiceId,
              invoiceNo: lorder?.invoiceNo,
              amount: customizedProduct.rate,
              taxAmount:
                  (double.parse(customizedProduct.rate.toString()) * taxperc1)
                      .toString(),
              netAmount: ((double.parse(customizedProduct.rate.toString()) *
                          taxperc1) +
                      double.parse((customizedProduct.rate.toString())))
                  .toString(),),);
          if (!context.mounted) return;
          Navigator.of(context).pop();
        }
      } catch (e) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Try again',
            duration: const Duration(milliseconds: 800),);
        if (!context.mounted) return;
        Navigator.of(context).pop();
      }
    }
  }

  return showModalBottomSheet<void>(
    context: context1,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(builder: (context, setState) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setQty(context);

    });
    return FutureBuilder(
        future: selectAndUnselect(),
        builder: (context, snapshot) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.76,

            padding: EdgeInsets.zero,
            margin: EdgeInsets.only(right: 300.sw, left: 96.sw),
            decoration: BoxDecoration(
                color: themeProvider.primaryColorDark,
                border: Border.all(
                    color: themeProvider.secondaryHeaderColor.withValues(alpha: 0.3),),
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(3.0),
                    topRight: Radius.circular(3.0),),),
            child: ListView(
              children: [
                IntrinsicHeight(
                  child: Container(

                    color: themeProvider.primaryColorDark,
                    child: Row(
                      children: [
                        Container(
                          width: 373.sw,
                          padding: EdgeInsets.only(top: 25.sh, left: 16.sw),
                          child: Text(
                            customizedProduct.productName!,
                            style: kfLargeTitleM.copyWith(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                        ),
                        VerticalDivider(
                          color: themeProvider.secondaryHeaderColor,
                          width: 1,
                          thickness: 0.5,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.sw,
                            vertical: 28.sh,
                          ),
                          child: SvgPicture.asset('assets/svg/document.svg'),
                        ),
                        VerticalDivider(
                          color: themeProvider.secondaryHeaderColor,
                          width: 1,
                          thickness: 0.5,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: 40.sw, top: 17.sh, bottom: 15.sh,),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (context.read<ProductsProvider>().quantity != 1) {
                                    onSubtractTap(context);
                                  }

                                },
                                child: Container(
                                    color: themeProvider.secondaryHeaderColor
                                        .withValues(alpha: 0.15),
                                    child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4.sw, vertical: 4.sh,),
                                        child: SvgPicture.asset(
                                          'assets/svg/subtract-small.svg',
                                          width: 38.sw,
                                          height: 38.sh,
                                        ),),),
                              ),
                              Container(
                                padding:
                                    EdgeInsets.only(left: 20.sw, right: 20.sw),
                                child: Text(
                                    context
                                        .watch<ProductsProvider>()
                                        .quantity
                                        .toString(),
                                    style: kfExtraLargeTitleM.copyWith(
                                        color: themeProvider
                                            .secondaryHeaderColor,),),
                              ),
                              GestureDetector(
                                onTap: () {
                                  onAddTap(context);

                                },
                                child: Padding(
                                  padding: EdgeInsets.only(right: 40.sw),
                                  child: Container(
                                    color: themeProvider.secondaryHeaderColor
                                        .withValues(alpha: 0.15),
                                    child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4.sw, vertical: 4.sh,),
                                        child: SvgPicture.asset(
                                          'assets/svg/add-small.svg',
                                          width: 33.sw,
                                          height: 33.sw,
                                        ),),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 95.sw,
                          height: 44.sh,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: themeProvider.secondaryHeaderColor,),
                              onPressed: () async {
                                await onAddPress(
                                    customQuantity: context
                                        .read<ProductsProvider>()
                                        .quantity,
                                    context: context,);
                              },
                              child: Text(
                                'Add',
                                style: kfDisplayTitleSB,
                              ),),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 10.sh,
                  color: themeProvider.primaryColorDark,
                ),
                customizedProduct.conditions != null
                    ? customizedProduct.conditions!.isEmpty
                        ? const SizedBox()
                        : Padding(
                            padding: EdgeInsets.only(
                                left: 16.sw, right: 16.sw, top: 40.sh,),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Strings.preferences,
                                  style: kfDisplayTitleSB.copyWith(
                                      color: themeProvider.cardColor,),
                                ),
                                SizedBox(
                                  height: 12.sh,
                                ),
                                preferenceListView(
                                    setState,
                                    customizedProduct.conditions,
                                    customizedProduct,
                                    isEditMode,
                                    orderLine,
                                    context,),
                              ],
                            ),
                          )
                    : const SizedBox(),
                SizedBox(
                  height: 40.sh,
                ),
                customizedProduct.addOn != null
                    ? customizedProduct.addOn!.isEmpty
                        ? const SizedBox()
                        : Padding(
                            padding: EdgeInsets.only(left: 16.sw, right: 16.sh),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Strings.addOns,
                                  style: kfDisplayTitleSB.copyWith(
                                      color: themeProvider.cardColor,),
                                ),
                                SizedBox(
                                  height: 12.sh,
                                ),
                                customizedProduct.addOn != null
                                    ? addOnGridView(customizedProduct.addOn!)
                                    : const SizedBox(),
                              ],
                            ),
                          )
                    : const SizedBox(),
                SizedBox(
                  height: 40.sh,
                ),
              ],
            ),
          );
        },);
  },), enableDrag: false,)
      .whenComplete(refreshOrderLine!);
}

Widget sizeListView(List<Map<String, dynamic>>? sizes) {
  return SizedBox(
    height: 128.sh,
    child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: sizes!.length,
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: EdgeInsets.only(right: 16.sw),
            child: GestureDetector(
                onTap: () async {

                },
                child: sizeCard(sizes[index]),),
          );
        },),
  );
}

Widget preferenceListView(
    setState,
    List<AddOn>? preferences,
    Products customizedProduct,
    bool isEditMode,
    OrderLine? line,
    BuildContext context,) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return preferences == null || preferences.isEmpty
      ? const SizedBox()
      : SizedBox(
          height: 42.sh,
          child: ListView.builder(
              padding: const EdgeInsets.all(0),
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: preferences.length,
              itemBuilder: (BuildContext context, int index) {
                return Padding(
                  padding: EdgeInsets.only(right: 16.sw),
                  child: GestureDetector(
                      onTap: () async {
                        await context.read<ProductsProvider>().setPreference(
                            isEditMode: isEditMode,
                            customizedProduct: customizedProduct,
                            orderLine: line,
                            normalTap: true,
                            index: index,);

                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.sw, vertical: 12.sh,),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          gradient: LinearGradient(colors: [
                            themeProvider.primaryColor,
                            themeProvider.primaryColor,
                          ],),
                        ),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(right: 28.sw),
                                  child: Text(
                                    preferences[index].description ?? "",
                                    overflow: TextOverflow.ellipsis,
                                    style: kfBodyTitleM.copyWith(
                                        color:
                                            themeProvider.secondaryHeaderColor,),
                                  ),
                                ),
                                preferences[index].selectedPreference == true
                                    ? Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4.sw, vertical: 4.sh,),
                                        child: SizedBox(
                                          width: 16.sw,
                                          height: 16.sh,
                                          child: SvgPicture.asset(
                                            'assets/svg/square-checkbox-selected.svg',
                                          ),
                                        ),
                                      )
                                    : Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4.sw, vertical: 4.sh,),
                                        child: SizedBox(
                                          width: 16.sw,
                                          height: 16.sh,
                                          child: SvgPicture.asset(
                                            'assets/svg/square-unselected.svg',
                                            colorFilter: ColorFilter.mode(
                                                themeProvider.primaryColorDark,
                                                BlendMode.srcIn,),
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          ],
                        ),
                      ),),
                );
              },),
        );
}

GridView addOnGridView(List<AddOn> addOns) {
  return GridView.builder(
      physics: const ScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 1.2,),
      itemCount: addOns.length,
      itemBuilder: (context, int index) {
        return GestureDetector(
            onTap: () async {}, child: addOnCard(addOns[index]),);
      },);
}
