import 'package:f2cflutter/shared/widgets/app_bars/search_appbar.dart';
import 'package:f2cflutter/shared/widgets/misc/countinfo_widget.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/invoice/invoice.dart' show Invoice, invoiceFromJson;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:f2cflutter/features/invoice/invoice.dart' show invoicecard;
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {

  final ApiService _apiProvider = ApiService();

  TextEditingController searchControlller = TextEditingController();

  bool isLoading = true;
  int page = 0;
  List<Invoice> invoice = [];
  dynamic invoiceCollected = 0;
  dynamic invoicePending = 0;

  Future<void> getInvoices(
    BuildContext context,
  ) async {
    if (!context.mounted) return;
    final currentContext = context;
    final String companyId = Provider.of<UserProvider>(currentContext, listen: false)
        .userData
        .companyid
        .toString();
    final Response res = (await _apiProvider.get(
      '/General/GetBySalesInvoicelist?CompanyID=$companyId&rowsofpage=10&pagenumber=${page + 1}&from=02-02-2020&to=02-02-2024',
    )) as Response;
    if (!context.mounted) return;
    final List<Invoice> result = invoiceFromJson(res.body);
    final double collected = result
        .map((item) => double.parse((item.modifiedHistory as String?) ?? "0"))
        .fold(0, (prev, amount) => prev + amount);
    final double pending = result
        .map((item) => double.parse((item.modifiedHistoryId as String?) ?? "0"))
        .fold(0, (prev, amount) => prev + amount);
    if (res.statusCode == 200) {
      setState(() {
        isLoading = false;
        invoiceCollected = collected;
        invoicePending = pending;
        invoice = result;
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
    getInvoices(context);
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
          Navigator.pushNamed(
            context,
            'InvoiceCreate',
          );
        },
        backgroundColor: themeProvider.primaryColor,
        child: const Icon(Icons.add),
      ),
      appBar: kSearchAppbar(
        title: 'loopsInvoice',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: kTextInputField(
                        controller: searchControlller,
                        keyboard: TextInputType.name,
                        title: 'Search for Customer name, Invoice No.',
                        titleStyle: kBodyTitleR.copyWith(color: kGrey),
                        fillColor: kWhite,
                      ),
                    ),
                    IconButton(
                      onPressed: () => {},
                      icon: SvgPicture.asset('assets/svg/widgets/filter.svg'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  Expanded(
                    child: kCountWidget(
                      title: 'Collected',
                      count: invoiceCollected,
                      isDouble: true,
                      icon: 'assets/svg/widgets/returns.svg',
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: kCountWidget(
                      scale: 0.6,
                      isDouble: true,
                      count: invoicePending,
                      primary: kSecondaryColor,
                      primaryLight: kSecondaryColorLight,
                      icon: 'assets/svg/widgets/pending.svg',
                      title: 'Pending',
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
                itemCount: invoice.length,
                shrinkWrap: true,
                itemBuilder: (context, index) => invoicecard(invoice[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
