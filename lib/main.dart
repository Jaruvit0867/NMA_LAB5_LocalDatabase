import 'package:flutter/material.dart';
import 'package:flutter_localdb/models/note_models.dart';
import 'package:flutter_localdb/services/database_helper.dart';
import 'package:flutter_localdb/screens/note_list_panel.dart';
import 'package:flutter_localdb/screens/note_detail_panel.dart';
import 'package:flutter_localdb/screens/note_form_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'บันทึกของฉัน',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

enum RightPanelMode { empty, detail, form }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  List<Tag> _allTags = [];
  Note? _selectedNote;
  Tag? _selectedTag;
  bool _isLoading = true;
  RightPanelMode _panelMode = RightPanelMode.empty;
  Note? _editingNote; // null = create new

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);

    if (_selectedTag != null) {
      _notes = await DatabaseHelper.instance.getNotesByTag(_selectedTag!.id!);
    } else {
      _notes = await DatabaseHelper.instance.getAllNotes();
    }
    _allTags = await DatabaseHelper.instance.getAllTags();

    // If selected note was deleted, clear it
    if (_selectedNote != null &&
        !_notes.any((n) => n.id == _selectedNote!.id)) {
      _selectedNote = null;
      _panelMode = RightPanelMode.empty;
    }
    // If selected note still exists, refresh its data
    if (_selectedNote != null) {
      _selectedNote = _notes.firstWhere((n) => n.id == _selectedNote!.id);
    }

    setState(() => _isLoading = false);
  }

  void _onNoteSelected(Note note) {
    setState(() {
      _selectedNote = note;
      _panelMode = RightPanelMode.detail;
    });
  }

  void _onAddNote() {
    setState(() {
      _editingNote = null;
      _panelMode = RightPanelMode.form;
    });
  }

  void _onEditNote() {
    setState(() {
      _editingNote = _selectedNote;
      _panelMode = RightPanelMode.form;
    });
  }

  Future<void> _onDeleteNote() async {
    if (_selectedNote?.id != null) {
      await DatabaseHelper.instance.deleteNote(_selectedNote!.id!);
      _selectedNote = null;
      _panelMode = RightPanelMode.empty;
      await _refresh();
    }
  }

  void _onFormSaved() {
    _panelMode = RightPanelMode.empty;
    _refresh();
  }

  void _onTagFilter(Tag? tag) {
    setState(() {
      _selectedTag = tag;
      _selectedNote = null;
      _panelMode = RightPanelMode.empty;
    });
    _refresh();
  }

  Widget _buildRightPanel() {
    switch (_panelMode) {
      case RightPanelMode.detail:
        if (_selectedNote != null) {
          return NoteDetailPanel(
            note: _selectedNote!,
            onEdit: _onEditNote,
            onDelete: _onDeleteNote,
          );
        }
        return _buildEmptyPanel();
      case RightPanelMode.form:
        return NoteFormScreen(
          existingNote: _editingNote,
          onSaved: _onFormSaved,
        );
      case RightPanelMode.empty:
        return _buildEmptyPanel();
    }
  }

  Widget _buildEmptyPanel() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.note, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'เลือกบันทึก หรือสร้างบันทึกใหม่',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    final sidebar = SizedBox(
      width: isWide ? 300 : double.infinity,
      child: NoteListPanel(
        notes: _notes,
        allTags: _allTags,
        selectedTag: _selectedTag,
        selectedNote: _selectedNote,
        onAddNote: isWide
            ? _onAddNote
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('สร้างบันทึกใหม่')),
                      body: NoteFormScreen(
                        onSaved: () {
                          Navigator.pop(context);
                          _refresh();
                        },
                      ),
                    ),
                  ),
                );
              },
        onNoteSelected: isWide
            ? _onNoteSelected
            : (note) {
                // On narrow screen, push a detail page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: Text(note.title),
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => Scaffold(
                                    appBar: AppBar(
                                      title: const Text('แก้ไขบันทึก'),
                                    ),
                                    body: NoteFormScreen(
                                      existingNote: note,
                                      onSaved: () {
                                        Navigator.pop(context);
                                        _refresh();
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await DatabaseHelper.instance.deleteNote(
                                note.id!,
                              );
                              if (context.mounted) Navigator.pop(context);
                              _refresh();
                            },
                          ),
                        ],
                      ),
                      body: NoteDetailPanel(
                        note: note,
                        onEdit: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(
                                  title: const Text('แก้ไขบันทึก'),
                                ),
                                body: NoteFormScreen(
                                  existingNote: note,
                                  onSaved: () {
                                    Navigator.pop(context);
                                    _refresh();
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                        onDelete: () async {
                          await DatabaseHelper.instance.deleteNote(note.id!);
                          if (context.mounted) Navigator.pop(context);
                          _refresh();
                        },
                      ),
                    ),
                  ),
                ).then((_) => _refresh());
              },
        onTagFilter: _onTagFilter,
      ),
    );

    if (!isWide) {
      // Narrow layout: just show the list (detail pushes as new page)
      return Scaffold(
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : sidebar,
      );
    }

    // Wide layout: sidebar + detail panel
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                sidebar,
                const VerticalDivider(width: 1),
                Expanded(child: _buildRightPanel()),
              ],
            ),
    );
  }
}
