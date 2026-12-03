import 'package:sqflite/sqflite.dart';

class _VerbSeed {
  final String inf, back, example, stamm, aux;
  final List<String> praesens;
  final List<String> praet;
  const _VerbSeed(this.inf, this.back, this.example, this.stamm, this.aux,
      this.praesens, this.praet);
}

class _NounSeed {
  final String article, word, plural, genitiv, back, example;
  const _NounSeed(this.article, this.word, this.plural, this.genitiv, this.back,
      this.example);
}

class _PrepSeed {
  final String word, back, caseType, example;
  const _PrepSeed(this.word, this.back, this.caseType, this.example);
}

Future<void> seedDatabase(Database db) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final today = DateTime.now()
      .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
      .millisecondsSinceEpoch;

  Future<void> addReview(int cardId) async {
    await db.insert('reviews', {
      'card_id': cardId,
      'ease_factor': 2.5,
      'interval': 0,
      'repetitions': 0,
      'due_date': today,
      'last_reviewed': null,
      'status': 'new',
    });
  }

  // ── Deck 1: Alltagsgespräche ──────────────────────────────────
  final deck1 = await db.insert('decks', {
    'name': 'Alltagsgespräche',
    'description': 'جمل الحياة اليومية',
    'color': 0xFF6366F1,
    'icon': '💬',
    'created_at': now,
    'updated_at': now,
  });

  for (final s in [
    ('Wie heißt du?', 'أشنو إسمك؟', 'Ich heiße Ahmed.'),
    ('Wie geht es dir?', 'كيفاش تعيش؟', 'Mir geht es gut, danke.'),
    ('Woher kommst du?', 'منين جيت؟', 'Ich komme aus Tunesien.'),
    ('Wie alt bist du?', 'قداش عمرك؟', 'Ich bin 25 Jahre alt.'),
    ('Was machst du beruflich?', 'شنيّة خدمتك؟', 'Ich bin Ingenieur.'),
    ('Wo wohnst du?', 'فين تسكن؟', 'Ich wohne in Berlin.'),
    ('Kannst du Deutsch sprechen?', 'تنجم تتكلم ألماني؟', 'Ja, ein bisschen.'),
    ('Was kostet das?', 'بقداش هاذا؟', 'Das kostet fünf Euro.'),
    ('Wo ist die Toilette?', 'فين الحمام؟', 'Die Toilette ist dort drüben.'),
    ('Guten Morgen!', 'صباح الخير!', 'Guten Morgen! Wie geht es Ihnen?'),
    ('Entschuldigung!', 'سمح لي!', 'Entschuldigung, wo ist der Bahnhof?'),
    ('Ich verstehe nicht.', 'ما فهمتش.', 'Könnten Sie das wiederholen?'),
  ]) {
    await addReview(await db.insert('cards', {
      'deck_id': deck1,
      'type': 'sentence',
      'front': s.$1,
      'back': s.$2,
      'example': s.$3,
      'notes': null,
      'created_at': now,
    }));
  }

  // ── Deck 2: Wichtige Nomen ────────────────────────────────────
  final deck2 = await db.insert('decks', {
    'name': 'Wichtige Nomen',
    'description': 'أسماء ضرورية بالمقال',
    'color': 0xFF10B981,
    'icon': '📝',
    'created_at': now,
    'updated_at': now,
  });

  final nouns = [
    const _NounSeed('der', 'Tisch', 'die Tische', 'des Tisches', 'طاولة',
        'Der Tisch ist groß.'),
    const _NounSeed(
        'die', 'Tür', 'die Türen', 'der Tür', 'باب', 'Die Tür ist offen.'),
    const _NounSeed('das', 'Fenster', 'die Fenster', 'des Fensters', 'نافذة',
        'Das Fenster ist kaputt.'),
    const _NounSeed('der', 'Mann', 'die Männer', 'des Mannes', 'رجل',
        'Der Mann arbeitet viel.'),
    const _NounSeed('die', 'Frau', 'die Frauen', 'der Frau', 'مرا',
        'Die Frau ist sehr nett.'),
    const _NounSeed('das', 'Kind', 'die Kinder', 'des Kindes', 'ولد صغير',
        'Das Kind spielt im Garten.'),
    const _NounSeed('der', 'Zug', 'die Züge', 'des Zuges', 'قطار',
        'Der Zug kommt um 8 Uhr.'),
    const _NounSeed('die', 'Stadt', 'die Städte', 'der Stadt', 'مدينة',
        'Die Stadt ist sehr schön.'),
    const _NounSeed('das', 'Buch', 'die Bücher', 'des Buches', 'كتاب',
        'Das Buch ist sehr interessant.'),
    const _NounSeed('die', 'Arbeit', 'die Arbeiten', 'der Arbeit', 'خدمة / شغل',
        'Die Arbeit macht mir Spaß.'),
    const _NounSeed('der', 'Bahnhof', 'die Bahnhöfe', 'des Bahnhofs',
        'محطة القطار', 'Wo ist der Bahnhof?'),
    const _NounSeed('das', 'Wasser', 'die Wasser', 'des Wassers', 'ماء',
        'Ich trinke viel Wasser.'),
    const _NounSeed('der', 'Arzt', 'die Ärzte', 'des Arztes', 'دكتور',
        'Der Arzt ist im Krankenhaus.'),
    const _NounSeed('die', 'Schule', 'die Schulen', 'der Schule', 'مدرسة',
        'Ich gehe zur Schule.'),
    const _NounSeed(
        'das', 'Auto', 'die Autos', 'des Autos', 'سيارة', 'Das Auto ist neu.'),
  ];

  for (final n in nouns) {
    final cardId = await db.insert('cards', {
      'deck_id': deck2,
      'type': 'noun',
      'front': '${n.article} ${n.word}',
      'back': n.back,
      'example': n.example,
      'notes': '${n.article} ${n.word} – ${n.plural}',
      'created_at': now,
    });
    await db.insert('noun_details', {
      'card_id': cardId,
      'article': n.article,
      'plural': n.plural,
      'genitiv': n.genitiv,
    });
    await addReview(cardId);
  }

  // ── Deck 3: Starke Verben ─────────────────────────────────────
  final deck3 = await db.insert('decks', {
    'name': 'Starke Verben',
    'description': 'أفعال شاذة + تصريفات كاملة',
    'color': 0xFFF59E0B,
    'icon': '⚡',
    'created_at': now,
    'updated_at': now,
  });

  final verbs = [
    const _VerbSeed(
      'gehen',
      'مشى',
      'Ich gehe in die Schule.',
      'gehen – ging – gegangen',
      'sein',
      ['gehe', 'gehst', 'geht', 'gehen', 'geht', 'gehen'],
      ['ging', 'gingst', 'ging', 'gingen', 'gingt', 'gingen'],
    ),
    const _VerbSeed(
      'kommen',
      'جا',
      'Er kommt um 8 Uhr.',
      'kommen – kam – gekommen',
      'sein',
      ['komme', 'kommst', 'kommt', 'kommen', 'kommt', 'kommen'],
      ['kam', 'kamst', 'kam', 'kamen', 'kamt', 'kamen'],
    ),
    const _VerbSeed(
      'fahren',
      'ساق',
      'Wir fahren nach Berlin.',
      'fahren – fuhr – gefahren',
      'sein',
      ['fahre', 'fährst', 'fährt', 'fahren', 'fahrt', 'fahren'],
      ['fuhr', 'fuhrst', 'fuhr', 'fuhren', 'fuhrt', 'fuhren'],
    ),
    const _VerbSeed(
      'essen',
      'كل',
      'Sie isst Pizza.',
      'essen – aß – gegessen',
      'haben',
      ['esse', 'isst', 'isst', 'essen', 'esst', 'essen'],
      ['aß', 'aßest', 'aß', 'aßen', 'aßt', 'aßen'],
    ),
    const _VerbSeed(
      'schlafen',
      'رقد',
      'Ich schlafe früh.',
      'schlafen – schlief – geschlafen',
      'haben',
      ['schlafe', 'schläfst', 'schläft', 'schlafen', 'schlaft', 'schlafen'],
      ['schlief', 'schliefst', 'schlief', 'schliefen', 'schlieft', 'schliefen'],
    ),
    const _VerbSeed(
      'sehen',
      'شاف',
      'Siehst du das?',
      'sehen – sah – gesehen',
      'haben',
      ['sehe', 'siehst', 'sieht', 'sehen', 'seht', 'sehen'],
      ['sah', 'sahst', 'sah', 'sahen', 'saht', 'sahen'],
    ),
    const _VerbSeed(
      'sprechen',
      'تكلم',
      'Sprichst du Deutsch?',
      'sprechen – sprach – gesprochen',
      'haben',
      ['spreche', 'sprichst', 'spricht', 'sprechen', 'sprecht', 'sprechen'],
      ['sprach', 'sprachst', 'sprach', 'sprachen', 'spracht', 'sprachen'],
    ),
    const _VerbSeed(
      'haben',
      'عندو',
      'Ich habe einen Hund.',
      'haben – hatte – gehabt',
      'haben',
      ['habe', 'hast', 'hat', 'haben', 'habt', 'haben'],
      ['hatte', 'hattest', 'hatte', 'hatten', 'hattet', 'hatten'],
    ),
    const _VerbSeed(
      'sein',
      'كان',
      'Ich bin müde.',
      'sein – war – gewesen',
      'sein',
      ['bin', 'bist', 'ist', 'sind', 'seid', 'sind'],
      ['war', 'warst', 'war', 'waren', 'wart', 'waren'],
    ),
    const _VerbSeed(
      'werden',
      'راح يصير',
      'Es wird kalt.',
      'werden – wurde – geworden',
      'sein',
      ['werde', 'wirst', 'wird', 'werden', 'werdet', 'werden'],
      ['wurde', 'wurdest', 'wurde', 'wurden', 'wurdet', 'wurden'],
    ),
    const _VerbSeed(
      'trinken',
      'شرب',
      'Er trinkt Kaffee.',
      'trinken – trank – getrunken',
      'haben',
      ['trinke', 'trinkst', 'trinkt', 'trinken', 'trinkt', 'trinken'],
      ['trank', 'trankst', 'trank', 'tranken', 'trankt', 'tranken'],
    ),
    const _VerbSeed(
      'schreiben',
      'كتب',
      'Ich schreibe einen Brief.',
      'schreiben – schrieb – geschrieben',
      'haben',
      [
        'schreibe',
        'schreibst',
        'schreibt',
        'schreiben',
        'schreibt',
        'schreiben'
      ],
      ['schrieb', 'schriebst', 'schrieb', 'schrieben', 'schriebt', 'schrieben'],
    ),
  ];

  final persons = ['ich', 'du', 'er/sie/es', 'wir', 'ihr', 'sie/Sie'];

  for (final v in verbs) {
    final cardId = await db.insert('cards', {
      'deck_id': deck3,
      'type': 'verb',
      'front': v.inf,
      'back': v.back,
      'example': v.example,
      'notes': v.stamm,
      'created_at': now,
    });
    await db.insert('verb_details', {
      'card_id': cardId,
      'infinitiv': v.inf,
      'verb_type': 'irregular',
      'auxiliary': v.aux,
      'stammformen': v.stamm,
    });
    for (int i = 0; i < 6; i++) {
      await db.insert('verb_conjugations', {
        'card_id': cardId,
        'tense': 'praesens',
        'person': persons[i],
        'form': v.praesens[i],
      });
      await db.insert('verb_conjugations', {
        'card_id': cardId,
        'tense': 'praeteritum',
        'person': persons[i],
        'form': v.praet[i],
      });
    }
    final stammParts = v.stamm.split(RegExp(r'\s*–\s*|\s*\|\s*'));
    final participle = stammParts.length >= 3 ? stammParts[2].trim() : '';
    if (participle.isNotEmpty) {
      final List<String> auxConjs = v.aux == 'sein'
          ? ['bin', 'bist', 'ist', 'sind', 'seid', 'sind']
          : ['habe', 'hast', 'hat', 'haben', 'habt', 'haben'];
      for (int i = 0; i < 6; i++) {
        await db.insert('verb_conjugations', {
          'card_id': cardId,
          'tense': 'perfekt',
          'person': persons[i],
          'form': '${auxConjs[i]} $participle',
        });
      }
    }
    await addReview(cardId);
  }

  // ── Deck 4: Präpositionen ─────────────────────────────────────
  final deck4 = await db.insert('decks', {
    'name': 'Präpositionen',
    'description': 'حروف الجر بالحالات',
    'color': 0xFF8B5CF6,
    'icon': '🔗',
    'created_at': now,
    'updated_at': now,
  });

  final preps = [
    const _PrepSeed('mit', 'مع', 'dativ', 'Ich fahre mit dem Bus.'),
    const _PrepSeed('ohne', 'بلا', 'akkusativ', 'Ich gehe ohne dich.'),
    const _PrepSeed('für', 'من أجل', 'akkusativ', 'Das ist für dich.'),
    const _PrepSeed('in', 'في', 'wechsel', 'Ich bin in der Schule.'),
    const _PrepSeed('auf', 'فوق', 'wechsel', 'Das Buch liegt auf dem Tisch.'),
    const _PrepSeed('von', 'من', 'dativ', 'Ich komme von der Schule.'),
    const _PrepSeed('nach', 'إلى / بعد', 'dativ', 'Ich fahre nach Hause.'),
    const _PrepSeed('bei', 'عند / في', 'dativ', 'Ich bin bei meinem Freund.'),
    const _PrepSeed(
        'wegen', 'بسبب', 'genitiv', 'Wegen des Regens bleibe ich zu Hause.'),
    const _PrepSeed(
        'über', 'فوق / عن', 'wechsel', 'Das Bild hängt über dem Tisch.'),
  ];

  for (final p in preps) {
    final cardId = await db.insert('cards', {
      'deck_id': deck4,
      'type': 'preposition',
      'front': p.word,
      'back': p.back,
      'example': p.example,
      'notes': 'Kasus: ${p.caseType}',
      'created_at': now,
    });
    await db.insert('preposition_details', {
      'card_id': cardId,
      'case_type': p.caseType,
    });
    await addReview(cardId);
  }
}
