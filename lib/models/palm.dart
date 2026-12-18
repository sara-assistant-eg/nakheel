import 'order.dart';

class PalmEvent {
  const PalmEvent({required this.title, required this.note, required this.at, this.kind = 'note'});

  final String title;
  final String note;
  final DateTime at;
  final String kind; // diagnosis | treatment | note

  Map<String, dynamic> toJson() =>
      {'title': title, 'note': note, 'at': at.toIso8601String(), 'kind': kind};

  static PalmEvent fromJson(Map<String, dynamic> j) => PalmEvent(
        title: j['title'] as String,
        note: (j['note'] ?? '') as String,
        at: DateTime.tryParse(j['at'] as String) ?? DateTime.now(),
        kind: (j['kind'] ?? 'note') as String,
      );
}

/// نخلة في ملف المزارع — بتفضل موجودة بعد ما التطبيق يتقفل.
class Palm {
  Palm({
    required this.id,
    required this.name,
    required this.variety,
    required this.plot,
    required this.createdAt,
    this.health = 100,
    List<PalmEvent>? events,
  }) : events = events ?? [];

  final String id;
  final String name;
  final String variety;
  final String plot;
  final DateTime createdAt;
  int health;
  final List<PalmEvent> events;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'variety': variety,
        'plot': plot,
        'createdAt': createdAt.toIso8601String(),
        'health': health,
        'events': events.map((e) => e.toJson()).toList(),
      };

  static Palm fromJson(Map<String, dynamic> j) => Palm(
        id: j['id'] as String,
        name: j['name'] as String,
        variety: (j['variety'] ?? '') as String,
        plot: (j['plot'] ?? '') as String,
        createdAt: DateTime.tryParse(j['createdAt'] as String) ?? DateTime.now(),
        health: (j['health'] as num?)?.toInt() ?? 100,
        events: (j['events'] as List? ?? const [])
            .map((e) => PalmEvent.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
