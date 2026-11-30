
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis favoritos'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                '${provider.favorites.length} películas',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
      body: provider.favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 90,
                    color: Colors.redAccent,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Aún no tienes favoritos',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 30,
                    ),
                    child: Text(
                      'Agrega las películas que más te gusten '
                      'para encontrarlas aquí.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.60,
              ),
              itemCount: provider.favorites.length,
              itemBuilder: (context, index) {
                final movie = provider.favorites[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(movie: movie),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(15),
                              child: Image.network(
                                movie.posterUrl,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.shade900,
                                    child: const Icon(
                                      Icons.movie,
                                      size: 50,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: CircleAvatar(
                                backgroundColor: Colors.black87,
                                child: IconButton(
                                  tooltip: 'Eliminar favorito',
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    provider.toggleFavorite(movie);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '⭐ ${movie.voteAverage.toStringAsFixed(1)}',
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
