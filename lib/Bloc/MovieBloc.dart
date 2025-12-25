import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/Bloc/MovieEvent.dart';
import 'package:movie_app/Bloc/MovieState.dart';

import 'package:movie_app/data/service.dart';

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieService movieService;

  MovieBloc(this.movieService) : super(MovieLoading()) {
    on<FetchMovies>((event, emit) async {
      try {
        final movies = event.category == 'favourites'
            ? await movieService.fetchFavourites()
            : await movieService.fetchMovies(event.category);
        emit(MovieLoaded(movies));
      } catch (e) {
        emit(MovieError(e.toString()));
      }
    });

    on<AddFavourite>((event, emit) async {
      await movieService.addFavourite(event.movie);
      final favourites = await movieService.fetchFavourites();
      emit(MovieLoaded(favourites));
    });

    on<RemoveFavourite>((event, emit) async {
      await movieService.removeFavourite(event.movie);
      final favourites = await movieService.fetchFavourites();
      emit(MovieLoaded(favourites));
    });

    on<FetchFavourites>((event, emit) async {
      try {
        final favourites = await movieService.fetchFavourites();
        emit(MovieLoaded(favourites));
      } catch (e) {
        emit(MovieError(e.toString()));
      }
    });
    on<FetchNowPlaying>((event, emit) async {
      try {
        final movies = await movieService.fetchMovies('now_playing');
        emit(MovieLoaded(movies));
      } catch (e) {
        emit(MovieError(e.toString()));
      }
    });

    on<FetchUpcoming>((event, emit) async {
      try {
        final movies = await movieService.fetchMovies('upcoming');
        emit(MovieLoaded(movies));
      } catch (e) {
        emit(MovieError(e.toString()));
      }
    });

  }
}
