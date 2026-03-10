import 'package:apartment_booking_application/cubits/home_cubit/home_cubit.dart';
import 'package:apartment_booking_application/cubits/home_cubit/home_state.dart';
import 'package:apartment_booking_application/pages/result_search_page.dart';
import 'package:apartment_booking_application/pages/setting.dart';
import 'package:apartment_booking_application/pages/test_firestore_page.dart';
import 'package:apartment_booking_application/widgets/custom_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/map_cubit/map_cubit.dart';
import '../owner/dash_board_screen.dart';
import '../profile/profile_screen.dart';
import '../services/user_service2.dart';
import '../widgets/card_container.dart';
import 'Inbox_screen.dart';
import 'explore_page.dart';
import 'map_page.dart';
import 'my_favorites.dart';
import 'my_reservations.dart';
class HomePage extends StatelessWidget {
static String id='HomePage';
bool inAsyncCall=false;
 Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[100],
        title: Text('Available apartments',
          style: TextStyle(fontWeight: FontWeight.w800,fontSize: 22,color: Colors.black),),
      ),
      body:  Padding(
    padding: EdgeInsets.only(left: 16, right: 16, top: 30),
    child: BlocConsumer<HomeCubit, HomeState>(
    listener: (context, state) {
    if (state is HomeErrorState) {
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: ${state.message}'))
    );
    }
    },
    builder: (context, state) {
    if (state is HomeInitialState){
    WidgetsBinding.instance.addPostFrameCallback((_) {
    BlocProvider.of<HomeCubit>(context).loadHomeSections();
    }
    );
    }
    if (state is HomeLoadingState) {
    return Center(child: CircularProgressIndicator());
    }

    if (state is HomeErrorState) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 50, color: Colors.red),
            SizedBox(height: 16),
            Text('Error ${state.message}'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                BlocProvider.of<HomeCubit>(context).loadHomeSections();
              },
              child: Text('إعادة المحاولة'),
            ),
          ],),);
    }

      if (state is HomeSuccessState) {
        return SingleChildScrollView(
      child: Column(
          children: [
          ListView.builder(
         shrinkWrap: true,
         physics: NeverScrollableScrollPhysics(),
          itemCount: state.sections.length,
          itemBuilder: (context, sectionIndex) {
            final section = state.sections[sectionIndex];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 6),
                SizedBox(
                  height: 193,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: section.apartments.length,
                    itemBuilder: (context, apartmentIndex) {
                      final apartment = section.apartments[apartmentIndex];
                      print('الشقة${apartment.id}');
                      print('السعر${apartment.pricePerMonth}');
                      print('${apartment.description}الوصف');
                      print('${apartment.city}المدينة');

                      return Padding(padding: EdgeInsets.only(right: 8),
                        child:SizedBox(
                            width: 280,
                            child: CustomCard(apartmentModel: apartment),
                          ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 20),
              ],
            );
          },
        ),

          ////////////////////////
            SizedBox(height: 16),
            ScrollbarTheme(
              data: ScrollbarThemeData(
                thickness: WidgetStateProperty.all(3),
                thumbColor: WidgetStateProperty.all(Colors.blue),
                trackColor: WidgetStateProperty.all(Colors.blue[100]),
              ),
              child: Scrollbar(
                // thumbVisibility:,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      CardContainer(icon: Icons.home, label: 'Home', routeName: HomePage.id),
                      SizedBox(width: 16),
                      CardContainer(
                        icon: Icons.explore,
                        label: 'Explore',
                        routeName: ExplorePage.id,
                        isSelected: true,
                      ),
                      SizedBox(width: 16),
                      CardContainer(
                        icon: Icons.person,
                        label: 'Profile',
                        routeName: UserProfileScreen.id,
                      ),


                      SizedBox(width: 16),
                      ///////////////////////////////////////////////////////////////////
                      CardContainer(
                        icon: Icons.inbox,
                        label: 'Inbox',
                        routeName: InboxScreen.id,
                      ),
                      SizedBox(width: 16),

                      CardContainer(
                        icon: Icons.dashboard,
                        label: 'Owner',
                        routeName: DashBordScreen.id,
                        onTap: () async {
                          final user = await UserService2.getCurrentUser();
                          final userRole = user["role"];

                          if (userRole == "owner") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => DashBordScreen()),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("❌ غير مسموح، هذه الواجهة خاصة بالمالك"),
                              ),
                            );
                          }
                        },
                      ),

                      ///////////////////////////////////////////////////////
                      SizedBox(width: 16),

                      CardContainer(icon: Icons.ice_skating, label: 'setting', routeName: Setting.id),

                      SizedBox(width: 16),

                      CardContainer(
                        icon: Icons.favorite_border,
                        label: 'Saved',
                        routeName: FavoritesPage.id,
                      ),
                      SizedBox(width: 16),
                      CardContainer(
                        icon: Icons.table_chart,
                        label: 'MyBookings',
                        routeName: MyReservations.id,
                      ),
                      SizedBox(width: 16),

                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 17),/*
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationTestPage()),
                );
              },
              child: Text(',,'),
            ),*/
          ],
      ),
        );







            /////////////////////
      SizedBox(height: 17,);

    // ]));
 }


    // الحالة الابتدائية
    return Container(

    );
    },
    ),
    ),
    );
  }
}


