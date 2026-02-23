import 'package:flutter/material.dart';

import '../../data/notes_repository.dart';
import '../../domain/note.dart';
import 'add_note_screen.dart';
import 'note_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NotesRepository _repository = NotesRepository();
  List<Note> _notes = [];
  String _searchQuery = '';

  List<Note> get _filteredNotes {
  if (_searchQuery.trim().isEmpty) return _notes;

  final query = _searchQuery.toLowerCase();

  return _notes.where((note) {
    return note.title.toLowerCase().contains(query) ||
        note.content.toLowerCase().contains(query);
  }).toList();
}

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _repository.loadNotes();
    setState(() {
      _notes = _repository.getNotes();
    });
  }

  Future<void> _openAddNote() async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => const AddNoteScreen(),
      ),
    );

    if (result == null) return;

    await _repository.addNote(result['title']!, result['content']!);

    setState(() {
      _notes = _repository.getNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('To-Do Liste'),
  actions: [
  IconButton(
    tooltip: 'Theme wechseln',
    onPressed: widget.onToggleTheme,
    icon: Icon(
      widget.themeMode == ThemeMode.dark
          ? Icons.light_mode
          : Icons.dark_mode,
    ),
  ),
],
  bottom: PreferredSize(
    preferredSize: const Size.fromHeight(60),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Suchen...',
          prefixIcon: Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    ),
  ),
),
      body: _notes.isEmpty
          ? const Center(child: Text('Noch keine Einträge'))
          : ListView.builder(
              itemCount: _filteredNotes.length,
              itemBuilder: (context, index) {
                final note = _filteredNotes[index];

                return Dismissible(
                  key: ValueKey(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    final removedNote = note;
                    final removedIndex = _notes.indexWhere((n) => n.id == removedNote.id);

                    await _repository.deleteNoteById(removedNote.id);

                    setState(() {
                      _notes = _repository.getNotes();
                    });

                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gelöscht: ${removedNote.title}'),
                        action: SnackBarAction(
                          label: 'UNDO',
                          onPressed: () async {
                            await _repository.insertNoteAt(
                              removedIndex,
                              removedNote,
                            );
                            setState(() {
                              _notes = _repository.getNotes();
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: ListTile(
                    title: Text(note.title),
                    subtitle: Text(note.content),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => NoteDetailScreen(note: note),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddNote,
        label: const Text('Add'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}