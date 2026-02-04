
import 'dart:convert';

CompleteReport completeReportFromJson(String str) =>
    CompleteReport.fromJson(json.decode(str) as Map<String, dynamic>);

String completeReportToJson(CompleteReport data) => json.encode(data.toJson());

class CompleteReport {

  factory CompleteReport.fromJson(Map<String, dynamic> json) => CompleteReport(
        netSales: (json["netSales"] as num?)?.toDouble(),
        serviceCharge:
            json["serviceCharge"] == null ? 0 : (json["serviceCharge"] as num).toDouble(),
        taxCollected: (json["taxCollected"] as num?)?.toDouble(),
        totalRevenue: (json["totalRevenue"] as num?)?.toDouble(),
        nonRevSvc: json["nonRevSvc"],
        returns: json["returns"],
        voidTotal: json["voidTotal"],
        creditTotal: json["creditTotal"],
        chginGrand: json["chginGrand"],
        roundingTotal: json["roundingTotal"],
        grandTotal: json["grandTotal"],
        trainingTotal: json["trainingTotal"],
        checks: json["checks"],
        carriedOver: json["carriedOver"],
        begun: json["begun"],
        xferIn: json["xferIn"],
        paid: json["paid"],
        xferOut: json["xferOut"],
        outstanding: json["outstanding"],
        errorCorrect: json["errorCorrect"],
        noSale: json["noSale"],
        orderType: json["orderType"],
        discountCount: json["discountCount"] as int?,
        discountTotal: (json["discountTotal"] as num?)?.toDouble(),
        cash: (json["cash"] as num?)?.toDouble(),
        visa: json["visa"],
        master: json["master"],
        cashCount: json["cashCount"] as int?,
        cashAmount: (json["cashAmount"] as num?)?.toDouble(),
        masterCount: json["masterCount"] as int?,
        masterAmount: (json["masterAmount"] as num?)?.toDouble(),
        visaCount: json["visaCount"] as int?,
        visaAmount: (json["visaAmount"] as num?)?.toDouble(),
        salesCount: json["salesCount"] as int?,
        salesAmount: (json["salesAmount"] as num?)?.toDouble(),
        delivery: json["delivery"] as int?,
        deliveryAmount: (json["deliveryAmount"] as num?)?.toDouble(),
        dineIn: json["dineIn"] as int?,
        dineInAmount: (json["dineInAmount"] as num?)?.toDouble(),
        takeAway: json["takeAway"] as int?,
        takeAwayAmount: (json["takeAwayAmount"] as num?)?.toDouble(),
        damage: json["damage"],
        damageAmount: json["damageAmount"],
        inventory: json["inventory"] as int?,
        inventoryAmount: json["inventoryAmount"],
        dis10: json["dis10"],
        dis10Amt: json["dis10Amt"],
        dis20: json["dis20"],
        dis20Amt: json["dis20Amt"],
        dis30: json["dis30"],
        dis30Amt: json["dis30Amt"],
        dis40: json["dis40"],
        dis40Amt: json["dis40Amt"],
        dis50: json["dis50"],
        dis50Amt: json["dis50Amt"],
        dis60: json["dis60"],
        dis60Amt: json["dis60Amt"],
        dis70: json["dis70"],
        dis70Amt: json["dis70Amt"],
        dis80: json["dis80"],
        dis80Amt: json["dis80Amt"],
        dis90: json["dis90"],
        dis90Amt: json["dis90Amt"],
        dis100: json["dis100"],
        dis100Amt: json["dis100Amt"],
        salesExcludingTax: (json["salesExcludingTax"] as num?)?.toDouble(),
        tax5Perc: (json["tax5Perc"] as num?)?.toDouble(),
        totalQuantity: json["totalQuantity"] as int?,
        totalAmount: (json["totalAmount"] as num?)?.toDouble(),
        salesExcludingTaxCount: json["salesExcludingTaxCount"] as int?,
        cancelledQuantity: json["cancelledQuantity"] as int?,
        cancelledTotal: (json["cancelledTotal"] as num?)?.toDouble(),
        salesDiscountCount: json["salesDiscountCount"],
        salesDiscountAmount: json["salesDiscountAmount"],
        salesReturnQuantity: json["salesReturnQuantity"] as int?,
        salesReturnAmount: (json["salesReturnAmount"] as num?)?.toDouble(),
        price: json["price"],
        topSelling: json["topSelling"] == null
            ? []
            : List<TopSelling>.from(
                (json["topSelling"] as Iterable<dynamic>).map((x) => TopSelling.fromJson(x as Map<String, dynamic>)),),
        discount: json["discount"],
        taxExempt: json["taxExempt"],
        tax: json["tax"],
        tipsQuantity: json["tipsQuantity"] as int?,
        tipsAmount: (json["tipsAmount"] as num?)?.toDouble(),
        creditSaleAmount: (json["creditSaleAmount"] as num?)?.toDouble(),
        creditSaleQuantity: json["creditSaleQuantity"] as int?,
        returnedCashAmount: (json["returnedCashAmount"] as num?)?.toDouble(),
        returnedCashQuantity: json["returnedCashQuantity"] as int?,
        amexValue: (json["amexValue"] as num?)?.toDouble(),
        amexCount: json["amexCount"] as int?,
        unionCount: json["unionCount"] as int?,
        unionAmount: json["unionAmount"],
        messageId: json["messageID"],
        message: json["message"],
        customer: json["customer"],
        orderDineIn: json["orderDineIn"] == null
            ? []
            : List<OrderDineIn>.from(
                (json["orderDineIn"] as List<dynamic>).map((x) => OrderDineIn.fromJson(x as Map<String, dynamic>)),),
      );
  CompleteReport({
    this.netSales,
    this.serviceCharge,
    this.taxCollected,
    this.totalRevenue,
    this.nonRevSvc,
    this.returns,
    this.voidTotal,
    this.creditTotal,
    this.chginGrand,
    this.roundingTotal,
    this.grandTotal,
    this.trainingTotal,
    this.checks,
    this.carriedOver,
    this.begun,
    this.xferIn,
    this.paid,
    this.xferOut,
    this.outstanding,
    this.errorCorrect,
    this.noSale,
    this.orderType,
    this.discountCount,
    this.discountTotal,
    this.cash,
    this.visa,
    this.master,
    this.cashCount,
    this.cashAmount,
    this.masterCount,
    this.masterAmount,
    this.visaCount,
    this.visaAmount,
    this.salesCount,
    this.salesAmount,
    this.delivery,
    this.deliveryAmount,
    this.dineIn,
    this.dineInAmount,
    this.takeAway,
    this.takeAwayAmount,
    this.damage,
    this.damageAmount,
    this.inventory,
    this.inventoryAmount,
    this.dis10,
    this.dis10Amt,
    this.dis20,
    this.dis20Amt,
    this.dis30,
    this.dis30Amt,
    this.dis40,
    this.dis40Amt,
    this.dis50,
    this.dis50Amt,
    this.dis60,
    this.dis60Amt,
    this.dis70,
    this.dis70Amt,
    this.dis80,
    this.dis80Amt,
    this.dis90,
    this.dis90Amt,
    this.dis100,
    this.dis100Amt,
    this.salesExcludingTax,
    this.tax5Perc,
    this.totalQuantity,
    this.totalAmount,
    this.salesExcludingTaxCount,
    this.cancelledQuantity,
    this.cancelledTotal,
    this.salesDiscountCount,
    this.salesDiscountAmount,
    this.salesReturnQuantity,
    this.salesReturnAmount,
    this.price,
    this.topSelling,
    this.discount,
    this.taxExempt,
    this.tax,
    this.tipsQuantity,
    this.tipsAmount,
    this.creditSaleAmount,
    this.creditSaleQuantity,
    this.returnedCashAmount,
    this.returnedCashQuantity,
    this.amexValue,
    this.amexCount,
    this.unionCount,
    this.unionAmount,
    this.messageId,
    this.message,
    this.customer,
    this.orderDineIn,
  });

  double? netSales;
  dynamic serviceCharge;
  double? taxCollected;
  double? totalRevenue;
  dynamic nonRevSvc;
  dynamic returns;
  dynamic voidTotal;
  dynamic creditTotal;
  dynamic chginGrand;
  dynamic roundingTotal;
  dynamic grandTotal;
  dynamic trainingTotal;
  dynamic checks;
  dynamic carriedOver;
  dynamic begun;
  dynamic xferIn;
  dynamic paid;
  dynamic xferOut;
  dynamic outstanding;
  dynamic errorCorrect;
  dynamic noSale;
  dynamic orderType;
  int? discountCount;
  double? discountTotal;
  double? cash;
  dynamic visa;
  dynamic master;
  int? cashCount;
  double? cashAmount;
  int? masterCount;
  double? masterAmount;
  int? visaCount;
  double? visaAmount;
  int? salesCount;
  double? salesAmount;
  int? delivery;
  double? deliveryAmount;
  int? dineIn;
  double? dineInAmount;
  int? takeAway;
  double? takeAwayAmount;
  dynamic damage;
  dynamic damageAmount;
  int? inventory;
  dynamic inventoryAmount;
  dynamic dis10;
  dynamic dis10Amt;
  dynamic dis20;
  dynamic dis20Amt;
  dynamic dis30;
  dynamic dis30Amt;
  dynamic dis40;
  dynamic dis40Amt;
  dynamic dis50;
  dynamic dis50Amt;
  dynamic dis60;
  dynamic dis60Amt;
  dynamic dis70;
  dynamic dis70Amt;
  dynamic dis80;
  dynamic dis80Amt;
  dynamic dis90;
  dynamic dis90Amt;
  dynamic dis100;
  dynamic dis100Amt;
  double? salesExcludingTax;
  double? tax5Perc;
  int? totalQuantity;
  double? totalAmount;
  int? salesExcludingTaxCount;
  int? cancelledQuantity;
  dynamic cancelledTotal;
  dynamic salesDiscountCount;
  dynamic salesDiscountAmount;
  int? salesReturnQuantity;
  double? salesReturnAmount;
  dynamic price;
  List<TopSelling>? topSelling;
  dynamic discount;
  dynamic taxExempt;
  dynamic tax;
  int? tipsQuantity;
  double? tipsAmount;
  double? creditSaleAmount;
  int? creditSaleQuantity;
  double? returnedCashAmount;
  int? returnedCashQuantity;
  double? amexValue;
  int? amexCount;
  int? unionCount;
  dynamic unionAmount;
  dynamic messageId;
  dynamic message;
  dynamic customer;
  List<OrderDineIn>? orderDineIn;

  Map<String, dynamic> toJson() => {
        "netSales": netSales,
        "serviceCharge": serviceCharge,
        "taxCollected": taxCollected,
        "totalRevenue": totalRevenue,
        "nonRevSvc": nonRevSvc,
        "returns": returns,
        "voidTotal": voidTotal,
        "creditTotal": creditTotal,
        "chginGrand": chginGrand,
        "roundingTotal": roundingTotal,
        "grandTotal": grandTotal,
        "trainingTotal": trainingTotal,
        "checks": checks,
        "carriedOver": carriedOver,
        "begun": begun,
        "xferIn": xferIn,
        "paid": paid,
        "xferOut": xferOut,
        "outstanding": outstanding,
        "errorCorrect": errorCorrect,
        "noSale": noSale,
        "orderType": orderType,
        "discountCount": discountCount,
        "discountTotal": discountTotal,
        "cash": cash,
        "visa": visa,
        "master": master,
        "cashCount": cashCount,
        "cashAmount": cashAmount,
        "masterCount": masterCount,
        "masterAmount": masterAmount,
        "visaCount": visaCount,
        "visaAmount": visaAmount,
        "salesCount": salesCount,
        "salesAmount": salesAmount,
        "delivery": delivery,
        "deliveryAmount": deliveryAmount,
        "dineIn": dineIn,
        "dineInAmount": dineInAmount,
        "takeAway": takeAway,
        "takeAwayAmount": takeAwayAmount,
        "damage": damage,
        "damageAmount": damageAmount,
        "inventory": inventory,
        "inventoryAmount": inventoryAmount,
        "dis10": dis10,
        "dis10Amt": dis10Amt,
        "dis20": dis20,
        "dis20Amt": dis20Amt,
        "dis30": dis30,
        "dis30Amt": dis30Amt,
        "dis40": dis40,
        "dis40Amt": dis40Amt,
        "dis50": dis50,
        "dis50Amt": dis50Amt,
        "dis60": dis60,
        "dis60Amt": dis60Amt,
        "dis70": dis70,
        "dis70Amt": dis70Amt,
        "dis80": dis80,
        "dis80Amt": dis80Amt,
        "dis90": dis90,
        "dis90Amt": dis90Amt,
        "dis100": dis100,
        "dis100Amt": dis100Amt,
        "salesExcludingTax": salesExcludingTax,
        "tax5Perc": tax5Perc,
        "totalQuantity": totalQuantity,
        "totalAmount": totalAmount,
        "salesExcludingTaxCount": salesExcludingTaxCount,
        "cancelledQuantity": cancelledQuantity,
        "cancelledTotal": cancelledTotal,
        "salesDiscountCount": salesDiscountCount,
        "salesDiscountAmount": salesDiscountAmount,
        "salesReturnQuantity": salesReturnQuantity,
        "salesReturnAmount": salesReturnAmount,
        "price": price,
        "topSelling": topSelling == null
            ? <dynamic>[]
            : List<dynamic>.from(topSelling!.map((x) => x.toJson())),
        "discount": discount,
        "taxExempt": taxExempt,
        "tax": tax,
        "tipsQuantity": tipsQuantity,
        "tipsAmount": tipsAmount,
        "creditSaleAmount": creditSaleAmount,
        "creditSaleQuantity": creditSaleQuantity,
        "returnedCashAmount": returnedCashAmount,
        "returnedCashQuantity": returnedCashQuantity,
        "amexValue": amexValue,
        "amexCount": amexCount,
        "unionCount": unionCount,
        "unionAmount": unionAmount,
        "messageID": messageId,
        "message": message,
        "customer": customer,
        "orderDineIn": orderDineIn == null
            ? <dynamic>[]
            : List<dynamic>.from(orderDineIn!.map((x) => x.toJson())),
      };
}

class OrderDineIn {

  factory OrderDineIn.fromJson(Map<String, dynamic> json) => OrderDineIn(
        orderNo: json["orderNo"] ??
            json["salesInvoiceNo"] ??
            json["invoiceNo"] ??
            json["salesInvoiceId"],
        tableNo: json["tableNo"] as String?,
        noOfPersons: json["noOfPersons"] as int?,
        billAmount: json["billAmount"] as double?,
        orderType: json["orderType"],
        messageId: json["messageID"],
        message: json["message"],
      );
  OrderDineIn({
    this.orderNo,
    this.tableNo,
    this.noOfPersons,
    this.billAmount,
    this.orderType,
    this.messageId,
    this.message,
  });

  dynamic orderNo;
  String? tableNo;
  int? noOfPersons;
  double? billAmount;
  dynamic orderType;
  dynamic messageId;
  dynamic message;

  Map<String, dynamic> toJson() => {
        "orderNo": orderNo,
        "tableNo": tableNo,
        "noOfPersons": noOfPersons,
        "billAmount": billAmount,
        "orderType": orderType,
        "messageID": messageId,
        "message": message,
      };
}

class TopSelling {

  factory TopSelling.fromJson(Map<String, dynamic> json) => TopSelling(
        itemCode: json["itemCode"] as String?,
        amount: json["amount"] as double?,
        itemName: json["itemName"] as String?,
        quantity: json["quantity"] as int?,
        price: (json["price"] as num?)?.toDouble(),
        category: json["category"] as String?,
        subCategory: json["subCategory"] as String?,
        categoryId: json["categoryId"] as int?,
        subCategoryId: json["subCategoryId"] as int?,
        printerName: json["printerName"] as String?,
        dineIn: json["dineIn"] as int?,
        takeaway: json["takeaway"] as int?,
        delivery: json["delivery"] as int?,
        netAmount: (json["netAmount"] as num?)?.toDouble(),
        customerOrder: json["customerOrder"],
        totalAmountWithoutTax: json["totalAmountWithoutTax"],
        totalAmountWithTax: json["totalAmountWithTax"],
        totalDiscount: json["totalDiscount"],
        damagedVoidItems: json["damagedVoidItems"],
        inventoryVoidItems: json["inventoryVoidItems"],
        messageId: json["messageID"],
        message: json["message"],
      );
  TopSelling({
    this.itemCode,
    this.amount,
    this.itemName,
    this.quantity,
    this.price,
    this.category,
    this.subCategory,
    this.categoryId,
    this.subCategoryId,
    this.printerName,
    this.dineIn,
    this.takeaway,
    this.delivery,
    this.netAmount,
    this.customerOrder,
    this.totalAmountWithoutTax,
    this.totalAmountWithTax,
    this.totalDiscount,
    this.damagedVoidItems,
    this.inventoryVoidItems,
    this.messageId,
    this.message,
  });

  String? itemCode;
  double? amount; //totalAmount
  String? itemName;
  int? quantity;
  double? price;
  dynamic category;
  dynamic subCategory;
  dynamic categoryId;
  dynamic subCategoryId;
  String? printerName;
  int? dineIn;
  dynamic takeaway;
  dynamic delivery;
  double? netAmount;
  dynamic customerOrder;
  dynamic totalAmountWithoutTax;
  dynamic totalAmountWithTax;
  dynamic totalDiscount;
  dynamic damagedVoidItems;
  dynamic inventoryVoidItems;
  dynamic messageId;
  dynamic message;

  Map<String, dynamic> toJson() => {
        "itemCode": itemCode,
        "amount": amount,
        "itemName": itemName,
        "quantity": quantity,
        "price": price,
        "category": category,
        "subCategory": subCategory,
        "categoryId": categoryId,
        "subCategoryId": subCategoryId,
        "printerName": printerName,
        "dineIn": dineIn,
        "takeaway": takeaway,
        "delivery": delivery,
        "netAmount": netAmount,
        "customerOrder": customerOrder,
        "totalAmountWithoutTax": totalAmountWithoutTax,
        "totalAmountWithTax": totalAmountWithTax,
        "totalDiscount": totalDiscount,
        "damagedVoidItems": damagedVoidItems,
        "inventoryVoidItems": inventoryVoidItems,
        "messageID": messageId,
        "message": message,
      };
}
