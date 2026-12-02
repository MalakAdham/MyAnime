
class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    required this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data['attributes'];

    // A malformed anime should be rejected.
    if (attributes is! Map) {
      throw const FormatException('Invalid anime attributes');
    }

    final id = data['id'];

    if (id == null || id.toString().trim().isEmpty) {
      throw const FormatException('Anime ID is missing');
    }

    final cover = attributes['coverImage'];
    final poster = attributes['posterImage'];

    final coverUrl = cover is Map ? cover['original'] : null;
    final posterUrl = poster is Map ? poster['medium'] : null;

    final image =
        (coverUrl is String && coverUrl.trim().isNotEmpty)
            ? coverUrl
            : (posterUrl is String && posterUrl.trim().isNotEmpty)
                ? posterUrl
                : 'https://placehold.co/600x900?text=No+Image';

    final rawEpisodeCount = attributes['episodeCount'];

    final rawDescription = attributes['synopsis']?.toString();
    final rawRating = attributes['averageRating']?.toString();

    return Anime(
      id: id.toString(),
      name: attributes['canonicalTitle']?.toString() ?? 'N/A',
      desc: (rawDescription?.trim().isNotEmpty ?? false)
          ? rawDescription!
          : 'No description',
      image: image,
      rating: (rawRating?.trim().isNotEmpty ?? false)
          ? rawRating!
          : 'N/A',
      episodeCount: rawEpisodeCount is num
          ? rawEpisodeCount.toInt()
          : null,
    );
  }
}
