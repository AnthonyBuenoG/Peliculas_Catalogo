
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller =
      TextEditingController();

  Timer? _debounce;
  String _query = '';

  void _search(String value) {
    _debounce?.cancel();

    setState(() {
      _query = value.trim();
    });

    if (_query.isEmpty) {
      context.read<MovieProvider>().searchMovies('');
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 500),
      () {
        if (!mounted) return;

        context.read<MovieProvider>().searchMovies(value);
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar películas'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Escribe el nombre de una película',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    _search('');
                  },
                ),
                filled: true,
                fillColor: const Color(0xFF202027),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildResults(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(MovieProvider provider) {
    if (_query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_filter_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text('Encuentra tu próxima película favorita'),
          ],
        ),
      );
    }

    if (provider.isSearching || (_debounce?.isActive ?? false)) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.redAccent,
        ),
      );
    }

    if (provider.searchError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.searchError!),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                provider.searchMovies(_query);
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (provider.searchResults.isEmpty) {
      return const Center(
        child: Text('No se encontraron películas'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.searchResults.length,
      separatorBuilder: (_, index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (context, index) {
        final movie = provider.searchResults[index];

        return Card(
          color: const Color(0xFF202027),
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                movie.posterUrl,
                width: 50,
                height: 75,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) {
                  return const SizedBox(
                    width: 50,
                    child: Icon(Icons.movie),
                  );
                },
              ),
            ),
            title: Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '⭐ ${movie.voteAverage.toStringAsFixed(1)}'
              '  |  ${movie.releaseDate}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(movie: movie),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
