import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class CheckboxData {

  CheckboxData({required this.title, this.isSelected = false});
  String title;
  bool isSelected;
}

class ThreeSegmentRow extends StatelessWidget {

  const ThreeSegmentRow({
    super.key,
    required this.title,
    required this.count,
    required this.rate,
  });
  final String title;
  final String count;
  final String rate;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.28,
          child: Text(
            title,
            style: kfBodyTitleM.copyWith(
              color: themeProvider.secondaryHeaderColor,
            ),
          ),
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.13,
          child: Text(
            count,
            style: kfBodyTitleM.copyWith(
              color: themeProvider.secondaryHeaderColor,
            ),
          ),
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.13,
          child: Text(
            rate,
            style: kfBodyTitleM.copyWith(
              color: themeProvider.secondaryHeaderColor,
            ),
          ),
        ),
      ],
    );
  }
}

class TwoSegmentRow extends StatelessWidget {

  const TwoSegmentRow({
    super.key,
    required this.title,
    required this.count,
  });
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.28,
          child: Text(
            title,
            style: kfBodyTitleM.copyWith(
              color: themeProvider.secondaryHeaderColor,
            ),
          ),
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.13,
          child: Text(
            count,
            style: kfBodyTitleM.copyWith(
              color: themeProvider.secondaryHeaderColor,
            ),
          ),
        ),
      ],
    );
  }
}

class TitleSegment extends StatelessWidget {

  const TitleSegment({
    super.key,
    required this.title,
  });
  final String title;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Text(
      title,
      style: kfBodyTitleM.copyWith(
        color: themeProvider.secondaryHeaderColor,
      ),
    );
  }
}

class ReportCheckbox extends StatelessWidget {

  const ReportCheckbox({
    super.key,
    required this.data,
    required this.onChanged,
  });
  final CheckboxData data;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Row(
      children: [
        Checkbox(
          value: data.isSelected,
          onChanged: onChanged,
          activeColor: themeProvider.secondaryHeaderColor,
          checkColor: themeProvider.primaryColor,
        ),
        Text(
          data.title,
          style: kfBodyTitleM.copyWith(
            color: themeProvider.secondaryHeaderColor,
          ),
        ),
      ],
    );
  }
}

class ReportLoader extends StatelessWidget {
  const ReportLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Center(
      child: SpinKitDualRing(
        color: themeProvider.secondaryHeaderColor,
        size: 50.0,
      ),
    );
  }
}
