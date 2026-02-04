import 'package:f2cflutter/shared/widgets/buttons/iconsvg_button.dart';
import 'package:f2cflutter/shared/widgets/misc/title_text.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/utils/launch_utils.dart';
import 'package:f2cflutter/core/extensions/string_extension.dart';
import 'package:f2cflutter/features/invoice/invoice.dart' show Invoice;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

Widget invoicecard(Invoice invoice) {
  String Function(dynamic) outputDate;
  outputDate = (date) => DateFormat('d MMMM yyyy, hh:mm a')
      .format(DateTime.parse(date as String).toUtc().toLocal());
  bool isVisible = false;
  final String currency = invoice.currency ?? '';
  final List<String>? contact = invoice.costCenter1Id?.split('/') as List<String>?;

  return StatefulBuilder(builder: (context, setState) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    void toggleOverlay() {
      setState(() {
        isVisible = !isVisible;
      });
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 0),
      margin: const EdgeInsets.only(left: 10, right: 10, bottom: 5),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2,),
                      decoration: BoxDecoration(
                        color: themeProvider.primaryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        '${invoice.id}',
                        style: kBodyTitleSB.copyWith(color: kWhite),
                      ),
                    ),
                    Text(
                      '${invoice.salesPersonName}'.capitalizeAll,
                      maxLines: 2,
                      style: kSubHeadingM,
                    ),
                    kTitle(
                      title: 'Contact Person',
                      subtitle: '${invoice.costCenter3Id}',
                    ),
                    kTitle(
                      title: 'Collection Status',
                      bottom: Container(
                        clipBehavior: Clip.none,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            width: 100,
                            color: themeProvider.primaryColorLight,
                            child: Text(
                              '$currency ${invoice.modifiedHistory ?? 0}',
                              style: kSmallTitleR.copyWith(
                                  color: themeProvider.primaryColor,),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            width: 100,
                            color: kSecondaryColorLight,
                            child: Text(
                              '$currency ${invoice.modifiedHistoryId ?? invoice.netAmount}',
                              style:
                                  kSmallTitleR.copyWith(color: kSecondaryColor),
                            ),
                          ),
                        ],),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  kTitle(
                    title: 'Amount',
                    subtitle: '$currency ${invoice.amount}',
                    position: 'end',
                    subtitleStyle: kBodyTitleM,
                  ),
                  kTitle(
                    title: 'Tax Amount',
                    subtitle: '$currency ${invoice.taxAmount}',
                    position: 'end',
                    subtitleStyle: kBodyTitleM,
                  ),
                  kTitle(
                    title: 'Net Amount',
                    subtitle: '$currency ${invoice.netAmount}',
                    position: 'end',
                    subtitleStyle: kBodyTitleM,
                  ),
                ],
              ),
            ],
          ),
          const Divider(
            height: 0,
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Created on ${outputDate("${invoice.postedDate}")}',
                      style: kSmallerTitleR.copyWith(color: kGrey),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Tooltip(
                        message: contact![2],
                        child: kIconButton(
                            icon: 'assets/svg/widgets/envelope.svg',
                            onPressed: () => launchUrlFunc(
                                'mailto:${contact[2]}?subject=${invoice.invoiceNo}',),),
                      ),
                      Tooltip(
                        message: contact[1],
                        child: kIconButton(
                          icon: 'assets/svg/widgets/call-outgoing.svg',
                          onPressed: () => launchUrlFunc('tel:${contact[1]}'),
                        ),
                      ),
                      kIconButton(
                        onPressed: () => WidgetsBinding.instance
                            .addPostFrameCallback((_) => toggleOverlay()),
                        icon: 'assets/svg/widgets/more-vertical.svg',
                      ),
                    ],
                  ),
                ],
              ),
              Visibility(
                visible: isVisible,
                child: Positioned(
                  bottom: 5,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                    decoration: const BoxDecoration(
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(40),
                          right: Radius.circular(40),
                        ),
                        color: kSecondaryColor,),
                    child: Wrap(
                      spacing: 10,
                      children: [
                        kIconButton(
                          icon: 'assets/svg/widgets/edit.svg',
                          onPressed: () => debugPrint('Edit'),
                        ),
                        kIconButton(
                          icon: 'assets/svg/widgets/print.svg',
                          onPressed: () => debugPrint('Print'),
                        ),
                        kIconButton(
                          icon: 'assets/svg/widgets/collect.svg',
                          onPressed: () => debugPrint('Collect'),
                        ),
                        kIconButton(
                          icon: 'assets/svg/widgets/close.svg',
                          onPressed: () => toggleOverlay(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  },);
}
