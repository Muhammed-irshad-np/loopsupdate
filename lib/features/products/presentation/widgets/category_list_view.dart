import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/products/data/models/category_model.dart' show Categories, SubCategories;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sticky_headers/sticky_headers.dart';

class CategoriesListView extends StatelessWidget {

  const CategoriesListView({
    super.key,
    required this.onCategoryTap,
    required this.categoryCardBuilder,
  });
  final void Function(Categories category) onCategoryTap;
  final Widget Function(Categories category) categoryCardBuilder;

  @override
  Widget build(BuildContext context) {
    final productsProvider =
        Provider.of<ProductsProvider>(context, listen: false);

    return Container(
      height: 97.sh,
      padding: EdgeInsets.only(left: 24.sw, top: 16.sh, bottom: 17.sh),
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: productsProvider.categories.length,
        itemBuilder: (BuildContext context, int index) {
          return GestureDetector(
            onTap: () => onCategoryTap(productsProvider.categories[index]),
            child: categoryCardBuilder(productsProvider.categories[index]),
          );
        },
      ),
    );
  }
}

class SubCategoryTabSection extends StatelessWidget {

  const SubCategoryTabSection({
    super.key,
    required this.showOrderSection,
    required this.tabController,
    required this.subCategories,
    required this.onTabTap,
    required this.tabPagesBuilder,
  });
  final bool showOrderSection;
  final TabController? tabController;
  final List<SubCategories> subCategories;
  final void Function(int index) onTabTap;
  final Widget Function() tabPagesBuilder;

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return Container(
      color: themeProvider.shadowColor,
      padding: EdgeInsets.only(
        left: 24.sw,
        right: showOrderSection ? 24.sw : 0,
        top: 24.sw,
      ),
      child: DefaultTabController(
        length: subCategories.length,
        initialIndex: 0,
        child: StickyHeader(
          header: Container(
            color: themeProvider.primaryColor,
            child: TabBar(
              padding: EdgeInsets.all(4.sw),
              controller: tabController,
              isScrollable: true,
              unselectedLabelColor: themeProvider.scaffoldBackgroundColor,
              unselectedLabelStyle: kfDisplayTitleSB.copyWith(
                color: themeProvider.scaffoldBackgroundColor,
              ),
              labelStyle: kfDisplayTitleSB.copyWith(
                color: themeProvider.primaryColor,
              ),
              labelColor: themeProvider.primaryColor,
              indicatorSize: TabBarIndicatorSize.label,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  begin: const FractionalOffset(0, 0),
                  end: const FractionalOffset(3, 0),
                  colors: [
                    themeProvider.secondaryHeaderColor,
                    themeProvider.primaryColorLight,
                  ],
                ),
              ),
              labelPadding: EdgeInsets.zero,
              tabs: subCategories
                  .map(
                    (subCategory) => SubCategoryTabItem(
                      categoryName: subCategory.subCategoryName ?? '',
                      orderCount: 0,
                    ),
                  )
                  .toList(),
              onTap: onTabTap,
            ),
          ),
          content: Container(
            height: MediaQuery.of(context).size.height - 150,
            color: themeProvider.shadowColor,
            child: Padding(
              padding: EdgeInsets.only(top: 16.sw),
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                controller: tabController,
                children: subCategories.map((data) {
                  return tabPagesBuilder();
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SubCategoryTabItem extends StatelessWidget {

  const SubCategoryTabItem({
    super.key,
    required this.categoryName,
    required this.orderCount,
  });
  final String? categoryName;
  final int orderCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.sw, vertical: 8.sh),
      child: Text(
        categoryName ?? '',
        style: kfBodyTitleM,
      ),
    );
  }
}
