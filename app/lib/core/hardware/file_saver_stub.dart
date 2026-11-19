/// Returns true when the file was handed to the platform for saving.
Future<bool> saveTextFile(String filename, String content,
        {String mimeType = 'text/csv'}) async =>
    false;
