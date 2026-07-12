/// Canonical person order used across the app (seed, add-card, practice).
const List<String> conjugationPersons = [
  'ich',
  'du',
  'er/sie/es',
  'wir',
  'ihr',
  'sie/Sie',
];

/// Builds the six Perfekt forms (auxiliary + Partizip II) for a verb.
///
/// The participle comes from the third Stammform when available; for regular
/// verbs without Stammformen it is derived from the infinitive
/// (machen → gemacht, arbeiten → gearbeitet, studieren → studiert).
/// Returns null when no participle can be determined.
Map<String, String>? buildPerfektForms({
  required String infinitiv,
  String? verbType,
  String? auxiliary,
  String? stammformen,
}) {
  var participle = '';
  if (stammformen != null && stammformen.isNotEmpty) {
    final parts = stammformen.split(RegExp(r'\s*–\s*|\s*\|\s*'));
    if (parts.length >= 3) participle = parts[2].trim();
  }
  if (participle.isEmpty && verbType == 'regular') {
    participle = _regularParticiple(infinitiv.trim());
  }
  if (participle.isEmpty) return null;

  final aux = auxiliary == 'sein'
      ? const ['bin', 'bist', 'ist', 'sind', 'seid', 'sind']
      : const ['habe', 'hast', 'hat', 'haben', 'habt', 'haben'];
  return {
    for (int i = 0; i < conjugationPersons.length; i++)
      conjugationPersons[i]: '${aux[i]} $participle',
  };
}

/// Partizip II of a regular (weak) verb: ge + stem + (e)t, without the ge-
/// prefix for -ieren verbs. Returns '' when the infinitive looks irregular.
String _regularParticiple(String infinitiv) {
  String stem;
  if (infinitiv.length > 2 && infinitiv.endsWith('en')) {
    stem = infinitiv.substring(0, infinitiv.length - 2);
  } else if (infinitiv.length > 1 && infinitiv.endsWith('n')) {
    stem = infinitiv.substring(0, infinitiv.length - 1);
  } else {
    return '';
  }
  final ending =
      stem.endsWith('t') || stem.endsWith('d') || stem.endsWith('chn')
          ? 'et'
          : 't';
  if (infinitiv.endsWith('ieren')) return '$stem$ending';
  return 'ge$stem$ending';
}
