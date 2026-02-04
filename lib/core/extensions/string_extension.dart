extension StringExtension on String {
  String get capitalise =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';
  String get upperCase => toUpperCase();
  String get capitalizeAll => toLowerCase()
      .replaceAll(RegExp(' +'), ' ')
      .split(" ")
      .map((str) => str.capitalise)
      .join(" ");
}
