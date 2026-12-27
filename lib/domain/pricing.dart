enum RouteType { campusToTown, insideCampus, lusakaToCampus }
enum ParcelSize { small, large, extraLarge }

class Pricing {
  static double fee(RouteType route, ParcelSize size) {
    switch (route) {
      case RouteType.campusToTown:
        return size == ParcelSize.small ? 35 : size == ParcelSize.large ? 50 : -1;
      case RouteType.insideCampus:
        return 15;
      case RouteType.lusakaToCampus:
        return size == ParcelSize.small ? 60 : size == ParcelSize.large ? 90 : -1;
    }
  }
  static String label(double fee) => fee < 0 ? 'Quote by Kelvin - call 0772662225' : 'K${fee.toStringAsFixed(0)}';
}
