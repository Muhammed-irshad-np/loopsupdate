import 'dart:developer';

import 'package:f2cflutter/features/notifications/data/datasources/notification_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';

import 'package:f2cflutter/features/notifications/data/models/notification_model.dart';
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NotificationProvider extends DisposableProvider {
  final ApiService _provider = ApiService();
  List<Notifications> notifications = [];
  List<Notifications> dbNotifications = [];
  String? lastID;
  List<String> notificationMessages = [];
  FlutterTts ftts = FlutterTts();
  String? oldId;
  Future<void> addNotificationMessages(Notifications notification, UserProvider userProvider,
      {String? message,}) async {
    if (notification.userId ==
        userProvider
            .userData
            .userId
            .toString()) {
      final msg = message;
      notificationMessages.add(msg!);

      (FlutterRingtonePlayer as dynamic).playNotification();

      (FlutterRingtonePlayer as dynamic).play(fromAsset: "assets/tones/Notification.mp3");

      notifyListeners();
    }
  }

  Future<void> deleteOrdersAndLinesAndAddOns(
      String lineId,) async {
    await OrdersDao().deleteSingleOrder(lineId);
  }

  Future<void> deleteAndFetchAndRefreshOrders(
      Notifications notification, OrdersProvider ordersProvider, PaymentProvider paymentProvider, BuildContext context,
      {bool fetchAndStoreRequired = false,}) async {
    await deleteOrdersAndLinesAndAddOns(notification.lineId!);
    if (fetchAndStoreRequired) {
      if (!context.mounted) return;
      await ordersProvider.fetchAndStoreSingleOrderData(context, notification.lineId!);
    }
    await ordersProvider.fetchUpdatedOrders();
    await paymentProvider.refreshOrders();
  }

  Future<List<Notifications>> fetchNotificationsFromServer(
      BuildContext context,) async {
    try {
      final currentContext = context;
      final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
      final orderProvider = Provider.of<OrdersProvider>(currentContext, listen: false);
      final productProvider =
          Provider.of<ProductsProvider>(currentContext, listen: false);
      final paymentProvider = Provider.of<PaymentProvider>(currentContext, listen: false);
      final kotProvider = Provider.of<KotProvider>(currentContext, listen: false);
      dbNotifications = await NotificationDao().querySelect();

      if (dbNotifications.isNotEmpty) {
        lastID = dbNotifications.first.id!;
      }
      final String companyId = uProvider.userData.companyid.toString();
      final String userid = uProvider.userData.userId.toString();
      final String token = uProvider.userData.token.toString();

      final Response response = await _provider.get(
        '/UserAPI/GetNotification?CompanyId=$companyId&id=$lastID',
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
          'userid': userid,
        },
      ) as Response;

      if (response.statusCode == 200) {
        notifications = (json.decode(response.body) as List<dynamic>)
            .map((x) => Notifications.fromJson(x as Map<String, dynamic>))
            .toList();

        if (notifications.isNotEmpty) {
          notifyListeners();

          oldId = lastID;
          await NotificationDao().insert(notifications.first);

          for (int i = 0; i < notifications.length; i++) {
            debugPrint(
                "NOTIF: Processing [$i] - id: ${notifications[i].id}, type: ${notifications[i].type}, field: ${notifications[i].field}, value: ${notifications[i].value}, message: ${notifications[i].message}",);

            if (notifications[i].field!.isEmpty &&
                notifications[i].vflag == "200") {
              log("NOTIF DEBUG: POS Notification detected (vflag=200). Fetching details for order: ${notifications[i].lineId}");
              if (!currentContext.mounted) continue;
              await deleteAndFetchAndRefreshOrders(notifications[i], orderProvider, paymentProvider, currentContext,
                  fetchAndStoreRequired: true,);
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} updated",);
            } else if (notifications[i].field!.isEmpty) {
              log("NOTIF DEBUG: General Notification detected. Deleting/Refreshing order: ${notifications[i].lineId}");
              if (!currentContext.mounted) continue;
              await deleteAndFetchAndRefreshOrders(notifications[i], orderProvider, paymentProvider, currentContext);
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} updated",);
            } else {
              log("NOTIF DEBUG: Field is NOT empty: ${notifications[i].field}. Updating order status.");
              addNotificationMessages(notifications[i], uProvider,
                  message:
                      "Order: ${notifications[i].lineId} - ${notifications[i].field} updated",);
            }

            if (notifications[i].field == "vflag" &&
                notifications[i].type == "Prepared" &&
                notifications[i].value == "1") {
              await OrdersDao().updateStatus(notifications[i].lineId!, "1");
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} is Prepared",);
              await orderProvider.fetchUpdatedOrders();
              await paymentProvider.refreshOrders();
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Served" &&
                notifications[i].value == "2") {
              await OrdersDao().updateStatus(notifications[i].lineId!, "2");
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} is Served",);
              await orderProvider.fetchUpdatedOrders();
              await paymentProvider.refreshOrders();
              final List<Orders> ss = await OrdersDao().setGorder();
              if (ss.isNotEmpty) {
                uProvider.gorder = ss[0];
              }
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Completed" &&
                notifications[i].value == "3") {
              final List<Orders> currentGorder =
                  uProvider.gorder != null ? [uProvider.gorder!] : [];
              await OrdersDao().updateStatus(notifications[i].lineId!, "3");
              addNotificationMessages(notifications[i], uProvider,
                  message:
                      "Order: ${notifications[i].lineId} is being Completed",);
              await orderProvider.fetchUpdatedOrders();
              await paymentProvider.refreshOrders();
              if (currentGorder.isNotEmpty &&
                  currentGorder[0].invoiceNo == notifications[i].lineId) {
                uProvider.userupdate = 1;
                uProvider.changeIndex(0);
              }
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Paid" &&
                (notifications[i].value == "4" ||
                    notifications[i].value == "10")) {
              if (!currentContext.mounted) continue;
              await deleteAndFetchAndRefreshOrders(notifications[i], orderProvider, paymentProvider, currentContext);
              final List<Orders> ss = await OrdersDao().setGorder();
              if (ss.isNotEmpty) {
                uProvider.setGorder(passedOrder: ss[0]);
              }
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} is Paid",);
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Cancelled" &&
                notifications[i].value == "5") {
              if (!currentContext.mounted) continue;
              await deleteAndFetchAndRefreshOrders(notifications[i], orderProvider, paymentProvider, currentContext);
              final List<Orders> ss = await OrdersDao().setGorder();
              if (ss.isNotEmpty) {
                uProvider.gorder = ss[0];
              }
              addNotificationMessages(notifications[i], uProvider,
                  message: "Order: ${notifications[i].lineId} is Cancelled",);
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Preparing" &&
                notifications[i].value == "20") {
              await OrderLineDao()
                  .initialUpdateStatus("", "20", notifications[i].lineId!);
              await OrdersDao()
                  .updateStatuswithOrderlineId(notifications[i].lineId!, "0");
              await orderProvider.fetchUpdatedOrders();
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Prepared" &&
                notifications[i].value == "0") {
              await OrderLineDao()
                  .initialUpdateStatus("", "0", notifications[i].lineId!);
              await orderProvider.fetchUpdatedOrders();
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].field == "vflag" &&
                notifications[i].type == "Served" &&
                notifications[i].value == "1") {
              await OrderLineDao()
                  .initialUpdateStatus("", "1", notifications[i].lineId!);
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].field == "All" &&
                notifications[i].type == "Updated" &&
                notifications[i].value == "200") {
              final List<Orders> currentGorder =
                  uProvider.gorder != null ? [uProvider.gorder!] : [];
              if (!currentContext.mounted) continue;
              await deleteAndFetchAndRefreshOrders(notifications[i], orderProvider, paymentProvider, currentContext,
                  fetchAndStoreRequired: true,);
              final ss = await OrdersDao().setGorder();
              if (ss.isNotEmpty) {
                uProvider.setGorder(passedOrder: ss[0]);
              }
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              if (currentGorder.isNotEmpty &&
                  currentGorder[0].invoiceNo == notifications[i].lineId) {
                uProvider.userupdate = 1;
              }
            } else if (notifications[i].field == "All" &&
                notifications[i].type == "Updated" &&
                notifications[i].value == "300") {
              await deleteOrdersAndLinesAndAddOns(
                  notifications[i].lineId!,);
              if (!currentContext.mounted) continue;

              await orderProvider.fetchAndStoreOrderData(
                  currentContext, notifications[i].lineId!,
                  isChef: true,);
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].field == "All" &&
                notifications[i].type == "Added" &&
                notifications[i].value == "300") {
              await deleteOrdersAndLinesAndAddOns(
                  notifications[i].lineId!,);
              if (!currentContext.mounted) continue;
              await orderProvider.fetchAndStoreOrderData(
                  currentContext, notifications[i].lineId!,
                  isChef: true,);
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].value == "500") {
              await deleteOrdersAndLinesAndAddOns(
                  notifications[i].lineId!,);
              if (!currentContext.mounted) continue;

              await orderProvider.fetchAndStoreSplitData(
                  currentContext, notifications[i].lineId!,);

              await paymentProvider.refreshOrders();
            } else if (notifications[i].value == "600") {
              final splitorderNo = notifications[i].message?.split(',') ?? [];

              for (var j = 0; j < splitorderNo.length; j++) {
                await deleteOrdersAndLinesAndAddOns(splitorderNo[j]);
              }

              if (!currentContext.mounted) continue;
              await orderProvider.fetchAndStoreOrderData(
                  currentContext, notifications[i].lineId!,);
              if (!currentContext.mounted) continue;
              await kotProvider.fetchKOTFromDB(currentContext, 4);
              await paymentProvider.refreshOrders();
            } else if (notifications[i].value == "100") {
              if (!currentContext.mounted) continue;
              await orderProvider.fetchOrdersFromServer(
                  currentContext, notifications[i].lineId!,);
            } else if (notifications[i].value == "2000") {
              if (!currentContext.mounted) continue;
              await productProvider.fullSyncProductsFromServer(currentContext);
            }
          }

          if (!currentContext.mounted) return [];
          await kotProvider.fetchKOTFromDB(currentContext, 4);
          await paymentProvider.refreshOrders();
          await orderProvider.fetchUpdatedOrders();
          await productProvider.refreshProductsAndCategories();
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("NOTIF ERROR: ${e.toString()}");

      if (oldId != null) {
        final Notifications notification = Notifications(id: oldId);
        await NotificationDao().insert(notification);
      }
    }
    notifyListeners();
    return notifications;
  }

  @override
  void disposeValues() {}
}
