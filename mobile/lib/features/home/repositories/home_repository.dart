import '../models/home_dashboard.dart';

abstract class HomeRepository {
  Future<HomeDashboard> fetchDashboard();
}
