import 'package:apartment_booking_application/cubits/resulte_search/resulte_search_state.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/models/filter_model.dart';
import 'package:apartment_booking_application/services/apartmentSearch.dart';
import 'package:apartment_booking_application/services/filter_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class SearchCubit extends Cubit<SearchState> {
  final SearchService searchService;
  final FilterService filterService = FilterService();

  FilterModel _currentFilters = FilterModel.empty();
  List<ApartmentModel> _originalResults = [];
  String _currentSearch = '';
  bool _hasInitialSearch = false;

  SearchCubit(this.searchService) : super(SearchInitialState());

  Future<void> search(String city) async {
    String cleanCity = city.trim();

    if (cleanCity.isEmpty) {
      return;
    }

    print('🔍 بدء البحث عن: "$cleanCity"');
    emit(SearchLoadingState());

    _currentSearch = cleanCity;

    try {
      final results = await searchService.searchByCity(cleanCity);

      _originalResults = List.from(results);
      _currentFilters = FilterModel.empty();
      _hasInitialSearch = true;

      if (results.isEmpty) {
        emit(SearchEmptyState(searchQuery: cleanCity));
        print('⚠️ لا توجد نتائج لـ "$cleanCity"');
      } else {
        emit(SearchSuccessState(
          results: results,
          searchQuery: cleanCity,
          filters: FilterModel.empty(),
        ));
        print(' ${results.length} ');
      }
    } catch (e) {
      emit(SearchErrorState(message: e.toString()));
    }
  }

  void applyFilters(FilterModel filters) {
    if (!_hasInitialSearch || _originalResults.isEmpty) {
      return;
    }

    print('${_originalResults.length}');

    _currentFilters = filters;

    final filteredResults = filterService.filterApartments(
      apartments: _originalResults,
      filters: filters,
    );

    emit(SearchSuccessState(
      results: filteredResults,
      searchQuery: _currentSearch,
      filters: filters,
    ));

    print('${filteredResults.length}');
  }

  void clearFilters() {
    if (!_hasInitialSearch || _originalResults.isEmpty) {
      return;
    }

    print(' ${_originalResults.length} ');

    _currentFilters = FilterModel.empty();

    emit(SearchSuccessState(
      results: _originalResults,
      searchQuery: _currentSearch,
      filters: FilterModel.empty(),
    ));
  }

  void clearSearch() {

    _currentSearch = '';
    _originalResults.clear();
    _currentFilters = FilterModel.empty();
    _hasInitialSearch = false;

    emit(SearchInitialState());
  }

  FilterModel get currentFilters => _currentFilters;
}

























