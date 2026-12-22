/// Macht aus einer Eingabe die Adresse einer Webseite oder `null`, wenn sie
/// keine ist. Ohne Schema gilt `https`.
Uri? parseWebLink(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final hasScheme = RegExp(
    '^[a-z][a-z0-9+.-]*:(//|(?![0-9]))',
    caseSensitive: false,
  ).hasMatch(text);
  final uri = Uri.tryParse(hasScheme ? text : 'https://$text');
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    return null;
  }
  final host = uri.host;
  final valid =
      host.contains('.') && !host.startsWith('.') && !host.endsWith('.');
  return valid ? uri : null;
}
