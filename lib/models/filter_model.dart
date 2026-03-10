class FilterModel {
  final double? minPrice;
  final double? maxPrice;
  final String? neighborhood;
  final double? minArea;
  final int? minRooms;
  final int? minBathrooms;
  final List<String> features;

  FilterModel({
    this.minPrice,
    this.maxPrice,
    this.neighborhood,
    this.minArea,
    this.minRooms,
    this.minBathrooms,
    List<String>? features,
  }) : features = features ?? [];

  bool get hasFilters {
    return minPrice != null ||
        maxPrice != null ||
        neighborhood != null ||
        minArea != null ||
        minRooms != null ||
        minBathrooms != null ||
        features.isNotEmpty;
  }

  static FilterModel empty() {
    return FilterModel();
  }

  FilterModel copyWith({
    double? minPrice,
    double? maxPrice,
    String? neighborhood,
    double? minArea,
    int? minRooms,
    int? minBathrooms,
    List<String>? features,
  }) {
    return FilterModel(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      neighborhood: neighborhood ?? this.neighborhood,
      minArea: minArea ?? this.minArea,
      minRooms: minRooms ?? this.minRooms,
      minBathrooms: minBathrooms ?? this.minBathrooms,
      features: features ?? this.features,
    );
  }

  @override
  String toString() {
    return 'FilterModel('
        'minPrice: $minPrice, '
        'maxPrice: $maxPrice, '
        'neighborhood: $neighborhood, '
        'minArea: $minArea, '
        'minRooms: $minRooms, '
        'minBathrooms: $minBathrooms, '
        'features: $features)';
  }
}