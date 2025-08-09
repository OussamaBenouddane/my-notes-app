class Notes {
  int? id;
  String? title;
  String note;
  DateTime creationDate;
  DateTime lastModifiedDate;

  Notes({
    this.id,
    this.title,
    required this.note,
    required this.creationDate,
    required this.lastModifiedDate,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'note': note,
      'creation_date': creationDate.toIso8601String(),
      'last_modified_date': lastModifiedDate.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Notes.fromMap(Map<String, dynamic> map) => Notes(
        id: map['id'],
        title: map['title'],
        note: map['note'],
        creationDate: DateTime.parse(map['creation_date']),
        lastModifiedDate: DateTime.parse(map['last_modified_date']),
      );

  Notes copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? creationDate,
    DateTime? lastModifiedDate,
  }) {
    return Notes(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      creationDate: creationDate ?? this.creationDate,
      lastModifiedDate: lastModifiedDate ?? this.lastModifiedDate,
    );
  }
}
