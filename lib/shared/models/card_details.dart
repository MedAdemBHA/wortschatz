class VerbDetails {
  final int cardId;
  final String infinitiv;
  final String? verbType; // regular | irregular | separable | reflexive
  final String? auxiliary; // haben | sein
  final String? stammformen; // "gehen|ging|gegangen"
  final String? caseRequired; // akkusativ | dativ | ...

  const VerbDetails({
    required this.cardId,
    required this.infinitiv,
    this.verbType,
    this.auxiliary,
    this.stammformen,
    this.caseRequired,
  });

  Map<String, dynamic> toMap() => {
        'card_id': cardId,
        'infinitiv': infinitiv,
        'verb_type': verbType,
        'auxiliary': auxiliary,
        'stammformen': stammformen,
        'case_required': caseRequired,
      };

  factory VerbDetails.fromMap(Map<String, dynamic> map) => VerbDetails(
        cardId: map['card_id'] as int,
        infinitiv: map['infinitiv'] as String,
        verbType: map['verb_type'] as String?,
        auxiliary: map['auxiliary'] as String?,
        stammformen: map['stammformen'] as String?,
        caseRequired: map['case_required'] as String?,
      );
}

class VerbConjugation {
  final int? id;
  final int cardId;
  final String
      tense; // praesens | praeteritum | perfekt | plusquamperfekt | futur1 | imperativ
  final String person; // ich | du | er | wir | ihr | sie
  final String form;

  const VerbConjugation({
    this.id,
    required this.cardId,
    required this.tense,
    required this.person,
    required this.form,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'card_id': cardId,
        'tense': tense,
        'person': person,
        'form': form,
      };

  factory VerbConjugation.fromMap(Map<String, dynamic> map) => VerbConjugation(
        id: map['id'] as int?,
        cardId: map['card_id'] as int,
        tense: map['tense'] as String,
        person: map['person'] as String,
        form: map['form'] as String,
      );
}

class NounDetails {
  final int cardId;
  final String article; // der | die | das
  final String? plural;
  final String? genitiv;

  const NounDetails({
    required this.cardId,
    required this.article,
    this.plural,
    this.genitiv,
  });

  Map<String, dynamic> toMap() => {
        'card_id': cardId,
        'article': article,
        'plural': plural,
        'genitiv': genitiv,
      };

  factory NounDetails.fromMap(Map<String, dynamic> map) => NounDetails(
        cardId: map['card_id'] as int,
        article: map['article'] as String,
        plural: map['plural'] as String?,
        genitiv: map['genitiv'] as String?,
      );
}

class PrepositionDetails {
  final int cardId;
  final String caseType; // akkusativ | dativ | genitiv | wechsel

  const PrepositionDetails({
    required this.cardId,
    required this.caseType,
  });

  Map<String, dynamic> toMap() => {
        'card_id': cardId,
        'case_type': caseType,
      };

  factory PrepositionDetails.fromMap(Map<String, dynamic> map) =>
      PrepositionDetails(
        cardId: map['card_id'] as int,
        caseType: map['case_type'] as String,
      );
}
