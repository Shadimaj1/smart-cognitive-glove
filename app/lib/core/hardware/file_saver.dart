/// Saves a text file for the user.
///
/// * Web: triggers a browser download.
/// * Other platforms: not available yet (returns false; the UI then offers to
///   copy the CSV to the clipboard instead).
library;

export 'file_saver_stub.dart' if (dart.library.js_interop) 'file_saver_web.dart';
