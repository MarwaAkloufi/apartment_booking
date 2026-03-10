import 'package:apartment_booking_application/cubits/resulte_search/resulte_search_cubit.dart';
import 'package:apartment_booking_application/cubits/resulte_search/resulte_search_state.dart';
import 'package:apartment_booking_application/widgets/card_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/add_button_sheet.dart';

class ResultSearchPage extends StatelessWidget {
  static String id = 'ResultSearchPage';
  final String searchCity;

  ResultSearchPage({required this.searchCity});

  @override
  Widget build(BuildContext context) {
    // ◀️ البحث عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<SearchCubit>().state;
      if (state is SearchInitialState ||
          (state is SearchSuccessState && state.searchQuery != searchCity)) {
        print('🔄 Search to: $searchCity');
        context.read<SearchCubit>().search(searchCity);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Result $searchCity',style: TextStyle(color: Colors.black,fontWeight: FontWeight.w500),),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back),
        ),
        backgroundColor: Colors.blue[200],
      ),
      body:Padding(padding: EdgeInsets.all(14),
     child:  BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          print('🔄 حالة البحث: ${state.runtimeType}');

          if (state is SearchLoadingState) {
            return Center(child: CircularProgressIndicator());
          }

          if (state is SearchErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 50),
                  SizedBox(height: 16),
                  Text('حدث خطأ: ${state.message}'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<SearchCubit>().search(searchCity),
                    child: Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (state is SearchEmptyState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text('Not found result$searchCity"'),
                ],
              ),
            );
          }

          if (state is SearchSuccessState) {
            final results = state.results;
            final hasFilters = state.filters.hasFilters;

            return Column(
              children: [
                // ◀️ مؤشر النتائج
                Container(
                  padding: EdgeInsets.all(12),
                  margin: EdgeInsets.only(bottom: 16),
                  color: Colors.grey[100],
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.blue),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Result Search to: "${state.searchQuery}"',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '${results.length} apartment ${hasFilters ? '(filtering)' : ''}',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      if (hasFilters)
                        TextButton(
                          onPressed: () => context.read<SearchCubit>().clearFilters(),
  child: Text('Un Filtering', style: TextStyle(fontSize: 12)),
   ),
],
),
),

// ◀️ قائمة النتائج
Expanded(
child: results.isEmpty
? Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(Icons.filter_alt_off, size: 60, color: Colors.grey[400]),
SizedBox(height: 16),
Text('Not found result application filtering'),
SizedBox(height: 16),
ElevatedButton(
onPressed: () => context.read<SearchCubit>().clearFilters(),
child: Text('Un Filtering'),
),
],
),
)
    : ListView.builder(
itemCount: results.length,
itemBuilder: (context, index) {
return CardSearch(apartmentModel: results[index]);
},
),
),

// ◀️ زر الفلترة
Container(
margin: EdgeInsets.only(top: 16),
child: ElevatedButton.icon(
icon: Icon(Icons.filter_alt),
label: Text(hasFilters ? 'Filtering is activated' : 'filtering result'),
onPressed: () {
showModalBottomSheet(
context: context,
isScrollControlled: true,
builder: (context) {
  return Container(
    height: 500,
    child: AddButtonSheet(),
  );
});
          }   ,
style: ElevatedButton.styleFrom(
minimumSize: Size(double.infinity, 55),
backgroundColor: hasFilters ? Colors.orange : Colors.blue,
),
),
),
],
);
}

// ◀️ الحالة الابتدائية
return Center(child: CircularProgressIndicator());
},
),
));
}
}








