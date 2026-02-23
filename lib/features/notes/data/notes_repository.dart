import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/note.dart';

class NotesRepository {
  static const _storageKey = 'notes_storage_v1';

  final List<Note> _notes = [];

  List<Note> getNotes() => List.unmodifiable(_notes);

  /// Beim App-Start einmal aufrufen
  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null) return;

    final decoded = jsonDecode(jsonString) as List;
    final loadedNotes = decoded
        .map((e) => Note.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    _notes
      ..clear()
      ..addAll(loadedNotes);
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _notes.map((n) => n.toMap()).toList();
    final jsonString = jsonEncode(list);
    await prefs.setString(_storageKey, jsonString);
  }

  Future<void> addNote(String title, String content) async {
    final note = Note(
      id: Random().nextInt(1000000).toString(),
      title: title,
      content: content,
      createdAt: DateTime.now(),
    );

    _notes.add(note);
    await _saveNotes();
  }

  Future<void> deleteNoteById(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _saveNotes();
  }

  Future<void> insertNoteAt(int index, Note note) async {
    if (index < 0 || index > _notes.length) {
      _notes.add(note);
    } else {
      _notes.insert(index, note);
    }
    await _saveNotes();
  }
}