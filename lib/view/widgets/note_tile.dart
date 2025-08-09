import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notes_app/model/notes_model.dart';
import 'package:get/get.dart';
import '../../controllers/notes_controller.dart';

class NoteTile extends StatelessWidget {
  final Notes note;
  const NoteTile({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final notesController = Get.find<NotesController>();

    return Obx(() {
      final isSelected = note.id != null 
          ? notesController.isNoteSelected(note.id!) 
          : false;
      final isSelectionMode = notesController.isSelectionMode.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected 
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : null,
          border: isSelected 
              ? Border.all(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                )
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: ListTile(
          leading: isSelectionMode
              ? Checkbox(
                  value: isSelected,
                  onChanged: note.id != null
                      ? (_) => notesController.toggleNoteSelection(note.id!)
                      : null,
                )
              : null,
          title: Text(
            note.title ?? "(No title)",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  note.note.length > 30
                      ? "${note.note.substring(0, 30)}..."
                      : note.note,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "Last modified: ${notesController.formatDate(note.lastModifiedDate)}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          onTap: () {
            if (isSelectionMode && note.id != null) {
              notesController.toggleNoteSelection(note.id!);
            } else if (!isSelectionMode) {
              notesController.setCurrentNote(note);
              Get.toNamed("/makenote");
            }
          },
          onLongPress: () {
            if (!isSelectionMode && note.id != null) {
              // Provide haptic feedback
              _triggerHapticFeedback();
              notesController.enterSelectionMode(note.id!);
            }
          },
        ),
      );
    });
  }

  void _triggerHapticFeedback() {
    // Add haptic feedback for better UX
    // You can use HapticFeedback.lightImpact() if you import 'package:flutter/services.dart'
    HapticFeedback.lightImpact();
  }
}