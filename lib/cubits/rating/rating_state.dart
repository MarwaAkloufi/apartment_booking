sealed class RatingState {}

final class RatingInitial extends RatingState {}
final class RatingLoading extends RatingState {}
final class RatingSuccess extends RatingState {

}
final class RatingFailure extends RatingState {
  final String errMessage;

  RatingFailure(this.errMessage);
}