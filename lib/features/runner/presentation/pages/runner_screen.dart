import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/features/kot/presentation/pages/kot_tab.dart' show KotTabsWidget;
import 'package:f2cflutter/features/kot/presentation/pages/kot_order_cards.dart' show KotOrdersWidget;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class RunnerScreen extends StatefulWidget {
  const RunnerScreen({super.key});

  @override
  State<RunnerScreen> createState() => _RunnerScreenState();
}

class _RunnerScreenState extends State<RunnerScreen>
    with TickerProviderStateMixin {
  TabController? tabController;
  late final Future<dynamic> kotFuture;
  int tabIndex = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);

    kotFuture = fetchKOTOrders() as Future<dynamic>;
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchKOTOrders() async {
    await context
        .read<KotProvider>()
        .fetchKOTifFirstTime(context, 2, fromRunner: true);
  }

  @override
  Widget build(BuildContext context) {
    final double itemHeight = (MediaQuery.of(context).size.height);
    final double itemWidth = MediaQuery.of(context).size.width / 2.7;
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      color: themeProvider.primaryColorDark,
      child: FutureBuilder(
          future: kotFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Consumer<KotProvider>(
                builder: (context, data, child) {
                  return DefaultTabController(
                    length: data.tabDetails.length,
                    initialIndex: 0,
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 28.sh, left: 28.sw),
                              child: Container(

                                height: 70.sh,
                                decoration: BoxDecoration(
                                  color: themeProvider.primaryColor,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: TabBar(
                                  padding: const EdgeInsets.all(2),
                                  controller: tabController,
                                  isScrollable: true,
                                  unselectedLabelColor:
                                      themeProvider.secondaryHeaderColor,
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
                                      ),),
                                  labelPadding: EdgeInsets.zero,
                                  tabs: data.tabDetails
                                      .map((x) => KotTabsWidget(
                                            kotTab: x,
                                          ),)
                                      .toList(),
                                  onTap: (index) async {
                                    setState(() {
                                      tabIndex = index;

                                      context
                                          .read<KotProvider>()
                                          .toggleRunnerTab(index);
                                    });
                                  },
                                ),
                              ),
                            ),
                            Container(
                                width: MediaQuery.of(context).size.width,
                                height: MediaQuery.of(context).size.height * .8,
                                color: themeProvider.primaryColorDark,
                                child: Padding(
                                    padding: EdgeInsets.only(
                                        top: 40.sh, left: 24.sw, bottom: 40.sh,),
                                    child: GridView.builder(
                                      controller: _scrollController,
                                      scrollDirection: Axis.vertical,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: tabIndex == 0
                                          ? data.served.length
                                          : tabIndex == 1
                                              ? data.completed.length
                                              : data.cancelled.length,
                                      itemBuilder: ((context, index) {
                                        return KotOrdersWidget(
                                          index: index,
                                          kotList: tabIndex == 0
                                              ? data.served
                                              : tabIndex == 1
                                                  ? data.completed
                                                  : data.cancelled,
                                          check: 2,
                                          parentScrollController:
                                              _scrollController,
                                        );
                                      }),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        childAspectRatio:
                                            (data.orders.length >= 3)
                                                ? itemWidth / itemHeight
                                                : itemWidth / itemHeight,
                                      ),
                                    ),),),
                          ],),
                    ),
                  );
                },
              );
            } else {
              return SpinKitDualRing(
                color: themeProvider.secondaryHeaderColor,
                size: 50.0,
              );
            }
          },),
    );
  }
}
