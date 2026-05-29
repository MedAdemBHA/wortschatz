import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static final HomeWidgetService instance = HomeWidgetService._();
  HomeWidgetService._();

  static const _androidProviderName = 'WortschatzWidgetProvider';
  static const _appGroupId = 'group.com.example.wortschatz';

  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      _configured = true;
    } catch (_) {}
  }

  Future<void> update({required int streak, required int due}) async {
    try {
      await _configure();
      await HomeWidget.saveWidgetData<int>('streak', streak);
      await HomeWidget.saveWidgetData<int>('due', due);
      await HomeWidget.updateWidget(
        androidName: _androidProviderName,
        qualifiedAndroidName:
            'com.example.wortschatz.$_androidProviderName',
      );
    } catch (_) {}
  }
}
