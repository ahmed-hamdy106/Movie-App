import 'package:flutter/material.dart';
import 'package:movie_app/Data/Model.dart';
import 'package:movie_app/data/service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';  // Import url_launcher

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  MovieDetailScreen(this.movie);

  @override
  _MovieDetailScreenState createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    final favorites = await MovieService().fetchFavourites();
    setState(() {
      isFavorite = favorites.any((fav) => fav.id == widget.movie.id);
    });
  }

  void _toggleFavorite() async {
    if (isFavorite) {
      await MovieService().removeFavourite(widget.movie);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.movie.title} removed from favorites')),
      );
    } else {
      await MovieService().addFavourite(widget.movie);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.movie.title} added to favorites')),
      );
    }
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  Future<void> _openTrailer() async {
    try {
      final trailerKey = await MovieService().fetchTrailer(widget.movie.id);

      if (trailerKey != null && trailerKey.isNotEmpty) {
        // Deep link to the YouTube app
        final youtubeAppUrl = Uri.parse('https://www.youtube.com/watch?v=$trailerKey');  // For YouTube app
        // Web fallback if the app is not available
        final youtubeWebUrl = Uri.parse('https://www.youtube.com/watch?v=$trailerKey');

        // Attempt to open the YouTube app first
        if (!await canLaunchUrl((youtubeAppUrl))) {
          await launchUrl(youtubeAppUrl, mode: LaunchMode.externalApplication);
        }
        // Fallback to the browser if YouTube app is not available
        else if (!await canLaunchUrl(youtubeWebUrl)) {
          await launchUrl(youtubeWebUrl, mode: LaunchMode.externalApplication);
        }
      else {
          throw 'Could not launch YouTube trailer';
        }
      } else  {
        throw 'No trailer found for this movie.';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open trailer: $e')),
      );
    }
  }

  Future<void> _shareMovie() async {
    try {
      final trailerKey = await MovieService().fetchTrailer(widget.movie.id);
      final youtubeUrl = 'https://www.youtube.com/watch?v=$trailerKey';
      Share.share(
        'Check out this movie:\n\nTitle: ${widget.movie.title}\n\nDescription: ${widget.movie.overview}\n\nWatch the trailer here: $youtubeUrl',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share movie details: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareMovie,
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Hero(
                  tag: 'moviePoster-${widget.movie.id}',
                  child: Image.network(
                    'https://image.tmdb.org/t/p/w500${widget.movie.posterPath}',
                    fit: BoxFit.cover,
                    height: 400,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: _openTrailer,  // Open YouTube trailer
                    child: const Text('Watch Trailer'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.movie.title,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(widget.movie.overview),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 370,
            right: 16,
            child: FloatingActionButton(
              onPressed: _toggleFavorite,
              child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            ),
          ),
        ],
      ),
    );
  }
}
