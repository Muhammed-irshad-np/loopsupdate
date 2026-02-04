import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/products/data/models/category_model.dart' show Categories;
import 'package:f2cflutter/features/products/products.dart' show Products, ProductLine, chefproductsFromJson;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';


class ChefProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  bool isOrderApiLoading = false;
  List<Products> productsForChef = [];
  List<Orders>? createdChefOrders = [];
  List<ProductLine>? createdChefProductLine = [];
  List<Products> filteredProducts = [];
  List<Categories> categories = [];
  Orders? globalOrder;

  Future<List<Products>> fetchProductsFromServer(BuildContext context) async {
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();
    final Response response = await _provider
        .get('/BillOfMaterial/GetNonBOMProducts?id=&companyid=$companyId') as Response;
    if (response.statusCode == 200) {
      productsForChef = chefproductsFromJson(response.body);
      notifyListeners();
      return productsForChef;
    } else {
      return [];
    }
  }

  Future<List<Orders>> fetchOrdersFromServerByChef() async {
    createdChefOrders = await OrdersDao().queryAllRowsForChef();
    createdChefOrders!.add(Orders(invoiceNo: 'Select Order'));
    if (createdChefOrders!.isNotEmpty) {
      for (Orders order in createdChefOrders!) {
            order.salesInvoiceLines =
            await OrderLineDao().queryAllOrderRows((order.invoiceNo ?? '').toString());
        order.productLines = [];
        if (order.salesInvoiceLines!.isNotEmpty) {
          for (OrderLine line in order.salesInvoiceLines!) {
            final ProductLine productLine = ProductLine(
                id: line.id!,
                salesInvoiceId: line.salesInvoiceId,
                productId: line.code.toString(),
                productName: line.productName,
                salesInvoiceLineId: line.salesInvoiceId,
                qty: line.qty.toString(),
                invoiceDate:
                    line.createdOn?.toIso8601String().split('T')[0] ?? "",
                orderTime: line.createdOn?.toIso8601String() ?? "",
                deleted: line.deleted,
                rate: int.tryParse(line.amount ?? "0"),);
            order.productLines!.add(productLine);
          }
        }
      }
    }

    return createdChefOrders ?? [];
  }

  void changeLoaderOnOrderSubmit({bool? status = false}) {
    isOrderApiLoading = status!;
    notifyListeners();
  }

  Future<Response> savePOSOrderWithProductLines(
      Orders body, BuildContext context,) async {
    final Response res = await _provider.post(
        '/POSOrder/savePOSOrderlist', body.toMapToServerForChef(),) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);
    return Response('', 400);
  }

  Future<void> setGlobalOrder({String? orderNo}) async {
    if (orderNo == null) {
      if (createdChefOrders != null) {
        globalOrder =
            createdChefOrders!.isNotEmpty ? createdChefOrders?.last : null;
      } else {
        globalOrder = null;
      }
    } else {
      globalOrder = await OrdersDao().queryAllRowsByIds(orderNo);
    }
    notifyListeners();
  }

  Future<Orders?> fetchSpecificOrder(String orderNo) async {
    if (createdChefOrders!.isNotEmpty) {
      final result = createdChefOrders!
          .where((Orders element) => element.invoiceNo == orderNo);
      if (result.isNotEmpty) {
        return result.first;
      }
    }
    return null;
  }

  Future<void> deleteUniquelineFromServer(ProductLine line, BuildContext context) async {
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();
    await _provider.post(
      '/POSOrder/deletePOSOrderstatus?id=${line.salesInvoiceLineId}&CompanyId=$companyId&OrderId=&OrderNo=${line.salesInvoiceId}&Status=',
      null,
    );
    await OrderLineDao().deleteRow(
        line.salesInvoiceId.toString(), line.salesInvoiceId.toString(),);

    notifyListeners();
  }

  void changed(String query) {
    filteredProducts = productsForChef
        .where((e) => e.productName
            .toString()
            .toLowerCase()
            .contains(query.toLowerCase()),)
        .toList();
    notifyListeners();
  }

  @override
  void disposeValues() {
    isOrderApiLoading = false;
    filteredProducts = [];

  }
}
