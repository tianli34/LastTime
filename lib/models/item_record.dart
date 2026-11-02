import '../utils/dates.dart';

class ItemRecord {
  const ItemRecord({
    this.id,
    required this.itemId,
    required this.date,
    this.note,
    this.cost,
    this.location,
    this.photoBase64,
    this.rating,
    required this.createdAt,
  });

  final int? id;
  final int itemId;
  final DateTime date;
  final String? note;
  final double? cost;
  final String? location;
  final String? photoBase64;
  final int? rating;
  final DateTime createdAt;

  ItemRecord copyWith({
    int? id,
    int? itemId,
    DateTime? date,
    String? note,
    double? cost,
    String? location,
    String? photoBase64,
    int? rating,
    DateTime? createdAt,
  }) {
    return ItemRecord(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      date: date ?? this.date,
      note: note ?? this.note,
      cost: cost ?? this.cost,
      location: location ?? this.location,
      photoBase64: photoBase64 ?? this.photoBase64,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'item_id': itemId,
      'date': isoDate(date),
      'note': note,
      'cost': cost,
      'location': location,
      'photo': photoBase64,
      'rating': rating,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ItemRecord.fromMap(Map<String, Object?> map) {
    return ItemRecord(
      id: map['id'] as int?,
      itemId: map['item_id'] as int,
      date: parseIsoDate(map['date'] as String),
      note: map['note'] as String?,
      cost: (map['cost'] as num?)?.toDouble(),
      location: map['location'] as String?,
      photoBase64: map['photo'] as String?,
      rating: map['rating'] as int?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
    );
  }
}
