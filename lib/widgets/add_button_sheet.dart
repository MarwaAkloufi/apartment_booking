import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apartment_booking_application/widgets/custom_text_filed.dart';
import '../cubits/filtering_cubit/filtering_cubit.dart';
import '../cubits/resulte_search/resulte_search_cubit.dart';
import '../cubits/resulte_search/resulte_search_state.dart';
import '../models/filter_model.dart';

class AddButtonSheet extends StatefulWidget {
  const AddButtonSheet({super.key});

  @override
  State<AddButtonSheet> createState() => _AddButtonSheetState();
}

class _AddButtonSheetState extends State<AddButtonSheet> {
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController neighborhoodController = TextEditingController();

  int? selectedRooms;
  int? selectedBathrooms;
  List<String> selectedFeatures = [];
  List<String> availableFeatures = [
    'Balcony',
    'Air Conditioning',
    'wifi',
    'parking',
    'heating',
    'pet friendly'
  ];

  @override
  void dispose() {
    minPriceController.dispose();
    maxPriceController.dispose();
    areaController.dispose();
    neighborhoodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            const Text(
            'Filtering option',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // ... (كل الـ Cards كما هي) ...
          // بس غيري onSubmitted:

          // ◀️◀️◀◀◀ مثال: السعر
          Card(
            color: Colors.green[50],
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.attach_money, color: Colors.green),
                  const SizedBox(width: 8),
                  const Text('price:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextFiled(
                      controller: minPriceController,
                      keyboardType: TextInputType.number,
                      onSubmitted: (value) {}, // ◀️ غيريها لـ null أو احذفيها
                      hint: 'from',
                      Maxlin: 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextFiled(
                      controller: maxPriceController,
                      keyboardType: TextInputType.number,
                      hint: 'to',
                      Maxlin: 1,
                      onSubmitted: (value) {}, // ◀️ غيريها لـ null أو احذفيها
                    ),
                  ),
                ],
              ),
            ),
          ),
          /////////////////////////////////////////////////////////////


              const SizedBox(height: 12),

              // المساحة
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.square_foot, color: Colors.blue),
                      const SizedBox(width: 8),
                      const Text('area:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextFiled(
                          controller: areaController,
                          keyboardType: TextInputType.number,
                          Maxlin: 1,hint: 'area',
                          onSubmitted: (value) {
                            context.read<FilteringCubit>().setArea(double.tryParse(value));
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // الحي
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 8),
                      const Text('neighborhood:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextFiled(
                          controller: neighborhoodController,
                          hint: 'Neighborhood name',Maxlin: 1,
                          onSubmitted: (value) {
                            context.read<FilteringCubit>().setNeighborhood(value);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),






              ///////////////////////////////////////////////////

          // ◀️◀️◀◀◀ الغرف والحمامات (بدون cubit)
          Card(
              color: Colors.indigo[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                    children: [
                Expanded(
                child: DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.bed, color: Colors.indigo),
                labelText: 'rooms number',
                border: OutlineInputBorder(),
              ),
              value: selectedRooms,
              items: [
              DropdownMenuItem(value: null, child: Text('Any')),
          ...List.generate(6, (index) => DropdownMenuItem(
      value: index + 1,
            child: Text('${index + 1}+'),
          )),
              ],
                  onChanged: (value) {
                    setState(() {
                      selectedRooms = value;
                    });
                  },
                ),
                ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.bathtub, color: Colors.teal),
                            labelText: 'bathroom number',
                            border: OutlineInputBorder(),
                          ),
                          value: selectedBathrooms,
                          items: [
                            DropdownMenuItem(value: null, child: Text('Any')),
                            ...List.generate(6, (index) => DropdownMenuItem(
                              value: index + 1,
                              child: Text('${index + 1}+'),
                            )),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedBathrooms = value;
                            });
                          },
                        ),
                      ),
                    ],
                ),
              ),
          ),

          // ◀️◀️◀◀◀ الميزات (بدون cubit)
          Card(
            color: Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Extra features:', style: TextStyle(fontWeight: FontWeight.bold)),

                  // ◀️ استخدمي CheckboxListTile مع setState
                  for (var feature in availableFeatures)
                    CheckboxListTile(
                      secondary: Icon(_getFeatureIcon(feature)),
                      title: Text(feature),
                      value: selectedFeatures.contains(feature),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selectedFeatures.add(feature);
                          } else {
                            selectedFeatures.remove(feature);
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ◀️◀️◀◀◀ زر التطبيق (مع SearchCubit فقط)
          ElevatedButton.icon(
              icon: const Icon(Icons.check_circle, color: Colors.green, size: 20),
              label: const Text('Apply filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.blue[200],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {

                  // ◀️ بناء FilterModel مباشرة
                  final filters = FilterModel(
                    minPrice: minPriceController.text.isNotEmpty
                        ? double.tryParse(minPriceController.text)
                        : null,
                    maxPrice: maxPriceController.text.isNotEmpty
                        ? double.tryParse(maxPriceController.text)
                        : null,
                    neighborhood: neighborhoodController.text.isNotEmpty
                        ? neighborhoodController.text.trim() // ◀️◀️◀️ أضفي trim هنا
                        : null,
                    minArea: areaController.text.isNotEmpty
                        ? double.tryParse(areaController.text)
                        : null,
                    minRooms: selectedRooms,
                    minBathrooms: selectedBathrooms,
                    features: selectedFeatures,
                  );

                  print('🎯 تطبيق الفلترة: $filters');

                  // ◀️◀️◀️ تحقق إذا كان الكيوبت جاهز للفلترة
                  final cubit = context.read<SearchCubit>();
                  final state = cubit.state;

                  if (state is SearchSuccessState) {
                    print('✅ الكيوبت جاهز - تطبيق الفلترة');
                    cubit.applyFilters(filters);
                  } else {
                    print('❌ الكيوبت ليس جاهزاً للفلترة - الحالة الحالية: ${state.runtimeType}');

                    // ◀️ حاولي البحث أولاً إذا لم يكن هناك نتائج
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب البحث أولاً قبل الفلترة'))
                    );
                  }

                  // ◀️ إغلاق الـ Sheet
                  Navigator.pop(context);

              },


          ),

              SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.clear, color: Colors.red, size: 20),
                label: const Text('Clear filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  // ◀️ مسح كل الحقول
                  minPriceController.clear();
                  maxPriceController.clear();
                  areaController.clear();
                  neighborhoodController.clear();

                  setState(() {
                    selectedRooms = null;
                    selectedBathrooms = null;
                    selectedFeatures.clear();
                  });

                  // ◀️ مسح الفلترة في SearchCubit
                  BlocProvider.of<SearchCubit>(context).clearFilters();

                  // ◀️ إغلاق الـ Sheet
                  Navigator.pop(context);
                },
              ),
            ],
          ),
      ),
    );
  }

  // ◀️◀️◀◀◀ دالة للأيقونات
  IconData _getFeatureIcon(String feature) {
    switch (feature) {
      case 'Balcony': return Icons.balcony;
      case 'Air Conditioning': return Icons.ac_unit;
      case 'wifi': return Icons.wifi;
      case 'parking': return Icons.local_parking;
      case 'heating': return Icons.heat_pump;
      case 'pet friendly': return Icons.pets;
      default: return Icons.check_box;
    }
  }
}




