import 'package:flutter_bloc/flutter_bloc.dart';
import 'filtering_state.dart';
class FilteringCubit extends Cubit<FilteringState> {
  FilteringCubit() : super( FilteringSuccessState());

  void filterSearch({
    double? minPrice,
    double? maxPrice,
    String? neighborhood,
    double? minArea,
    int? rooms,
    int? bathrooms,
    List<String>? features,
  }) async {
    try {
      emit((state as FilteringSuccessState).copyWith(
        minPrice: minPrice,
        maxPrice: maxPrice,
        neighborhood: neighborhood,
        minArea: minArea,
        rooms: rooms,
        bathrooms: bathrooms,
        features: features,
      ));
    } catch (e) {
      emit(const FilteringErrorState(message: "Error in filtering"));
    }
  }

  void setMinPrice(double? value) {
    emit((state as FilteringSuccessState).copyWith(minPrice: value));
  }

  void setMaxPrice(double? value) {
    emit((state as FilteringSuccessState).copyWith(maxPrice: value));
  }

  void setNeighborhood(String? value) {
    emit((state as FilteringSuccessState).copyWith(neighborhood: value));
  }

  void setArea(double? value) {
    emit((state as FilteringSuccessState).copyWith(minArea: value));
  }

  void setRooms(int? value) {
    emit((state as FilteringSuccessState).copyWith(rooms: value));
  }

  void setBathrooms(int? value) {
    emit((state as FilteringSuccessState).copyWith(bathrooms: value));
  }

  void toggleFeature(String feature) {
    final currentState = state as FilteringSuccessState;
    final features = List<String>.from(currentState.features);
    if (features.contains(feature)) {
      features.remove(feature);
    } else {
      features.add(feature);
    }
    emit(currentState.copyWith(features: features));
  }
}

