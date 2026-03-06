import 'package:flutter/material.dart';
import 'package:flutter_localdb/models/note_models.dart';

class NoteDetailPanel extends StatelessWidget {
  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const NoteDetailPanel({
    super.key,
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + action buttons
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                tooltip: 'แก้ไข',
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: 'ลบ',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('ยืนยันการลบ'),
                      content: const Text('ต้องการลบบันทึกนี้หรือไม่?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('ยกเลิก'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onDelete();
                          },
                          child: const Text(
                            'ลบ',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Metadata row
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'สร้างเมื่อ: ${_formatDate(note.createdAt)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              if (note.deadline != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag,
                      size: 14,
                      color: note.deadline!.isBefore(DateTime.now())
                          ? Colors.red
                          : Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'เดดไลน์: ${_formatDate(note.deadline!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: note.deadline!.isBefore(DateTime.now())
                            ? Colors.red
                            : Colors.orange,
                      ),
                    ),
                  ],
                ),
              if (note.updatedAt != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.update, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'แก้ไขล่าสุด: ${_formatDate(note.updatedAt!)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Tags
          if (note.tags.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: note.tags
                  .map(
                    (tag) => Chip(
                      label: Text(
                        tag.name,
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Color(tag.color).withValues(alpha: 0.2),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                note.content,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
