import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/models/filter_model.dart';

abstract class SearchState{}

class SearchInitialState extends SearchState{}
class SearchLoadingState extends SearchState{}
class SearchSuccessState extends SearchState{
  List<ApartmentModel> results;
  final String searchQuery;
  final FilterModel filters;
  final List<ApartmentModel>? originalResults;
  SearchSuccessState({
    required this.results,required this.searchQuery,required this.filters,this.originalResults});

}
class SearchErrorState extends SearchState{
  final String message;
  SearchErrorState ({required this.message});




}
class SearchEmptyState extends SearchState{
  final String searchQuery;
  SearchEmptyState({required this.searchQuery});
}


