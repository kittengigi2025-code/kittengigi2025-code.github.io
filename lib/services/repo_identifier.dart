String? parseRepoIdentifier(String input) {
  final trimmed = input.trim();

  final bareMatch = RegExp(r'^([\w.-]+)/([\w.-]+)$').firstMatch(trimmed);
  if (bareMatch != null) {
    return '${bareMatch[1]}/${bareMatch[2]}';
  }

  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.host == 'github.com') {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2) {
      final repo = segments[1].replaceAll(RegExp(r'\.git$'), '');
      return '${segments[0]}/$repo';
    }
  }

  return null;
}
