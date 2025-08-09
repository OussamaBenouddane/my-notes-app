import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notes_controller.dart';

class MakeNote extends StatelessWidget {
  const MakeNote({super.key});

  Future<bool> _confirmExit(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Discard changes?"),
            content: const Text(
                "Are you sure you want to go back? Your changes will not be saved."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text("Discard"),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final notesController = Get.find<NotesController>();
    final note = notesController.currentNote.value;

    final titleController = TextEditingController(text: note?.title ?? "");
    final contentController = TextEditingController(text: note?.note ?? "");

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final hasChanges = titleController.text.trim() != (note?.title ?? "").trim() ||
            contentController.text.trim() != (note?.note ?? "").trim();

        if (!hasChanges || await _confirmExit(context)) {
          notesController.setCurrentNote(null);
          Get.back();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(note == null ? "New Note" : "Edit Note"),
          actions: [
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                final title = titleController.text.trim();
                final content = contentController.text.trim();

                if (note == null) {
                  notesController.addNote(title, content);
                } else {
                  notesController.updateNote(
                    note.id!,
                    title,
                    content,
                  );
                }
                notesController.setCurrentNote(null);
                Get.back();
              },
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Title field
              TextField(
                controller: titleController,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                decoration: const InputDecoration(
                  hintText: "Title",
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 12),

              // Content field
              Expanded(
                child: TextField(
                  controller: contentController,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    hintText: "Start writing your note...",
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
