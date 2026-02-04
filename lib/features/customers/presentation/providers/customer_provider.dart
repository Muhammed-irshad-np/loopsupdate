
import 'dart:convert';

import 'package:f2cflutter/features/customers/customers.dart' show Customer, customerFromJson;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';

class CustomerProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  Customer customer = Customer();
  List<Customer> customers = [];
  Customer? selectedCustomer;
  bool isLoading = false;

  Future<Response> fetchCustomers(BuildContext context,
      {bool isInitial = false, Orders? orderData, bool isEdit = false,}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final String companyId = uProvider.userData.companyid.toString();
    final String userId = uProvider.userData.userId.toString();
    final String token = uProvider.userData.token.toString();
    final Response res = await _provider.post(
      '/CustomerAPI/GetCustomerList',
      jsonEncode({
        "compid": companyId,
        "pageNumber": 1,
        "rowsPerPage": 80000,
        "startDate": null,
        "endDate": null,
        "filterValue": "",
        "flag": 0,
      }),
      headers: {
        'accept': '*/*',
        'Authorization': 'Bearer $token',
        'userid': userId.toString(),
        'Content-Type': 'application/json',
      },
    ) as Response;
    if (res.statusCode == 200) {
      customers = customerFromJson(res.body);
      customers.insert(
          0, Customer(customerId: "00", customerName: "+ Add Customer"),);

      if (isInitial) {
        setCustomer(customers[0]);
      } else if (orderData != null) {
        Customer? matchedCustomer;
        matchedCustomer = customers.firstWhere(
            (Customer element) =>
                element.customerName == orderData.customerName,
            orElse: () => Customer(customerId: "null"),);
        if (matchedCustomer.customerId != "null") {
          setCustomer(matchedCustomer);
        } else {
          setCustomer(customers[0]);
        }
      } else if (isEdit == true) {
        final Customer matchedCustomer = customers.firstWhere(
            (customer) => customer.customerId == selectedCustomer!.customerId,);
        setCustomer(matchedCustomer);
      } else {
        setCustomer(customers.last);
      }
      notifyListeners();
      return res;
    } else {
      customers.clear();
      customers.insert(
          0, Customer(customerId: "00", customerName: "+ Add Customer"),);
      notifyListeners();
      return res;
    }
  }

  Customer searchCustomer(String val) {
    final Customer selectedCustomer =
        customers.firstWhere((Customer element) => element.customerName == val);
    return selectedCustomer;
  }

  void setCustomer(Customer customer) {
    selectedCustomer = customer;
    notifyListeners();
  }

  void changeLoader(bool status) {
    isLoading = status;
    notifyListeners();
  }

  Future<void> addCustomer(BuildContext context,
      {required String name,
      String? mobile,
      String? email,
      bool isEdit = false,}) async {
    final currentContext = context;
    final contextForFetch = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false).userData;
    try {
      changeLoader(true);
      final Customer customer = Customer(
          companyId: uProvider.companyid.toString(),

          isActive: true,
          isDocAvailable: true,
          isPublic: true,
          address1: "",
          address2: "",
          customerName: name,
          mobileNo: mobile,
          emailId: email,
          currencyId: 0,
          message: "",
          createdBy: uProvider.userId,
          createdOn: DateTime.now().toIso8601String(),
          totalRecords: 0,
          taxRegistrationNo: "",
          postalCode: "",

          state: "",
          countryID: "2",
          customerId:
              isEdit == true ? selectedCustomer!.customerId.toString() : "0",);

      final Response res = await _provider.post(
        '/CustomerAPI/SaveCustomer',
        jsonEncode(customer.toJson()),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer ${uProvider.token}',
          'userid': uProvider.userId.toString(),
          'Content-Type': 'application/json',
        },
      ) as Response;
      if (res.statusCode == 200) {
        if (!contextForFetch.mounted) return;
        await fetchCustomers(contextForFetch,
            isEdit: isEdit, isInitial: !isEdit ? true : false,);
        changeLoader(false);

        NavigationService().pop();
      } else {
        changeLoader(false);
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try Again',
          duration: const Duration(seconds: 2),);
      }
    } catch (e) {
      changeLoader(false);
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Try Again',
        duration: const Duration(seconds: 2),);
    }
  }

  @override
  void disposeValues() {}
}
