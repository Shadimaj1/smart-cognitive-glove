import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Downloads [content] as [filename] through a temporary object URL.
Future<bool> saveTextFile(String filename, String content,
    {String mimeType = 'text/csv'}) async {
  try {
    final blobCtor = globalContext.getProperty<JSFunction>('Blob'.toJS);
    final options = JSObject()..setProperty('type'.toJS, mimeType.toJS);
    final blob = blobCtor.callAsConstructor<JSObject>(
        <JSAny>[content.toJS].toJS, options);

    final url = globalContext
        .getProperty<JSObject>('URL'.toJS)
        .callMethod<JSString>('createObjectURL'.toJS, blob);

    final document = globalContext.getProperty<JSObject>('document'.toJS);
    final anchor =
        document.callMethod<JSObject>('createElement'.toJS, 'a'.toJS);
    anchor
      ..setProperty('href'.toJS, url)
      ..setProperty('download'.toJS, filename.toJS);
    document.getProperty<JSObject>('body'.toJS)
        .callMethod<JSAny?>('appendChild'.toJS, anchor);
    anchor.callMethod<JSAny?>('click'.toJS);
    anchor.callMethod<JSAny?>('remove'.toJS);

    globalContext
        .getProperty<JSObject>('URL'.toJS)
        .callMethod<JSAny?>('revokeObjectURL'.toJS, url);
    return true;
  } catch (_) {
    return false;
  }
}
