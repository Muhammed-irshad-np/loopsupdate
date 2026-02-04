import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class ProductLoader extends StatelessWidget {

  const ProductLoader({
    super.key,
    this.isOrder = true,
  });
  final bool isOrder;

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      color: themeProvider.shadowColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SpinKitDualRing(
              color: themeProvider.secondaryHeaderColor,
              size: 50.0,
            ),
            const SizedBox(height: 20),
            Text(
              isOrder
                  ? context.watch<ProductsProvider>().loaderMessageOnOrderScreen
                  : "Processing",
              style: kfDisplayTitleSB.copyWith(
                color: themeProvider.secondaryHeaderColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
