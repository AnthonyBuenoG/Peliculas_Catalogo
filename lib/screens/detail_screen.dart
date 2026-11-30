
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/movie_provider.dart';

class DetailScreen extends StatelessWidget {
  final Movie movie;

  const DetailScreen({
    super.key,
    required this.movie,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final isFavorite = provider.isFavorite(movie.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles'),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.redAccent,
            ),
            onPressed: () {
              provider.toggleFavorite(movie);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  movie.posterUrl,
                  height: 340,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stackTrace) {
                    return Container(
                      height: 340,
                      width: 220,
                      color: Colors.grey.shade900,
                      child: const Icon(Icons.movie, size: 80),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              movie.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 20,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 6),
                    Text(
                      '${movie.voteAverage.toStringAsFixed(1)} / 10',
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month),
                    const SizedBox(width: 6),
                    Text(
                      movie.releaseDate.isEmpty
                          ? 'Sin fecha'
                          : movie.releaseDate,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Sinopsis',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              movie.overview.isEmpty
                  ? 'Sinopsis no disponible.'
                  : movie.overview,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text(
                  isFavorite
                      ? 'Eliminar de favoritos'
                      : 'Agregar a favoritos',
                ),
                onPressed: () {
                  provider.toggleFavorite(movie);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
