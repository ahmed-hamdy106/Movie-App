import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/Bloc/MovieBloc.dart';
import 'package:movie_app/Bloc/MovieEvent.dart';
import 'package:movie_app/Bloc/MovieState.dart';
import 'package:movie_app/Screens/Widgets/MovieList.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Movies'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (String category) {
              _onCategorySelected(context, category);
            },
            itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'popular',
                child: Text('Most Popular'),
              ),
              const PopupMenuItem<String>(
                value: 'top_rated',
                child: Text('Highest Rated'),
              ),
              const PopupMenuItem<String>(
                value: 'favourites',
                child: Text('Favourites'),
              ),
              const PopupMenuItem<String>(
                value: 'now_playing',
                child: Text('Now Playing'),
              ),
              const PopupMenuItem<String>(
                value: 'upcoming',
                child: Text('Upcoming'),
              ),
            ],
          )
        ],

      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<MovieBloc, MovieState>(
              builder: (context, state) {
                if (state is MovieLoading) {
                  return Center(child: CircularProgressIndicator());
                } else if (state is MovieLoaded) {
                  return MovieList(state.movies); // Show movies in a grid view
                } else if (state is MovieError) {
                  return Center(child: Text(state.message));
                } else {
                  return Container();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // Method to handle category selection from Popup Menu
  void _onCategorySelected(BuildContext context, String category) {
    if (category == 'popular') {
      context.read<MovieBloc>().add(FetchMovies('popular'));
    } else if (category == 'top_rated') {
      context.read<MovieBloc>().add(FetchMovies('top_rated'));
    } else if (category == 'favourites') {
      context.read<MovieBloc>().add(FetchFavourites());
    } else if (category == 'now_playing') {
      context.read<MovieBloc>().add(FetchNowPlaying());
    } else if (category == 'upcoming') {
      context.read<MovieBloc>().add(FetchUpcoming());
    }
  }
}
