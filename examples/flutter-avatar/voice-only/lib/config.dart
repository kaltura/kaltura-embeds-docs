// Read at build time from .env: flutter run --dart-define-from-file=.env
const partnerId = String.fromEnvironment('PARTNER_ID');
const widgetId = String.fromEnvironment('WIDGET_ID');

bool get isConfigured =>
    int.tryParse(partnerId) != null && widgetId.trim().isNotEmpty;
