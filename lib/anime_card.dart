
import 'package:flutter/material.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/favorites_service.dart';

class AnimeCard extends StatefulWidget {
  final Anime anime;

  const AnimeCard({
    super.key,
    required this.anime,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  @override
  void initState() {
    super.initState();
    favoritesController.addListener(_updateFavorite);
  }

  void _updateFavorite() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    favoritesController.removeListener(_updateFavorite);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final isFavorite = favoritesController.isFavorite(anime.id);

    return Container(
      width: height / 4,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.onPrimary,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Image.network(
                anime.image,
                fit: BoxFit.fill,
                width: width / 4,
                height: height / 4,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (context, object, trace) {
                  return Container(
                    width: width / 4,
                    height: height / 4,
                    color: Colors.grey,
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(3),
                  ),
                  onPressed: () async {
                    await favoritesController.toggleFavorite(anime.id);
                  },
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.red),
                    color: Colors.red,
                  ),
                  child: Text(
                    anime.rating,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(anime.name),
          Text(
            anime.desc,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
