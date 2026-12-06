class Artist {
  const Artist({
    required this.id,
    required this.name,
    this.country,
    this.type,
    this.disambiguation,
  });

  final String id;
  final String name;
  final String? country;
  final String? type;
  final String? disambiguation;

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    country: json['country']?.toString(),
    type: json['type']?.toString(),
    disambiguation: json['disambiguation']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'country': country,
    'type': type,
    'disambiguation': disambiguation,
  };
}

class ReleaseGroup {
  const ReleaseGroup({
    required this.id,
    required this.title,
    this.firstReleaseDate,
    this.primaryType,
  });

  final String id;
  final String title;
  final String? firstReleaseDate;
  final String? primaryType;

  factory ReleaseGroup.fromJson(Map<String, dynamic> json) => ReleaseGroup(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? '').toString(),
    firstReleaseDate: json['first-release-date']?.toString(),
    primaryType: json['primary-type']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'first-release-date': firstReleaseDate,
    'primary-type': primaryType,
  };
}

class Track {
  const Track({
    required this.number,
    required this.title,
    this.lengthMs,
  });

  final String number;
  final String title;
  final int? lengthMs;

  factory Track.fromJson(Map<String, dynamic> json) => Track(
    number: json['number']?.toString() ?? '-',
    title: json['title']?.toString() ?? 'Tanpa judul',
    lengthMs: json['length'] is int ? json['length'] as int : null,
  );

  String get duration {
    if (lengthMs == null) return '';
    final seconds = lengthMs! ~/ 1000;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}

class AlbumDetail {
  const AlbumDetail({
    required this.album,
    required this.tracks,
    this.releaseDate,
    this.label,
  });

  final ReleaseGroup album;
  final List<Track> tracks;
  final String? releaseDate;
  final String? label;

  String get totalDuration {
    var totalMs = 0;
    var hasLength = false;
    for (final track in tracks) {
      if (track.lengthMs != null) {
        totalMs += track.lengthMs!;
        hasLength = true;
      }
    }
    if (!hasLength) return '';
    final totalSeconds = totalMs ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
