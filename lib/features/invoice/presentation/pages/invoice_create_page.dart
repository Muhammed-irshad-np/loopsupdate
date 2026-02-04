import 'package:f2cflutter/shared/widgets/app_bars/search_appbar.dart';
import 'package:f2cflutter/shared/widgets/buttons/iconsvg_button.dart';
import 'package:f2cflutter/shared/widgets/buttons/solidicon_button.dart';
import 'package:f2cflutter/shared/widgets/text_fields/formtextinput_field.dart';
import 'package:f2cflutter/shared/widgets/text_fields/highlighttextinput_field.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/invoice/invoice.dart' show invoiceBottomBar;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class InvoiceCreate extends StatefulWidget {
  const InvoiceCreate({super.key});

  @override
  State<InvoiceCreate> createState() => _InvoiceCreateState();
}

class _InvoiceCreateState extends State<InvoiceCreate> {

  bool isAdd = false;
  List<dynamic> items = [];

  Map<String, TextEditingController> form = {
    "invoice": TextEditingController(),
    "date": TextEditingController(),
    "name": TextEditingController(),
  };
  void toggleAdd() {
    setState(() {
      isAdd = !isAdd;
    });
  }

  TextEditingController contact = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Scaffold(
      appBar: kSearchAppbar(title: 'Create Invoice'),
      bottomNavigationBar: Visibility(
          visible: items.isNotEmpty, child: invoiceBottomBar(context),),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              color: kWhite,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: kHighlightTextInutField(
                          controller: form["invoice"]!,
                          placeholder: ' INVOICE NO.',
                          prefixText: Text(
                            '# ',
                            style: kHeadTitleB.copyWith(
                                color: themeProvider.primaryColor,),
                          ),
                        ),
                      ),
                      Expanded(
                        child: kHighlightTextInutField(
                          controller: form["date"]!,
                          enabled: false,
                          placeholder: ' INVOICE DATE',
                          prefixIcon: SvgPicture.asset(
                            'assets/svg/widgets/calendar.svg',
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: kFormTextInputField(
                          isRequired: true,
                          controller: contact,
                          title: 'Customer Name',
                          placeholder: 'Select Customer',
                        ),
                      ),
                      Expanded(
                        child: kFormTextInputField(
                          isRequired: true,
                          controller: contact,
                          title: 'Contact Person',
                          placeholder: 'Enter Contact Person',
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: kFormTextInputField(
                          isRequired: true,
                          controller: contact,
                          title: 'Mobile',
                          placeholder: 'Enter Mobile Number',
                        ),
                      ),
                      Expanded(
                        child: kFormTextInputField(
                          isRequired: true,
                          controller: contact,
                          title: 'Email',
                          placeholder: 'Enter Customer Email',
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    indent: 10,
                    endIndent: 10,
                    color: kGrey,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: kHighlightTextInutField(
                          controller: form["name"]!,
                          placeholder: 'QUOTE NO.',
                        ),
                      ),
                      Expanded(
                        child: kHighlightTextInutField(
                          controller: form["name"]!,
                          enabled: false,
                          placeholder: ' QUOTE DATE',
                          prefixIcon: SvgPicture.asset(
                            'assets/svg/widgets/calendar.svg',
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: kFormTextInputField(
                          controller: contact,
                          title: 'Notes',
                        ),
                      ),
                      Expanded(
                        child: kFormTextInputField(
                          controller: contact,
                          title: 'Tax Registration Number',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: kSolidIconButton(
                icon: SvgPicture.asset('assets/svg/widgets/plus-square.svg'),
                onPress: () => toggleAdd(),
                title: 'Add Services and Products',
                backgroundColor: themeProvider.primaryColor,
                titleStyle: kBodyTitleSB.copyWith(color: kWhite),
              ),
            ),
            Visibility(
              visible: isAdd,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 228, 228, 228)
                          .withValues(alpha: 0.8),
                      spreadRadius: 1,
                      blurRadius: 12,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                  color: kWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: kFormTextInputField(
                            isRequired: true,
                            controller: contact,
                            title: 'Service and Products',
                            placeholder: 'Select Product',
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: kFormTextInputField(
                            isRequired: true,
                            controller: contact,
                            title: 'Quantity',
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: kFormTextInputField(
                            controller: contact,
                            title: 'Tax Exempt',
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: kFormTextInputField(
                            controller: contact,
                            title: 'Tax Category',
                            placeholder: 'Select Product',
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: kFormTextInputField(
                            controller: contact,
                            title: 'Taxable',
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: kFormTextInputField(
                            controller: contact,
                            title: 'Tax Amount',
                          ),
                        ),
                      ],
                    ),
                    kFormTextInputField(
                      controller: contact,
                      title: 'Net Amount',
                    ),
                    const Divider(
                      indent: 10,
                      endIndent: 10,
                      color: kGrey,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        kIconButton(
                          icon: 'assets/svg/widgets/refresh-cw.svg',
                          iconSize: 40,
                        ),
                        kIconButton(
                            icon: 'assets/svg/widgets/circle.svg', iconSize: 40,),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
