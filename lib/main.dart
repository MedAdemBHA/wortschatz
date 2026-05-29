import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'app.dart';
import 'core/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final router = buildRouter();

  HomeWidget.widgetClicked.listen((uri) {
    if (uri == null) return;
    switch (uri.host) {
      case 'review':
        router.go('/review');
        break;
      case 'stats':
        router.go('/stats');
        break;
      case 'add':
        router.go('/decks');
        break;
    }
  });

  runApp(ProviderScope(child: WortschatzApp(router: router)));
}
