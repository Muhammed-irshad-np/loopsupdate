import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/products/data/models/category_model.dart' show Categories;

import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:provider/provider.dart';

import 'package:f2cflutter/features/products/data/datasources/addons_datasource.dart';
import 'package:f2cflutter/features/products/products.dart' show Products, AddOn, ProductLine, addCustomizationsWidget;

Widget subCategoryTabItem(
    {String? categoryName, int? orderCount, required context,}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(3),
    ),
    width: 115.sw,

    padding: EdgeInsets.all(8.sw),
    child: Text(
      categoryName ?? "",
      textAlign: TextAlign.center,
    ),
  );
}

Widget headerCategoryCard(Categories category) {
  return StatefulBuilder(builder: (context, setState) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return category.categoryId == "C0"
        ? Container(
            width: 176.sw,
            height: 64.sh,
            margin: EdgeInsets.only(right: 16.sw),
            padding: EdgeInsets.only(left: 17.sw, right: 17.sw),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: category.isSelectedCategory!
                  ? LinearGradient(
                      begin: const FractionalOffset(0, 0),
                      end: const FractionalOffset(3, 0),
                      colors: [
                        themeProvider.secondaryHeaderColor,
                        themeProvider.primaryColorLight,
                      ],
                    )
                  : LinearGradient(colors: [
                      themeProvider.primaryColor,
                      themeProvider.primaryColor,
                    ],),
            ),

            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    category.categoryName ?? "",
                    style: kfBodyTitleM.copyWith(
                        color: category.isSelectedCategory!
                            ? themeProvider.primaryColor
                            : themeProvider.secondaryHeaderColor,),
                  ),
                  SizedBox(
                      width: 24.sw,
                      height: 24.sh,
                      child: SvgPicture.asset('assets/svg/star.svg'),),
                ],
              ),
            ),
          )
        : Container(
            padding: EdgeInsets.only(left: 16.sw, top: 4.sh),
            margin: EdgeInsets.only(right: 16.sw),
            width: 176.sw,
            height: 64.sh,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: category.isSelectedCategory!
                  ? LinearGradient(
                      begin: const FractionalOffset(0, 0),
                      end: const FractionalOffset(3, 0),

                      colors: [
                        themeProvider.secondaryHeaderColor,
                        themeProvider.primaryColorLight,
                      ],
                    )
                  : LinearGradient(colors: [
                      themeProvider.primaryColor,
                      themeProvider.primaryColor,
                    ],),

            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  category.categoryName ?? "",
                  style: kfBodyTitleM.copyWith(
                      color: category.isSelectedCategory!
                          ? themeProvider.primaryColor
                          : themeProvider.secondaryHeaderColor,),
                ),
                SizedBox(height: 6.sh),
                Text(
                  '${category.count ?? 0} items',
                  style: kfDisplayTitleM.copyWith(
                      color: category.isSelectedCategory!
                          ? themeProvider.primaryColor
                          : themeProvider.secondaryHeaderColor,),
                ),
              ],
            ),
          );
  },);
}

Widget sizeCard(Map<String, dynamic> size) {
  return StatefulBuilder(builder: (context, setState) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
      padding: EdgeInsets.all(12.sd),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        gradient: (size["selectedSize"] as bool? ?? false)
            ? LinearGradient(
                begin: const FractionalOffset(0, 0),
                end: const FractionalOffset(3, 0),
                colors: [
                  themeProvider.secondaryHeaderColor,
                  themeProvider.primaryColorLight,
                ],
              )
            : LinearGradient(colors: [
                themeProvider.primaryColor,
                themeProvider.primaryColor,
              ],),
      ),
      width: 120.sw,
      height: 128.sh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  (size["title"] as String?) ?? "",
                  overflow: TextOverflow.ellipsis,
                  style: kfBodyTitleM.copyWith(
                      color: (size['selectedSize'] as bool? ?? false)
                          ? themeProvider.primaryColor
                          : themeProvider.secondaryHeaderColor,),
                ),
              ),
              (size['selectedSize'] as bool? ?? false)
                  ? SizedBox(
                      width: 16.sw,
                      height: 16.sh,
                      child: SvgPicture.asset(
                        'assets/svg/check-round-selected.svg',
                      ),
                    )
                  : SizedBox(
                      width: 16.sw,
                      height: 16.sh,
                      child:
                          SvgPicture.asset('assets/svg/checkbox-rounded.svg'),),
            ],
          ),
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                (size["price"] as String?) ?? "",
                style: kfDisplayTitleM.copyWith(
                    color: (size['selectedSize'] as bool? ?? false)
                        ? themeProvider.primaryColor
                        : themeProvider.secondaryHeaderColor,),
              ),
            ),
          ),
        ],
      ),
    );
  },);
}

Widget addOnCard(AddOn addOn) {
  return StatefulBuilder(builder: (context, setState) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return GestureDetector(
      onTap: () async {
        addOn.selectedAddOn = !addOn.selectedAddOn;
        setState(() {});

      },
      child: Container(
        padding: EdgeInsets.all(12.sd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          gradient: addOn.selectedAddOn
              ? LinearGradient(
                  begin: const FractionalOffset(0, 0),
                  end: const FractionalOffset(3, 0),
                  colors: [
                    themeProvider.secondaryHeaderColor,
                    themeProvider.primaryColorLight,
                  ],
                )
              : LinearGradient(colors: [
                  themeProvider.primaryColor,
                  themeProvider.primaryColor,
                ],),
        ),
        width: 120.sw,
        height: 128.sh,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    addOn.productName ?? "",
                    style: kfMediumTitleR.copyWith(
                        color: addOn.selectedAddOn
                            ? themeProvider.primaryColor
                            : themeProvider.secondaryHeaderColor,),
                  ),
                ),
                addOn.selectedAddOn
                    ? Padding(
                        padding: EdgeInsets.only(left: 5.sw),
                        child: SizedBox(
                          width: 16.sw,
                          height: 16.sh,
                          child: SvgPicture.asset(
                            'assets/svg/square-checkbox-selected.svg',
                          ),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.only(left: 5.sw),
                        child: SizedBox(
                            width: 16.sw,
                            height: 16.sh,
                            child: SvgPicture.asset(
                              'assets/svg/square-unselected.svg',
                              colorFilter: ColorFilter.mode(themeProvider.primaryColorDark, BlendMode.srcIn),
                            ),),
                      ),
              ],
            ),
            Expanded(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  addOn.rate.toString(),
                  style: kfDisplayTitleM.copyWith(
                      color: addOn.selectedAddOn
                          ? themeProvider.primaryColor
                          : themeProvider.secondaryHeaderColor,),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  },);
}

Widget orderLineCard(OrderLine orderLine,
    {VoidCallback? onAdd,
    VoidCallback? onSubtract,
    VoidCallback? onRefresh,
    Orders? lorder,}) {
  return Builder(builder: (context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
        color: themeProvider.primaryColorDark,
        padding: EdgeInsets.symmetric(horizontal: 12.sw, vertical: 12.sh),
        margin: EdgeInsets.only(bottom: 8.sh),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 4.sh),
                      child: Text(
                        orderLine.productName ?? "",
                        style: kfDisplayTitleM.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.sh),
                      child: Text(
                        orderLine.rate?.toString() ?? '0',
                        style: kfSmallTitleSB.copyWith(
                            color: themeProvider.cardColor,),
                      ),
                    ),
                    if (orderLine.remarks != null &&
                        orderLine.remarks != "null") ...[
                      Padding(
                        padding: EdgeInsets.only(top: 6.sh),
                        child: Text(
                          orderLine.remarks!,
                          style: kfSmallerTitleL.copyWith(
                              color: themeProvider.cardColor,),
                        ),
                      ),
                    ],
                    if (orderLine.customizations != null &&
                            orderLine.customizations!.isNotEmpty

                        ) ...[
                      Padding(
                        padding: EdgeInsets.only(top: 6.sh),
                        child: Text(
                          orderLine.customizationsWithPrice!.join(", "),
                          style: kfSmallerTitleL.copyWith(
                              color: themeProvider.cardColor,),
                        ),
                      ),
                    ],
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if ((lorder?.vflag != "4" &&
                                      lorder?.vflag != "5" &&
                                      (orderLine.productAddOn == "1" ||
                                  orderLine.productCondition == "1")) &&
                              orderLine.vflag == null) ...[
                            SizedBox(
                              width: 50,
                              height: 20,
                              child: ElevatedButton(

                                onPressed: () async {
                                  try {

                                    final List<Products> retrivedProducts =
                                        await ProductsDao().queryAllRowsById(
                                            orderLine.code?.toString() ?? "",);
                                    final Products matchedProduct =
                                        retrivedProducts[0];
                                    if (matchedProduct.haveAddon == true) {
                                      matchedProduct.addOn =
                                          await MasterAddOnsDao()
                                              .queryAllRowsByIdAndAddOn(
                                                  matchedProduct.productId
                                                      .toString(),
                                                  "1",);
                                    }
                                    if (matchedProduct.productCondition ==
                                        "1") {
                                      matchedProduct.conditions =
                                          await MasterAddOnsDao()
                                              .queryAllRowsByIdAndAddOn(
                                                  matchedProduct.productId
                                                      .toString(),
                                                  "0",);
                                    }
                                    if (matchedProduct.addOn != null) {
                                      for (var i = 0;
                                          i < matchedProduct.addOn!.length;
                                          i++) {
                                        matchedProduct
                                            .addOn![i].toDeleteFromDb = false;
                                      }
                                    }
                                    if (!context.mounted) return;
                                    await addCustomizationsWidget(
                                        matchedProduct, lorder,
                                        isEditMode: true,
                                        quantity: double.parse(
                                                orderLine.qty?.toString() ??
                                                    '1.0',)
                                            .toInt(),
                                        orderLine: orderLine,
                                        context1: context,
                                        refreshOrderLine: onRefresh,);
                                  }

                                  catch (e) {
                                    SnackbarService.rawSnackbar(
                                        backgroundColor: Colors.red,
                                        message: 'Try again',
                                        duration:
                                            const Duration(milliseconds: 800),);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.all(0),
                                  elevation: 0,
                                  backgroundColor: themeProvider.primaryColorDark,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    Strings.edit,
                                    textAlign: TextAlign.left,
                                    style: kfSmallerTitleR.copyWith(
                                      color: themeProvider.hintColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (orderLine.note != null &&
                              orderLine.vflag == null) ...[
                            GestureDetector(
                                onTap: () {
                                  showEditPopUp(context, orderLine,
                                      isEditMode: true,);
                                },
                                child: Text(
                                  "Edit Note",
                                  style: kfSmallerTitleR.copyWith(
                                    color: themeProvider.hintColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),),
                          ],
                        ],),
                    if (orderLine.note == null && orderLine.vflag == null) ...[
                      SizedBox(
                          width: 70,
                          height: 20,
                          child: ElevatedButton(
                            onPressed: () {
                              showEditPopUp(context, orderLine);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.all(0),
                              elevation: 0,
                              backgroundColor: themeProvider.primaryColorDark,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                Strings.addNote,
                                textAlign: TextAlign.left,
                                style: kfSmallerTitleR.copyWith(
                                  color: themeProvider.hintColor,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),),
                    ] else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (orderLine.note != "") ...[
                            Expanded(
                              child: Text(
                                orderLine.note ?? "",
                                style: kfSmallerTitleR.copyWith(
                                  color: themeProvider.hintColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (orderLine.vflag == null) ...[
                        GestureDetector(
                          onTap: onSubtract,
                          behavior: HitTestBehavior.translucent,
                          child: Container(
                              color: themeProvider.secondaryHeaderColor
                                  .withValues(alpha: 0.15),
                              child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 4.sw, vertical: 4.sh,),
                                  child: SvgPicture.asset(
                                    'assets/svg/subtract-small.svg',
                                    width: 16.sw,
                                    height: 16.sw,
                                  ),),),
                        ),
                      ],
                      GestureDetector(
                        onTap: onAdd,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.sw),
                          child: Text(
                              double.parse(orderLine.qty?.toString() ?? '1')
                                  .round()
                                  .toString(),
                              style: kfDisplayTitleSB.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),),
                        ),
                      ),
                      if (orderLine.vflag == null) ...[
                        GestureDetector(
                          onTap: onAdd,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            color: themeProvider.secondaryHeaderColor
                                .withValues(alpha: 0.15),
                            child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.sw, vertical: 4.sh,),
                                child: SvgPicture.asset(
                                  'assets/svg/add-small.svg',
                                  width: 16.sw,
                                  height: 16.sw,
                                ),),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 8.sh),
                    child: Text(
                      generateDoublePrecised(
                              double.parse(
                                  orderLine.netAmount?.toString() ?? '0',),
                              decimalPoints,)
                          .toString(),
                      style: kfSmallTitleSB.copyWith(
                          color: themeProvider.cardColor,),
                    ),
                  ),
                ],
              ),

            ],),);
  },);
}

Widget productLineCard(ProductLine product,
    {VoidCallback? onAdd,
    VoidCallback? onSubtract,
    VoidCallback? onRefresh,
    Orders? lorder,}) {
  return Builder(builder: (context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
        color: themeProvider.primaryColorDark,
        padding: EdgeInsets.symmetric(horizontal: 12.sw, vertical: 12.sh),
        margin: EdgeInsets.only(bottom: 8.sh),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 4.sh),
                      child: Text(
                        (product.productName as String?) ?? "",
                        style: kfDisplayTitleM.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.sh),
                      child: Text(
                        product.rate?.toString() ?? '',
                        style: kfSmallTitleSB.copyWith(
                            color: themeProvider.cardColor,),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onSubtract,
                        child: Container(
                            color: themeProvider.secondaryHeaderColor
                                .withValues(alpha: 0.15),
                            child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.sw, vertical: 4.sh,),
                                child: SvgPicture.asset(
                                  'assets/svg/subtract-small.svg',
                                  width: 16.sw,
                                  height: 16.sw,
                                ),),),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.sw),
                        child: Text(

                            double.parse(product.qty?.toString() ?? "0")
                                .round()
                                .toString(),
                            style: kfDisplayTitleSB.copyWith(
                                color: themeProvider.secondaryHeaderColor,),),
                      ),
                      InkWell(
                        onTap: onAdd,
                        child: Container(
                          color: themeProvider.secondaryHeaderColor
                              .withValues(alpha: 0.15),
                          child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4.sw, vertical: 4.sh,),
                              child: SvgPicture.asset(
                                'assets/svg/add-small.svg',
                                width: 16.sw,
                                height: 16.sw,
                              ),),
                        ),
                      ),
                    ],
                  ),

                ],
              ),
            ],),);
  },);
}

void showEditPopUp(BuildContext context, OrderLine line, {bool isEditMode = false}) {
  final TextEditingController notesController = TextEditingController();

  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;

  if (isEditMode) {
    notesController.text = line.note ?? "";
  }
  showCupertinoDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext cxt) {
        return StatefulBuilder(builder: (context, setState) {
          return CupertinoAlertDialog(
              title: Text(isEditMode ? "Edit Note" : "Add Note"),
              content: Material(
                color: themeProvider.shadowColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextField(
                      controller: notesController,
                      cursorColor: themeProvider.secondaryHeaderColor,
                      decoration: InputDecoration(
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                          hintText: 'Enter note',),
                    ),
                  ],
                ),
              ),
              actions: [
                CupertinoDialogAction(
                    child: Text(
                      "Save",
                      style:
                          TextStyle(color: themeProvider.secondaryHeaderColor),
                    ),
                    onPressed: () async {
                      line.note = notesController.text;
                      await OrderLineDao()
                          .insertOrUpdateForFetchingwithOrderlineId(line,
                              isEditNote: true, note: notesController.text,);
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    },),
                CupertinoDialogAction(
                    child: Text("Cancel",
                        style: TextStyle(
                            color: themeProvider.secondaryHeaderColor,),),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },),
              ],);
        },);
      },);
}
