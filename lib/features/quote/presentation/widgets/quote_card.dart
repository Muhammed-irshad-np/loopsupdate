import 'dart:developer';

import 'package:f2cflutter/shared/widgets/buttons/iconsvg_button.dart';
import 'package:f2cflutter/shared/widgets/misc/title_text.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/utils/launch_utils.dart';
import 'package:f2cflutter/core/extensions/string_extension.dart';
import 'package:f2cflutter/features/quote/quote.dart' show Quote;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

Widget quotecard(Quote quote) {
  String Function(dynamic) outputDate;
  outputDate = (date) => DateFormat('d MMMM yyyy, hh:mm a')
      .format(DateTime.parse(date as String).toUtc().toLocal());
  bool isVisible = false;
  final String currency = (quote.currency as String?) ?? '';
  final List<String>? contact = quote.costCenter1Id?.split('/');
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
                        '${quote.quoteNo}',
                        style: kBodyTitleSB.copyWith(color: kWhite),
                      ),
                    ),
                    Text(
                      '${quote.salesPersonName}'.capitalizeAll,
                      maxLines: 2,
                      style: kSubHeadingM,
                    ),
                    kTitle(
                      title: 'Contact Person',
                      subtitle: '${quote.costCenter3Id}',
                    ),
                    kTitle(
                      title: 'Invoice Status',
                      bottom: Container(
                        width: 160,
                        clipBehavior: Clip.antiAlias,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          color: kGreyLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            width: 80,
                            color: themeProvider.primaryColorLight,
                            child: Text(
                              '$currency ${quote.modifiedHistory}',
                              style: kSmallTitleR.copyWith(
                                  color: themeProvider.primaryColor,),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            width: 80,
                            color: kSecondaryColorLight,
                            child: Text(
                              '${quote.unPostedUserId} Rows',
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
                    subtitle: '$currency ${quote.amount}',
                    position: 'end',
                    subtitleStyle: kBodyTitleM,
                  ),
                  kTitle(
                    title: 'Tax Amount',
                    subtitle: '$currency ${quote.taxAmount}',
                    position: 'end',
                    subtitleStyle: kBodyTitleM,
                  ),
                  kTitle(
                    title: 'Net Amount',
                    subtitle: '$currency ${quote.netAmount}',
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
                      'Created on ${outputDate("${quote.postedDate}")}',
                      style: kSmallerTitleR.copyWith(color: kGrey),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (contact != null && contact.length > 2)
                        Tooltip(
                          message: contact[2],
                          child: kIconButton(
                            icon: 'assets/svg/widgets/envelope.svg',
                            onPressed: () => launchUrlFunc(
                                'mailto:${contact[2]}?subject=${quote.quoteNo}',),
                          ),
                        ),
                      if (contact != null && contact.length > 1)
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
                          onPressed: () => log('Edit'),
                        ),
                        kIconButton(
                          icon: 'assets/svg/widgets/eye.svg',
                          onPressed: () => log('View'),
                        ),
                        kIconButton(
                          icon: 'assets/svg/widgets/invoice.svg',
                          onPressed: () => log('Invoice'),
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
