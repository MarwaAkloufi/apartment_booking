import 'dart:async';

import 'package:apartment_booking_application/owner/dash_board_screen.dart';
import 'package:apartment_booking_application/pages/Inbox_screen.dart';
import 'package:apartment_booking_application/pages/home_page.dart';
import 'package:apartment_booking_application/pages/my_favorites.dart';
import 'package:apartment_booking_application/pages/notification_screen.dart';
import 'package:apartment_booking_application/pages/result_search_page.dart';
import 'package:apartment_booking_application/pages/setting.dart';
import 'package:apartment_booking_application/pages/test_firestore_page.dart';
import 'package:apartment_booking_application/services/notification_service.dart';
import 'package:apartment_booking_application/services/user_service2.dart';
import 'package:apartment_booking_application/widgets/card_container.dart';
import 'package:apartment_booking_application/widgets/card_explore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/home_cubit/home_cubit.dart';
import '../cubits/home_cubit/home_state.dart';
import '../cubits/map_cubit/map_cubit.dart';
import '../cubits/resulte_search/resulte_search_cubit.dart';
import '../profile/profile_screen.dart';
import 'map_page.dart';
import 'my_reservations.dart';

class ExplorePage extends StatefulWidget {
  static String id = 'ExplorePage';
  String? currentUserId;

  ExplorePage({super.key});
  @override
  _ExplorePageState createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String? currentUserId;
  String? cityName;
  @override
  void initState() {
    super.initState();
    loadUserId();
  }

  Future<void> loadUserId() async {
    final user = await UserService2.getCurrentUser();
    setState(() {
      currentUserId = user['id'];
    });
  }

  final TextEditingController searchController = TextEditingController();
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void performSearch(BuildContext context) {
    final query = searchController.text.trim();
    if (query.isNotEmpty) {
      BlocProvider.of<SearchCubit>(context).clearSearch();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ResultSearchPage(searchCity: query)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: SafeArea(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 40),
                  child: TextField(
                    onSubmitted: (data) async {
                      cityName = data;
                      if (cityName != null && cityName!.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ResultSearchPage(searchCity: cityName!),
                          ),
                        );
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.blue[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      hintText: 'Search address, city,location',
                      suffixIcon: GestureDetector(
                        onTap: () {
                          // Navigator.push(context, MaterialPageRoute(builder: (context)=>ResultSearchPage(searchCity: cityName!)));
                          performSearch(context);
                          //Navigator.pushNamed(context, ResultSearchPage.id);
                        },
                        child: Icon(Icons.search),
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      label: Text('Search'.tr()),
                    ),
                  ),
                ),
                /////////////////////////////////////////////////////////
                SizedBox(height: 8),

                Text(
                  'Find out your next trip!',
                  style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CardExplore(imageUrl: 'assets/images/img1.jpg', title: 'Damascus'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img2.jpg', title: 'Latakia'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img3.jpg', title: 'Homs'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img4.jpg', title: 'Damascus'),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Exploring about your living style?',
                  style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CardExplore(imageUrl: 'assets/images/img9.jpg', title: 'Tartous'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img8.jpg', title: 'Deir ez-Zor'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img6.jpg', title: 'Hamah'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img7.jpg', title: 'Idlib'),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Discover your housing options',
                  style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w800),
                ),

                SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CardExplore(imageUrl: 'assets/images/img10.jpg', title: 'Homs'),
                      SizedBox(width: 1.5),
                      CardExplore(imageUrl: 'assets/images/img11.jpg', title: 'Damascus'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img12.jpg', title: 'Tartous'),
                      SizedBox(width: 2),
                      CardExplore(imageUrl: 'assets/images/img5.jpg', title: 'Hasaka'),
                    ],
                  ),
                ),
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

                          StreamBuilder<int>(
                            stream:
                                currentUserId != null
                                    ? NotificationService.getUnreadCountStream(currentUserId!)
                                    : Stream.value(0),
                            builder: (context, snapshot) {
                              int unread = snapshot.data ?? 0;

                              return CardContainer(
                                icon: Icons.notifications,
                                label: 'notification',
                                routeName: '',
                                notificationCount: unread,
                                onTap:
                                    currentUserId != null
                                        ? () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      NotificationsScreen(userId: currentUserId!),
                                            ),
                                          );
                                        }
                                        : null,
                              );
                            },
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
                          GestureDetector(
                            onTap: () => _navigateToMap(context),
                            child: CardContainer(
                              icon: Icons.map,
                              label: 'Map',
                              routeName: MapPage.id, // يمكن تركها فارغة
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 17),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => NotificationTestPage()),
                    );
                  },
                  child: Text(',,'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /////////////////////////////////////خريطة////////////////////////////
  void _navigateToMap(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
    final mapCubit = context.read<MapCubit>();

    // تحميل البيانات إذا لم تكن محملة
    if (homeCubit.state is HomeInitialState) {
      homeCubit.loadHomeSections();

      // انتظر تحميل البيانات ثم انتقل
      Future.delayed(const Duration(milliseconds: 500), () {
        _loadAndNavigate(context, homeCubit, mapCubit);
      });
    } else {
      // البيانات جاهزة، انتقل مباشرة
      _loadAndNavigate(context, homeCubit, mapCubit);
    }
  }

  void _loadAndNavigate(BuildContext context, HomeCubit homeCubit, MapCubit mapCubit) {
    if (homeCubit.state is HomeSuccessState) {
      final state = homeCubit.state as HomeSuccessState;
      final allApartments = state.sections.expand((section) => section.apartments).toList();

      // تحميل الشقق في MapCubit
      mapCubit.loadApartmentsFromApi();

      // الانتقال لصفحة الخريطة
      Navigator.push(context, MaterialPageRoute(builder: (context) => const MapPage()));
    } else if (homeCubit.state is HomeErrorState) {
      // عرض رسالة خطأ
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في تحميل البيانات'), backgroundColor: Colors.red));
    }
  }
}
