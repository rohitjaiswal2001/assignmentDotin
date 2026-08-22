import 'package:flutter/material.dart';

import '../../features/biomarker/presentation/pages/biomarker_detail_page.dart';
import '../../features/phenotype/presentation/pages/phenotype_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'page_transitions.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String phenotype = '/phenotype';
  static const String biomarker = '/biomarker';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return FadeThroughRoute<void>(
          page: const SplashPage(),
          settings: settings,
        );

      case AppRoutes.phenotype:
        return FadeThroughRoute<void>(
          page: const PhenotypePage(),
          settings: settings,
        );

      case AppRoutes.biomarker:
        final id = settings.arguments as String? ?? 'mentzer';
        return FadeThroughRoute<void>(
          page: BiomarkerDetailPage(biomarkerId: id),
          settings: settings,
        );

      default:
        return FadeThroughRoute<void>(
          page: const _UnknownRoutePage(),
          settings: settings,
        );
    }
  }
}

class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('This screen is not built yet.')),
    );
  }
}
