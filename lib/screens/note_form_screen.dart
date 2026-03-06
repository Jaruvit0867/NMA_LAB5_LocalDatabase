import 'package:flutter/material.dart';
import 'package:flutter_localdb/models/note_models.dart';
import 'package:flutter_localdb/services/database_helper.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? existingNote; // null = create new
  final VoidCallback onSaved;

  const NoteFormScreen({super.key, this.existingNote, required this.onSaved});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DateTime? _deadline;
  List<Tag> _allTags = [];
  List<Tag> _selectedTags = [];
  final _newTagController = TextEditingController();

  bool get isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _titleController.text = widget.existingNote!.title;
      _contentController.text = widget.existingNote!.content;
      _deadline = widget.existingNote!.deadline;
      _selectedTags = List.from(widget.existingNote!.tags);
    }
    _loadTags();
  }

  Future<void> _loadTags() async {
    final tags = await DatabaseHelper.instance.getAllTags();
    setState(() => _allTags = tags);
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: _deadline != null
            ? TimeOfDay.fromDateTime(_deadline!)
            : const TimeOfDay(hour: 23, minute: 59),
      );
      if (time != null) {
        setState(() {
          _deadline = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _createTag() async {
    final name = _newTagController.text.trim();
    if (name.isEmpty) return;

    final id = await DatabaseHelper.instance.insertTag(Tag(name: name));
    if (id > 0) {
      _newTagController.clear();
      await _loadTags();
      // Auto-select the newly created tag
      final newTag = _allTags.firstWhere((t) => t.name == name);
      setState(() {
        if (!_selectedTags.any((t) => t.id == newTag.id)) {
          _selectedTags.add(newTag);
        }
      });
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกหัวข้อและรายละเอียด')),
      );
      return;
    }

    if (isEditing) {
      final updated = widget.existingNote!.copyWith(
        title: title,
        content: content,
        deadline: _deadline,
        updatedAt: DateTime.now(),
        tags: _selectedTags,
      );
      await DatabaseHelper.instance.updateNote(updated);
    } else {
      final newNote = Note(
        title: title,
        content: content,
        createdAt: DateTime.now(),
        deadline: _deadline,
        tags: _selectedTags,
      );
      await DatabaseHelper.instance.insertNote(newNote);
    }
    widget.onSaved();
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditing ? 'แก้ไขบันทึก' : 'สร้างบันทึกใหม่',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Title
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'หัวข้อ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Content
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(
              labelText: 'รายละเอียด',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 12),

          // Deadline
          Row(
            children: [
              const Text(
                'เดดไลน์: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(_deadline != null ? _formatDate(_deadline!) : 'ไม่ได้กำหนด'),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _pickDeadline,
                child: const Text('เลือกวันเวลา'),
              ),
              if (_deadline != null)
                TextButton(
                  onPressed: () => setState(() => _deadline = null),
                  child: const Text(
                    'ล้าง',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Tag selector
          const Text(
            'ป้ายกำกับ:',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: _allTags.map((tag) {
              final isSelected = _selectedTags.any((t) => t.id == tag.id);
              return FilterChip(
                label: Text(tag.name),
                selected: isSelected,
                selectedColor: Color(tag.color).withValues(alpha: 0.3),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedTags.add(tag);
                    } else {
                      _selectedTags.removeWhere((t) => t.id == tag.id);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Create new tag
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newTagController,
                  decoration: const InputDecoration(
                    labelText: 'สร้างป้ายกำกับใหม่',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: _createTag, child: const Text('เพิ่ม')),
            ],
          ),

          const Spacer(),

          // Save button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _save,
              child: Text(isEditing ? 'บันทึกการแก้ไข' : 'สร้างบันทึก'),
            ),
          ),
        ],
      ),
    );
  }
}
