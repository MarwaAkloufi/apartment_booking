import '../../models/apartment_model.dart';
abstract class FilteringState {
  final double? minPrice;
  final double? maxPrice;
  final String? neighborhood;
  final double? minArea;
  final int? rooms;
  final int? bathrooms;
  final List<String> features;

  const FilteringState({
    this.minPrice,
    this.maxPrice,
    this.neighborhood,
    this.minArea,
    this.rooms,
    this.bathrooms,
    this.features = const [],
  });
}

class FilteringInitialState extends FilteringState {
  const FilteringInitialState() : super(features: const []);
}

class FilteringLoadingState extends FilteringState {
  const FilteringLoadingState();
}

class FilteringErrorState extends FilteringState {
  final String? message;
  const FilteringErrorState({this.message});
}

class FilteringSuccessState extends FilteringState {
  final List<ApartmentModel>? apartments;

  const FilteringSuccessState({
    this.apartments,
    double? minPrice,
    double? maxPrice,
    String? neighborhood,
    double? minArea,
    int? rooms,
    int? bathrooms,
    List<String> features = const [],
  }) : super(
    minPrice: minPrice,
    maxPrice: maxPrice,
    neighborhood: neighborhood,
    minArea: minArea,
    rooms: rooms,
    bathrooms: bathrooms,
    features: features,
  );

  FilteringSuccessState copyWith({
    double? minPrice,
    double? maxPrice,
    String? neighborhood,
    double? minArea,
    int? rooms,
    int? bathrooms,
    List<String>? features,
    List<ApartmentModel>? apartments,
  }) {
    return FilteringSuccessState(
      apartments: apartments ?? this.apartments,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      neighborhood: neighborhood ?? this.neighborhood,
      minArea: minArea ?? this.minArea,
      rooms: rooms ?? this.rooms,
      bathrooms: bathrooms ?? this.bathrooms,
      features: features ?? this.features,
    );
  }
}
