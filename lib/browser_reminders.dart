import 'dart:js_interop';

@JS('Notification')
external JSFunction? get _notification;

@JS('Notification.permission')
external String get _permission;

@JS('Notification.requestPermission')
external JSPromise<JSString> _request();

@JS('Notification')
extension type _Notice._(JSObject _) implements JSObject {
  external _Notice(String title, JSObject options);
}

Future<bool> requestPermission() async =>
    _notification != null && (_permission == 'granted' || (await _request().toDart).toDart == 'granted');

bool showReminder(String title, String body) {
  if (_notification == null || _permission != 'granted') return false;
  try {
    _Notice(title, {'body': body, 'tag': 'rythmo-daily'}.jsify()! as JSObject);
    return true;
  } catch (_) {
    return false;
  }
}
