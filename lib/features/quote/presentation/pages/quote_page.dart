import 'package:f2cflutter/shared/widgets/app_bars/search_appbar.dart';
import 'package:f2cflutter/shared/widgets/misc/countinfo_widget.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/quote/quote.dart' show Quote, quoteFromJson, quotecard;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

class QuotePage extends StatefulWidget {
  const QuotePage({super.key});

  @override
  State<QuotePage> createState() => _QuotePageState();
}

class _QuotePageState extends State<QuotePage> {

  final ApiService _apiProvider = ApiService();

  TextEditingController searchControlller = TextEditingController();

  bool isLoading = true;
  int page = 0;
  List<Quote> quote = [];
  dynamic invoiceCreated = 0;
  dynamic invoicePending = 0;

  Future<void> getQuotes(
    BuildContext context,
  ) async {
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();
    final Response res = (await _apiProvider.get(
      '/General/GetByQuotelist?CompanyID=$companyId&rowsofpage=10&pagenumber=${page + 1}&from=02-02-2020&to=02-02-2024',
    )) as Response;
    final List<Quote> result = quoteFromJson(res.body);
    final double created = result
        .map((item) => int.parse(item.modifiedHistory as String))
        .fold(0, (prev, amount) => prev + amount);
    final double pending = result
        .map((item) =>
            int.parse(item.modifiedHistory as String) - int.parse(item.netAmount ?? "0"),)
        .fold(0, (prev, amount) => prev + amount);
    if (res.statusCode == 200) {
      setState(() {
        isLoading = false;
        invoiceCreated = created;
        invoicePending = pending;
        quote = result;
      });
      return;
    }
    if (!context.mounted) return;
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),
      );
  }

  @override
  void initState() {
    getQuotes(context);
    super.initState();
  }

  @override
  void dispose() {
    searchControlller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {

        },
        backgroundColor: themeProvider.primaryColor,
        child: const Icon(Icons.add),
      ),
      appBar: kSearchAppbar(
        title: 'loopsQuote',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
            child: Row(
              children: [
                Expanded(
                  child: kTextInputField(
                    controller: searchControlller,
                    keyboard: TextInputType.name,
                    title: 'Search for Customer name, Quote No.',
                    titleStyle: kBodyTitleR.copyWith(color: kGrey),
                    fillColor: kWhite,
                  ),
                ),
                IconButton(
                    onPressed: () => {},
                    icon: SvgPicture.asset('assets/svg/widgets/filter.svg'),),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Expanded(
                  child: kCountWidget(
                    scale: 0.6,
                    count: invoiceCreated,
                    title: 'Invoice Created',
                    icon: 'assets/svg/widgets/addnew.svg',
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: kCountWidget(
                    scale: 0.6,
                    count: invoicePending,
                    primary: kSecondaryColor,
                    primaryLight: kSecondaryColorLight,
                    icon: 'assets/svg/widgets/pendingdoc.svg',
                    title: 'Invoice Pending',
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            crossFadeState: isLoading
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 100),
            firstChild: const Center(child: CircularProgressIndicator()),
            secondChild: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: quote.length,
              shrinkWrap: true,
              itemBuilder: (context, index) => quotecard(quote[index]),
            ),
          ),
        ],
      ),
    );
  }
}
