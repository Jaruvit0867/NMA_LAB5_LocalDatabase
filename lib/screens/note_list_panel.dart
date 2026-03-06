import 'package:flutter/material.dart';
import 'package:flutter_localdb/models/note_models.dart';

class NoteListPanel extends StatelessWidget {
  final List<Note> notes;
  final List<Tag> allTags;
  final Tag? selectedTag;
  final Note? selectedNote;
  final VoidCallback onAddNote;
  final ValueChanged<Note> onNoteSelected;
  final ValueChanged<Tag?> onTagFilter;

  const NoteListPanel({
    super.key,
    required this.notes,
    required this.allTags,
    required this.selectedTag,
    required this.selectedNote,
    required this.onAddNote,
    required this.onNoteSelected,
    required this.onTagFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            bottom: 16,
          ),
          color: Colors.blue,
          width: double.infinity,
          child: const Text(
            'บันทึกของฉัน',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Tag filter chips
        if (allTags.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            width: double.infinity,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                FilterChip(
                  label: const Text('ทั้งหมด'),
                  selected: selectedTag == null,
                  onSelected: (_) => onTagFilter(null),
                ),
                ...allTags.map(
                  (tag) => FilterChip(
                    label: Text(tag.name),
                    selected: selectedTag?.id == tag.id,
                    selectedColor: Color(tag.color).withValues(alpha: 0.3),
                    onSelected: (_) {
                      if (selectedTag?.id == tag.id) {
                        onTagFilter(null);
                      } else {
                        onTagFilter(tag);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

        const Divider(height: 1),

        // Notes list
        Expanded(
          child: notes.isEmpty
              ? const Center(
                  child: Text(
                    'ไม่มีบันทึก',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    final isSelected = selectedNote?.id == note.id;
                    return ListTile(
                      selected: isSelected,
                      selectedTileColor: Colors.blue.withValues(alpha: 0.1),
                      title: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          if (note.tags.isNotEmpty)
                            Wrap(
                              spacing: 4,
                              children: note.tags
                                  .map(
                                    (t) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color(
                                          t.color,
                                        ).withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        t.name,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                      isThreeLine: note.tags.isNotEmpty,
                      onTap: () => onNoteSelected(note),
                    );
                  },
                ),
        ),

        // Add button
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAddNote,
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มบันทึก'),
            ),
          ),
        ),
      ],
    );
  }
}
