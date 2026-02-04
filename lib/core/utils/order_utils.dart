/// Utility functions for order status checks and validations
class OrderUtils {
  // Order status constants
  static const String ongoingStatus = "3";
  static const String completedStatus = "4";
  static const String cancelledStatus = "5";

  /// Check if an order is ongoing (only vflag = "3")
  static bool isOngoingOrder(String? vflag) {
    return vflag == ongoingStatus;
  }

  /// Check if an order is completed (vflag = "4")
  static bool isCompletedOrder(String? vflag) {
    return vflag == completedStatus;
  }

  /// Check if an order is cancelled (vflag = "5")
  static bool isCancelledOrder(String? vflag) {
    return vflag == cancelledStatus;
  }

  /// Check if an order should be shown in ongoing orders section
  /// (excludes completed and cancelled orders)
  static bool shouldShowInOngoingSection(String? vflag) {
    return vflag != completedStatus && vflag != cancelledStatus;
  }

  /// Check if an order is active (not completed and not cancelled)
  static bool isActiveOrder(String? vflag) {
    return vflag != completedStatus && vflag != cancelledStatus;
  }

  /// Check if an order can be edited/voided
  static bool canModifyOrder(String? vflag) {
    return vflag != completedStatus && vflag != cancelledStatus;
  }
}
