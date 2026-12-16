const maxDocumentBytes = 5 * 1024 * 1024;

const documentExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

String? documentIssue(String name, int bytes) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (!documentExtensions.contains(ext)) {
    return 'Use a JPG, PNG, or PDF.';
  }
  if (bytes > maxDocumentBytes) {
    return 'File must be 5 MB or smaller.';
  }
  return null;
}
