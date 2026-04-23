class Movie {
  final int id;
  final String name;
  final String summary;
  final String? imageUrl;

  Movie({
    required this.id,
    required this.name,
    required this.summary,
    this.imageUrl,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final showData = json['show'] ?? json;

    // Membersihkan tag HTML dari TVMaze API
    String cleanSummary = showData['summary'] != null
        ? showData['summary'].replaceAll(RegExp(r'<[^>]*>'), '')
        : 'Tidak ada deskripsi.';

    return Movie(
      id: showData['id'] ?? 0,
      name: showData['name'] ?? 'Judul Tidak Diketahui',
      summary: cleanSummary,
      imageUrl: showData['image'] != null ? showData['image']['medium'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'show': {
        'id': id,
        'name': name,
        'summary': summary,
        'image': imageUrl != null ? {'medium': imageUrl} : null,
      },
    };
  }
}
