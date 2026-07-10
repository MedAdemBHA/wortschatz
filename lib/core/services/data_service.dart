import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class DataService {
  static final DataService instance = DataService._();
  DataService._();

  Future<void> exportData() async {
    final db = await DatabaseHelper.instance.database;
    final decks = await db.query('decks');
    final cards = await db.query('cards');
    final verbDetails = await db.query('verb_details');
    final conjug = await db.query('verb_conjugations');
    final nounDetails = await db.query('noun_details');
    final prepDetails = await db.query('preposition_details');
    final reviews = await db.query('reviews');
    final tags = await db.query('tags');
    final cardTags = await db.query('card_tags');

    final payload = jsonEncode({
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'decks': decks,
      'cards': cards,
      'verb_details': verbDetails,
      'verb_conjugations': conjug,
      'noun_details': nounDetails,
      'preposition_details': prepDetails,
      'reviews': reviews,
      'tags': tags,
      'card_tags': cardTags,
    });

    final dir = await getApplicationDocumentsDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/wortschatz_backup_$ts.json');
    await file.writeAsString(payload);
    await Share.shareXFiles([XFile(file.path)], text: 'Wortschatz backup');
  }

  Future<bool> importData() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final raw = await File(result.files.single.path!).readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['version'] != 1) return false;

    final db = await DatabaseHelper.instance.database;
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');
      for (final t in [
        'reviews',
        'card_tags',
        'tags',
        'verb_conjugations',
        'verb_details',
        'noun_details',
        'preposition_details',
        'cards',
        'decks'
      ]) {
        await txn.execute('DELETE FROM $t');
      }
      for (final row in (data['decks'] as List).cast<Map<String, dynamic>>()) {
        await txn.insert('decks', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in (data['cards'] as List).cast<Map<String, dynamic>>()) {
        await txn.insert('cards', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in (data['verb_details'] as List? ?? [])
          .cast<Map<String, dynamic>>()) {
        await txn.insert('verb_details', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in (data['verb_conjugations'] as List? ?? [])
          .cast<Map<String, dynamic>>()) {
        await txn.insert('verb_conjugations', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in (data['noun_details'] as List? ?? [])
          .cast<Map<String, dynamic>>()) {
        await txn.insert('noun_details', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in (data['preposition_details'] as List? ?? [])
          .cast<Map<String, dynamic>>()) {
        await txn.insert('preposition_details', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row
          in (data['reviews'] as List? ?? []).cast<Map<String, dynamic>>()) {
        await txn.insert('reviews', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row
          in (data['tags'] as List? ?? []).cast<Map<String, dynamic>>()) {
        await txn.insert('tags', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row
          in (data['card_tags'] as List? ?? []).cast<Map<String, dynamic>>()) {
        await txn.insert('card_tags', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await txn.execute('PRAGMA foreign_keys = ON');
    });
    return true;
  }
}
