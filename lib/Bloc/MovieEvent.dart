import 'package:equatable/equatable.dart';
import 'package:movie_app/Data/Model.dart';

abstract class MovieEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchMovies extends MovieEvent {
  final String category;

  FetchMovies(this.category);

  @override
  List<Object?> get props => [category];
}

class AddFavourite extends MovieEvent {
  final Movie movie;

  AddFavourite(this.movie);

  @override
  List<Object?> get props => [movie];
}

class RemoveFavourite extends MovieEvent {
  final Movie movie;

  RemoveFavourite(this.movie);

  @override
  List<Object?> get props => [movie];
}

class FetchFavourites extends MovieEvent {}
class FetchNowPlaying extends MovieEvent {}

class FetchUpcoming extends MovieEvent {}

