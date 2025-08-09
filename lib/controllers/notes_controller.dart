import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';
import '../model/notes_model.dart';

class NotesController extends GetxController {
  // ----------------- SORT TYPES -----------------
  static const sortTitle = "Title";
  static const sortCreation = "Creation Date";
  static const sortModified = "Last Modified Date";

  // ----------------- OBSERVABLES -----------------
  final notes = <Notes>[].obs;
  final filteredNotes = <Notes>[].obs;
  final selectedSort = sortModified.obs;
  final currentNote = Rx<Notes?>(null);
  
  // Selection state for delete functionality
  final isSelectionMode = false.obs;
  final selectedNoteIds = <int>{}.obs;

  String _searchQuery = "";

  // ----------------- LIFECYCLE -----------------
  @override
  void onInit() {
    super.onInit();
    _initDbAndLoad();
  }

  Future<void> _initDbAndLoad() async {
    await SqlDb().db; // Ensure DB is initialized
    await loadNotes();
  }

  // ----------------- CRUD -----------------
  Future<void> loadNotes() async {
    notes.value = await SqlDb.loadNotes();
    _updateFilteredList();
  }

  Future<void> addNote(String title, String content) async {
    if (title.trim().isEmpty && content.trim().isEmpty) return;

    final now = DateTime.now();
    final note = Notes(
      title: title.trim().isEmpty ? null : title.trim(),
      note: content,
      creationDate: now,
      lastModifiedDate: now,
    );

    final id = await SqlDb.addNote(note);
    notes.add(note.copyWith(id: id));
    _updateFilteredList();
  }

  Future<void> updateNote(int id, String title, String content) async {
    final index = notes.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final updatedNote = notes[index].copyWith(
      title: title.trim().isEmpty ? null : title.trim(),
      note: content,
      lastModifiedDate: DateTime.now(),
    );

    await SqlDb.updateNote(updatedNote);
    notes[index] = updatedNote;
    _updateFilteredList();
  }

  Future<void> removeNote(int id) async {
    await SqlDb.deleteNote(id);
    notes.removeWhere((n) => n.id == id);

    // Clear currentNote if it was deleted
    if (currentNote.value?.id == id) {
      currentNote.value = null;
    }

    _updateFilteredList();
  }

  // ----------------- SELECTION & DELETE -----------------
  void enterSelectionMode(int noteId) {
    isSelectionMode.value = true;
    selectedNoteIds.clear();
    selectedNoteIds.add(noteId);
  }

  void exitSelectionMode() {
    isSelectionMode.value = false;
    selectedNoteIds.clear();
  }

  void toggleNoteSelection(int noteId) {
    if (selectedNoteIds.contains(noteId)) {
      selectedNoteIds.remove(noteId);
      // Stay in selection mode even if no notes are selected
    } else {
      selectedNoteIds.add(noteId);
    }
  }

  void selectAllNotes() {
    selectedNoteIds.clear();
    for (final note in filteredNotes) {
      if (note.id != null) {
        selectedNoteIds.add(note.id!);
      }
    }
  }

  void unselectAllNotes() {
    selectedNoteIds.clear();
  }

  bool isNoteSelected(int noteId) {
    return selectedNoteIds.contains(noteId);
  }

  bool get areAllVisibleNotesSelected {
    if (filteredNotes.isEmpty) return false;
    
    final visibleNoteIds = filteredNotes
        .where((note) => note.id != null)
        .map((note) => note.id!)
        .toSet();
    
    return visibleNoteIds.isNotEmpty && 
           visibleNoteIds.every((id) => selectedNoteIds.contains(id));
  }

  Future<void> deleteSelectedNotes() async {
    final idsToDelete = List<int>.from(selectedNoteIds);
    
    for (final id in idsToDelete) {
      await SqlDb.deleteNote(id);
      notes.removeWhere((n) => n.id == id);
      
      // Clear currentNote if it was deleted
      if (currentNote.value?.id == id) {
        currentNote.value = null;
      }
    }
    
    // Clear selected notes but stay in selection mode
    selectedNoteIds.clear();
    _updateFilteredList();
  }

  int get selectedCount => selectedNoteIds.length;

  // ----------------- STATE -----------------
  void setCurrentNote(Notes? note) {
    currentNote.value = note;
  }

  void searchNotes(String query) {
    _searchQuery = query.toLowerCase();
    _updateFilteredList();
  }

  void applySort(String sortBy) {
    selectedSort.value = sortBy;
    _updateFilteredList();
  }

  String formatDate(DateTime date) {
    return DateFormat('d/M/yyyy').format(date);
  }

  // ----------------- PRIVATE -----------------
  void _updateFilteredList() {
    // Filter
    final List<Notes> temp = _searchQuery.isEmpty
        ? List.from(notes)
        : notes.where((note) {
            final titleMatch = note.title?.toLowerCase().contains(_searchQuery) ?? false;
            final noteMatch = note.note.toLowerCase().contains(_searchQuery);
            return titleMatch || noteMatch;
          }).toList();

    // Sort
    if (selectedSort.value == sortTitle) {
      temp.sort(
        (a, b) => (a.title ?? "").toLowerCase().compareTo((b.title ?? "").toLowerCase()),
      );
    } else if (selectedSort.value == sortCreation) {
      temp.sort((a, b) => b.creationDate.compareTo(a.creationDate));
    } else if (selectedSort.value == sortModified) {
      temp.sort((a, b) => b.lastModifiedDate.compareTo(a.lastModifiedDate));
    }

    filteredNotes.assignAll(temp);
  }
}