class KotTabs {
  KotTabs(
      {this.status,
      this.quantity = 0,
      this.isTapped = false,
      this.tabIndex = 0,});
  String? status;
  int tabIndex;
  int quantity;
  bool isTapped;
}
