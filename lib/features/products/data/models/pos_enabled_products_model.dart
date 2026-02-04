
import 'dart:convert';

import 'package:f2cflutter/features/products/data/datasources/addons_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';

List<Products> posEnabledProductsFromJson(String str) =>
    List<Products>.from((json.decode(str) as Iterable<dynamic>).map((x) => Products.fromJson(x as Map<String, dynamic>)));
List<Products> productsFromJson(String str) => List<Products>.from(
    (json.decode(str) as Iterable<dynamic>).map((x) => Products.fromMapFromServer(x as Map<String, dynamic>)),);

List<Products> chefproductsFromJson(String str) => List<Products>.from(
    (json.decode(str) as Iterable<dynamic>).map((x) => Products.fromMapFromServerForChef(x as Map<String, dynamic>)),);

String posEnabledProductsToJson(List<Products> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Products {

  Products({
    this.productId,
    this.qty,
    this.companyId,
    this.productName,
    this.productDescription,
    this.categoryName,
    this.subCategoryName,
    this.picture,
    this.binList,
    this.productCondition,
    this.tax,
    this.cost,
    this.rate,
    this.taxId,
    this.deviceId,
    this.taxRate,
    this.categoryId,
    this.subCategoryId,
    this.haveAddon,
    this.isSelected,
    this.isFav,
    this.addOn,
    this.conditions = const [],
    this.selectedProduct,
  });

  factory Products.fromJson(Map<String, dynamic> json) => Products(
        productId: json["productId"].toString(),
        qty: json["qty"] as int?,
        companyId: json["companyID"].toString(),
        productName: json["productName"] as String?,
        productDescription: json["productDescription"] as String?,
        categoryName: json["categoryName"] as String?,
        subCategoryName: json["subCategoryName"] as String?,
        picture: json["picture"] as String?,
        binList: json["binList"] as String?,
        productCondition: json["productCondition"],
        tax: json["tax"] as String?,
        cost: json["cost"].toString(),
        rate: json["rate"].toString(),
        taxId: json["taxId"] as int?,
        deviceId: json["deviceId"].toString(),
        taxRate: json["taxRate"] as int?,
        categoryId: json["categoryId"].toString(),
        subCategoryId: json["subCategoryId"].toString(),
        haveAddon: json["haveAddon"] as bool?,
        isSelected: json["isSelected"] as bool?,
        isFav: json["isFav"] as bool?,

        conditions: json["addOn"] == null
            ? []
            : List<AddOn>.from((json["addOn"] as Iterable<dynamic>).where((x) => (x as Map<String, dynamic>)["rate"] == 0).map(
                (x) => AddOn.fromJson(x as Map<String, dynamic>, (json["companyID"] as String?)?.toString() ?? ""),),),
        addOn: json["addOn"] == null
            ? []
            : List<AddOn>.from((json["addOn"] as Iterable<dynamic>)
                .where((x) => (x as Map<String, dynamic>)["rate"] != 0)
                .map((x) => AddOn.fromJson(x as Map<String, dynamic>, json["companyID"].toString())),),
      );
  factory Products.fromMapFromServer(Map<String, dynamic> json) => Products(
      companyId: json["companyID"] as String?,
      productId: json["productId"] as String?,
      productName: json["productName"] as String?,
      productDescription: json["productDescription"] as String?,
      categoryName: json["category"] as String?,
      subCategoryName: json["subCategory"] as String?,
      picture: json["picture"] as String?,
      binList: json["binList"] as String?,
      productCondition: json["productCondition"],
      tax: json["tax"] as String?,
      cost: json["cost"] as String?,
      rate: json["rate"] as String?,
      taxId: json["taxId"] as int?,
      deviceId: json["deviceId"] as String?,
      taxRate: json["taxRate"] as int?,
      categoryId: json["categoryId"] as String?,
      subCategoryId: json["subCategoryId"] as String?,
      haveAddon: json["haveAddon"] as bool?,
      isSelected: json["isSelected"] as bool?,
      isFav: json["isFav"] as bool?,
      addOn: List<AddOn>.from(
          (json["addOn"] as Iterable<dynamic>).map((x) => AddOn.fromJson(x as Map<String, dynamic>, json["companyID"] as String)),),
      conditions: List<AddOn>.from(
          (json["conditions"] as Iterable<dynamic>).map((x) => AddOn.fromJson(x as Map<String, dynamic>, json["companyID"] as String)),),);

  factory Products.fromMapFromServerForChef(Map<String, dynamic> json) =>
      Products(
          productId: json["productid"] as String?,
          productName: json["productname"] as String?,
          cost: json["cost"] as String?,);

  factory Products.fromMapFromDB(Map<String, dynamic> json) {
    final Products data = Products(
        productId: json[ProductsDao.productId] as String?,
        productName: json[ProductsDao.name] as String?,
        productDescription: json[ProductsDao.description] as String?,
        companyId: json[ProductsDao.companyId] as String?,
        categoryName: json[ProductsDao.category] as String?,
        subCategoryName: json[ProductsDao.subCategory] as String?,
        categoryId: json[ProductsDao.categoryId] as String?,
        subCategoryId: json[ProductsDao.subCategoryId] as String?,
        rate: json[ProductsDao.rate] as String?,
        tax: json[ProductsDao.tax] as String?,
        taxId: json[ProductsDao.taxId] as int?,
        productCondition: json[ProductsDao.productCondition] as String?,
        picture: json[ProductsDao.picture] as String?,
        deviceId: json[ProductsDao.deviceId] as String?,
        haveAddon: json[ProductsDao.haveAddon] == 1 ? true : false,
        cost: json[ProductsDao.cost] as String?,);
    return data;
  }
  final String? productId;
  final int? qty;
  final String? companyId;
  final String? productName;
  final String? productDescription;
  final String? categoryName;
  final String? subCategoryName;
  final String? picture;
  final String? binList;
  final dynamic productCondition;
  final String? tax;
  final String? cost;
  final String? rate;
  final int? taxId;
  final String? deviceId;
  final int? taxRate;
  final String? categoryId;
  final String? subCategoryId;
  final bool? haveAddon;
  final bool? isSelected;
  final bool? isFav;
  List<AddOn>? addOn;
  List<AddOn>? conditions = [];
  bool? selectedProduct = false;

  Map<String, dynamic> toJson() => {
        "productId": productId,
        "qty": qty,
        "companyID": companyId,
        "productName": productName,
        "productDescription": productDescription,
        "categoryName": categoryName,
        "subCategoryName": subCategoryName,
        "picture": picture,
        "binList": binList,
        "productCondition": productCondition,
        "tax": tax,
        "cost": cost,
        "rate": rate,
        "taxId": taxId,
        "deviceId": deviceId,
        "taxRate": taxRate,
        "categoryId": categoryId,
        "subCategoryId": subCategoryId,
        "haveAddon": haveAddon,
        "isSelected": isSelected,
        "isFav": isFav,
        "addOn": addOn == null
            ? <dynamic>[]
            : List<dynamic>.from(addOn!.map((x) => x.toJson())),
      };

  Map<String, dynamic> toMapToDb() => {
        ProductsDao.id: productId,
        ProductsDao.productId: productId,
        ProductsDao.companyId: companyId,
        ProductsDao.name: productName,
        ProductsDao.description: productDescription,
        ProductsDao.category: categoryName,
        ProductsDao.subCategory: subCategoryName,
        ProductsDao.categoryId: categoryId,
        ProductsDao.subCategoryId: subCategoryId,
        ProductsDao.rate: rate,
        ProductsDao.deviceId: deviceId,
        ProductsDao.tax: tax,
        ProductsDao.taxId: taxId,
        ProductsDao.code: productId,
        ProductsDao.barcode: "",
        ProductsDao.productAddOn: haveAddon == true ? "1" : "0",
        ProductsDao.productCondition: productCondition,
        ProductsDao.haveAddon: haveAddon,
      };
}

class AddOn {

  AddOn({
    this.id,
    this.productId,
    this.addonProductId,
    this.productName,
    this.rate,
    this.description,
    this.isAddOn,
    this.toDeleteFromDb = false,
    this.selectedPreference = false,
    this.selectedAddOn = false,
    this.companyId,
  });

  factory AddOn.fromJson(Map<String, dynamic> json, String companyId) => AddOn(
      productId: json["productId"] as int?,
      addonProductId: json["addonProductId"] as int?,
      productName: json["productName"] as String?,
      rate: (json["rate"] as num?)?.toDouble(),
      description: json["productName"] as String?,
      companyId: companyId,);

  factory AddOn.fromMapFromDB(Map<String, dynamic> json) {
    final AddOn data = AddOn(
        addonProductId: int.tryParse((json[MasterAddOnsDao.productID] as String?) ?? "0"),
        productId: int.tryParse((json[MasterAddOnsDao.masterProductID] as String?) ?? "0"),
        productName: json[MasterAddOnsDao.productName] as String?,
        rate: double.tryParse((json[MasterAddOnsDao.rate] as String?) ?? "0.0"),
        description: json[MasterAddOnsDao.description] as String?,
        isAddOn: json[MasterAddOnsDao.isAddOn] as String?,);
    return data;
  }
  final int? productId;
  final int? addonProductId;
  final String? productName;
  final double? rate;
  final String? description;
  String? isAddOn;
  bool toDeleteFromDb = false;
  bool selectedPreference = false;
  bool selectedAddOn = false;
  String? companyId;
  String? id;

  Map<String, dynamic> toJson() => {
        "id": id,
        "productId": productId,
        "addonProductId": addonProductId,
        "productName": productName,
        "rate": rate,
      };

  Map<String, dynamic> toMapToDb(
          {bool isItAddOn = false,
          String? pId,
          String? mId,
          String? quantity,
          String? description,}) =>
      {
        MasterAddOnsDao.masterProductID: mId,
        MasterAddOnsDao.productName: productName,
        MasterAddOnsDao.productID: pId,
        MasterAddOnsDao.quantity: quantity,
        MasterAddOnsDao.rate: rate,
        MasterAddOnsDao.description: productName,
        MasterAddOnsDao.isAddOn: isItAddOn ? "1" : "0",
      };
}

class ProductLine {

  ProductLine(
      {this.salesInvoiceLineId,
      this.salesInvoiceId,
      this.code,
      this.productName,
      this.taxId,
      this.rate,
      this.amount,
      this.description,
      this.remarks,
      this.qty,
      this.taxAmount,
      this.discount,
      this.discountedAmount,
      this.discountPerc,
      this.creditnoteAmount,
      this.netAmount,
      this.createdBy,
      this.createdOn,
      this.modifiedBy,
      this.modifiedOn,
      this.binId,
      this.vflag,
      this.addOn,
      this.salesInvoiceLineAddonId,
      this.deleted = 0,
      this.displayRemaining = "0.0",
      this.returnQuantity = "0.0",
      this.postApprovedUserId = "1",
      this.damage = "1",
      this.reason = "",
      this.deviceId = "",
      this.companyId = "",
      this.categoryId = "",
      this.subCategoryId = "",
      this.postedDate = "",
      this.postedUserName = "",
      this.productId = "",
      this.postedUserId = "",
      this.productCondition = "",
      this.tableName = "",
      this.tax = "",
      this.taxPerc = "",
      this.customized = "",
      this.selectedLine = false,
      this.customizationsWithPrice,
      this.customizations,
      this.productAddOn = "",
      this.note = "",
      this.invoiceDate,
      this.orderTime,
      this.voidQuantity = "1.0",
      this.id = "",}) {
    actions = ["Damage", "Resell", "Not yet started"];
    selectedAction = actions![0] as String?;
  }

  factory ProductLine.fromJson(Map<String, dynamic> json) => ProductLine(
        salesInvoiceLineId: json["salesInvoiceLineId"] as String?,
        salesInvoiceId: json["salesInvoiceId"] as String?,
        code: json["productId"] == null ? "" : (json["productId"] as dynamic).toString(),
        productName: json["productName"],
        taxId: json["taxId"] as int?,
        rate: json["rate"] as int?,
        amount: json["amount"] as int?,
        description: json["description"] as String?,
        remarks: (json["remarks"] as String?) ?? "",
        qty: json["qty"] == null ? "" : (json["qty"] as dynamic).toString(),
        taxAmount: (json["taxAmount"] as num?)?.toDouble(),
        discount: json["discount"] as int?,
        discountedAmount: json["discountedAmount"] as int?,
        discountPerc: json["discountPerc"] as int?,
        creditnoteAmount: json["creditnoteAmount"] as int?,
        netAmount: (json["netAmount"] as num?)?.toDouble(),
        createdBy: json["createdBy"] as int?,
        createdOn: json["createdOn"] == null
            ? null
            : DateTime.parse(json["createdOn"] as String),
        modifiedBy: json["modifiedBy"] as int?,
        modifiedOn: json["modifiedOn"] == null
            ? null
            : DateTime.parse(json["modifiedOn"] as String),
        binId: json["binId"] as int?,
        vflag: json["vflag"] as int?,
        addOn: json["addOn"] as int?,
        salesInvoiceLineAddonId: json["salesInvoiceLineAddonId"] as int?,
      );
  String? salesInvoiceLineId;
  String? salesInvoiceId;
  String? code;
  dynamic productName;
  int? taxId;
  int? rate;
  int? amount;
  String? description;
  String? remarks;
  String? qty;
  double? taxAmount;
  int? discount;
  int? discountedAmount;
  int? discountPerc;
  int? creditnoteAmount;
  double? netAmount;
  int? createdBy;
  DateTime? createdOn;
  int? modifiedBy;
  DateTime? modifiedOn;
  int? binId;
  int? vflag;
  int? deleted;
  dynamic addOn;
  int? salesInvoiceLineAddonId;
  String? displayRemaining = "0.0";
  String? returnQuantity;
  String? postApprovedUserId;
  String? damage;
  String deviceId;

  String? reason;
  String? companyId;
  String? categoryId;
  String subCategoryId;
  String postedDate;
  String postedUserName;
  String productId;
  String postedUserId;
  String productCondition;
  String tableName = "";
  String tax;
  String taxPerc;
  String customized;
  bool selectedLine;
  String? voidQuantity = "1.0";
  List<String>? actions = ["Damage", "Resell", "Not yet started"];
  String? selectedAction;
  List<dynamic>? customizations;
  List<dynamic>? customizationsWithPrice;
  String productAddOn;
  String note;
  String? invoiceDate;
  String? orderTime;
  String id;

  Map<String, dynamic> toJson() => {
        "salesInvoiceLineId": salesInvoiceLineId,
        "salesInvoiceId": salesInvoiceId,
        "productId": code,
        "productName": productName,
        "taxId": taxId,
        "rate": rate,
        "amount": amount,
        "description": description,
        "remarks": remarks,
        "qty": qty,
        "taxAmount": taxAmount,
        "discount": discount,
        "discountedAmount": discountedAmount,
        "discountPerc": discountPerc,
        "creditnoteAmount": creditnoteAmount,
        "netAmount": netAmount,
        "createdBy": createdBy,
        "createdOn": createdOn?.toIso8601String(),
        "modifiedBy": modifiedBy,
        "modifiedOn": modifiedOn?.toIso8601String(),
        "binId": binId,
        "vflag": vflag,
        "addOn": addOn,
        "salesInvoiceLineAddonId": salesInvoiceLineAddonId,
      };
}
