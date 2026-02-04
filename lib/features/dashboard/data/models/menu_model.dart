class MenuModel {
  MenuModel({this.title, this.icon, required this.route, required this.count});

  final String? title;
  final String? icon;
  late final String route;
  late int count;
}
