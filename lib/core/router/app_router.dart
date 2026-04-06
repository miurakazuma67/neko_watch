import 'package:flutter/material.dart';
import '../../features/neko_watch/presentation/screens/model_setup_screen.dart';
import '../../features/neko_watch/presentation/screens/camera_screen.dart';
import '../../features/neko_watch/presentation/screens/result_screen.dart';
import '../../features/neko_watch/presentation/screens/history_screen.dart';
import '../../features/neko_watch/presentation/screens/history_detail_screen.dart';
import '../../features/neko_watch/presentation/screens/model_management_screen.dart';

class AppRouter {
  static const String modelSetup = '/model_setup';
  static const String camera = '/';
  static const String result = '/result';
  static const String history = '/history';
  static const String historyDetail = '/history/detail';
  static const String modelManagement = '/settings/model';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case modelSetup:
        return MaterialPageRoute(builder: (_) => const ModelSetupScreen());
      case camera:
        return MaterialPageRoute(builder: (_) => const CameraScreen());
      case result:
        return MaterialPageRoute(builder: (_) => const ResultScreen());
      case history:
        return MaterialPageRoute(builder: (_) => const HistoryScreen());
      case historyDetail:
        final id = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => HistoryDetailScreen(historyId: id),
        );
      case modelManagement:
        return MaterialPageRoute(
          builder: (_) => const ModelManagementScreen(),
        );
      default:
        return MaterialPageRoute(builder: (_) => const CameraScreen());
    }
  }
}
