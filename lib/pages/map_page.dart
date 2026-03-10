import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/map_cubit/map_cubit.dart';
import '../models/apartment_model.dart';
import 'detiles_apartment.dart';

class MapPage extends StatefulWidget {
  static String id = 'MapPage';
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  LatLng _center = const LatLng(34.8021, 38.9968); // مركز سوريا
  double _zoom = 6.0;
  final MapController _mapController = MapController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<void> _loadMapData() async {
    try {
      print('🔄 تحميل بيانات الخريطة...');

      final mapCubit = context.read<MapCubit>();

      if (mapCubit.state.isEmpty) {
        await mapCubit.loadApartmentsFromApi();
      }

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      print('❌ خطأ: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خريطة الشقق'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<MapCubit, List<ApartmentModel>>(
        builder: (context, apartments) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (apartments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_outlined, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('لا توجد شقق'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadMapData,
                    child: const Text('إعادة تحميل'),
                  ),
                ],
              ),
            );
          }

          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _center,
              zoom: _zoom,
              maxZoom: 18,
              minZoom: 3,
            ),
            children: [
              // الخريطة الأساسية
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              ),

              // علامات الشقق فقط
              MarkerLayer(
                markers: _buildSimpleMarkers(apartments),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            onPressed: _zoomIn,
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.small(
            onPressed: _zoomOut,
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }

  // ========== بناء علامات بسيطة ==========
  List<Marker> _buildSimpleMarkers(List<ApartmentModel> apartments) {
    print('📍 بناء ${apartments.length} علامة...');

    return apartments.map((apartment) {
      // إذا الإحداثيات null، استخدم موقع المدينة
      double lat = apartment.latitude ?? _getDefaultLat(apartment.city);
      double lng = apartment.longitude ?? _getDefaultLng(apartment.city);

      print('  - ${apartment.city}: $lat, $lng');

      return Marker(
        point: LatLng(lat, lng),
        width: 40,
        height: 40,
        builder: (context) => GestureDetector(
          onTap: () {
            print('👉 نقر على شقة ${apartment.id}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ApartmentDetailsPage(apartmentModel: apartment),
              ),
            );
          },
          child: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40,
          ),
        ),
      );
    }).toList();
  }

  // ========== إحداثيات افتراضية للمدن ==========
  double _getDefaultLat(String city) {
    switch (city) {
      case 'دمشق': return 33.5138;
      case 'حلب': return 36.2021;
      case 'حمص': return 34.7324;
      case 'اللاذقية': return 35.5175;
      case 'طرطوس': return 34.8950;
      case 'حماة': return 35.1318;
      case 'دير الزور': return 35.3360;
      case 'الرقة': return 35.9500;
      case 'الحسكة': return 36.5000;
      case 'درعا': return 32.5170;
      default: return 33.5138;
    }
  }

  double _getDefaultLng(String city) {
    switch (city) {
      case 'دمشق': return 36.2765;
      case 'حلب': return 37.1343;
      case 'حمص': return 36.7132;
      case 'اللاذقية': return 35.7805;
      case 'طرطوس': return 35.8865;
      case 'حماة': return 36.7578;
      case 'دير الزور': return 40.1400;
      case 'الرقة': return 39.0100;
      case 'الحسكة': return 40.7450;
      case 'درعا': return 36.4810;
      default: return 36.2765;
    }
  }

  // ========== دوال التحكم ==========
  void _zoomIn() {
    setState(() {
      _zoom = (_zoom + 1).clamp(3.0, 18.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoom = (_zoom - 1).clamp(3.0, 18.0);
    });
  }
}


















