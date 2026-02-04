import 'package:flutter/material.dart';

class DynamicPaymentModel {

  DynamicPaymentModel({
    required this.bankId,
    required this.bankName,
    required this.shortName,
    this.amount = "0.0",
    this.cardNumber = "",
    required this.amountController,
    required this.cardNumberController,
  });
  final int bankId;
  final String bankName;
  final String shortName;
  String amount;
  String cardNumber;
  TextEditingController amountController;
  TextEditingController cardNumberController;
}
