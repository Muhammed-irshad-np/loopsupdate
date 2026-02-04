
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TableDetailsWidget extends StatefulWidget {
  const TableDetailsWidget({super.key, this.id, this.index});
  final int? id;
  final int? index;
  @override
  State<TableDetailsWidget> createState() => _TableDetailsWidgetState();
}

class _TableDetailsWidgetState extends State<TableDetailsWidget> {
  bool _isSelected = false;
  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: () {
            setState(() {
              _isSelected = !_isSelected;
            });
          },
          child: Container(
            height: 92,
            width: 133,
            color: _isSelected
                ? themeProvider.scaffoldBackgroundColor.withValues(alpha: .3)
                : themeProvider.scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(),

            ),
          ),
        ),);
  }
}

class RadioItem extends StatelessWidget {
  const RadioItem({super.key, this.onTap, this.isSelected = false});
  final void Function()? onTap;
  final bool? isSelected;
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 16,
          width: 16,
          decoration: BoxDecoration(
              border: Border.all(color: themeProvider.secondaryHeaderColor),

              borderRadius: const BorderRadius.all(Radius.circular(5)),),
          child: isSelected!
              ? Center(
                  child: Icon(
                  Icons.remove,
                  size: 12,
                  color: themeProvider.secondaryHeaderColor,
                ),)
              : null,
        ),);
  }
}

