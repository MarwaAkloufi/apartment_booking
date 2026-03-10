import 'package:apartment_booking_application/cubits/booking_process_cubit/booking_process_cubit.dart';
import 'package:apartment_booking_application/cubits/home_cubit/home_cubit.dart';
import 'package:apartment_booking_application/cubits/login/login_cubit.dart';
import 'package:apartment_booking_application/cubits/login_otp/login_otp_cubit.dart';
import 'package:apartment_booking_application/cubits/map_cubit/map_cubit.dart';
import 'package:apartment_booking_application/cubits/resulte_search/resulte_search_cubit.dart';
import 'package:apartment_booking_application/cubits/tabs_booking_cubit/tabs_booking_cubit.dart';
import 'package:apartment_booking_application/cubits/theme_bloc.dart';
import 'package:apartment_booking_application/cubits/theme_event.dart';
import 'package:apartment_booking_application/cubits/theme_state.dart';
import 'package:apartment_booking_application/firebase_options.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/pages/Inbox_screen.dart';
import 'package:apartment_booking_application/pages/booking_process.dart';
import 'package:apartment_booking_application/pages/detiles_apartment.dart';
import 'package:apartment_booking_application/pages/explore_page.dart';
import 'package:apartment_booking_application/pages/hello.dart';
import 'package:apartment_booking_application/pages/home_page.dart';
import 'package:apartment_booking_application/pages/map_page.dart';
import 'package:apartment_booking_application/pages/my_favorites.dart';
import 'package:apartment_booking_application/pages/my_reservations.dart';
import 'package:apartment_booking_application/pages/result_search_page.dart';
import 'package:apartment_booking_application/pages/setting.dart';
import 'package:apartment_booking_application/profile/profile_screen.dart';
import 'package:apartment_booking_application/services/apartmentSearch.dart';
import 'package:apartment_booking_application/services/apartmentServices.dart';
import 'package:apartment_booking_application/services/booking_service.dart';
import 'package:apartment_booking_application/services/tabs_booking_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overlay_support/overlay_support.dart';

import 'cubits/filtering_cubit/filtering_cubit.dart';
import 'owner/dash_board_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(Apartment_booking_application());
}

class Apartment_booking_application extends StatelessWidget {
  final ApartmentService apartmentService = ApartmentService();
  final SearchService searchService = SearchService();
  final BookingService bookingService = BookingService();
  final TabsBookingService serviceTabs = TabsBookingService();

  Apartment_booking_application({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeBloc()..add(GetCurrentThemeEvent()),

      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => HomeCubit(apartmentService)),
          BlocProvider(create: (context) => SearchCubit(searchService)),
          BlocProvider(create: (context) => FilteringCubit()),
          BlocProvider(create: (context) => MapCubit()),
          BlocProvider(create: (context) => BookingCubit()),
          BlocProvider(create: (context) => TabsBookingCubit(serviceTabs)),
          BlocProvider(create: (context) => LoginCubit()),
          BlocProvider(create: (context) => LoginOtpCubit()),

        ],
        child: OverlaySupport(
          child: Builder(
            builder: (context) {
              final themeState = context.watch<ThemeBloc>().state;
              ThemeData theme = ThemeData.light();
              if (themeState is LoadedThemeState) {
                theme = themeState.themeData;
              }
              return MaterialApp(
                theme: theme,
                debugShowCheckedModeBanner: false,
                routes: {
                  ResultSearchPage.id: (context) {
                    final args = ModalRoute.of(context)?.settings.arguments;
                    if (args is String) {
                      return ResultSearchPage(searchCity: args);
                    }
                    return ResultSearchPage(searchCity: '');
                  },
                  FavoritesPage.id: (context) => FavoritesPage(),
                  HomePage.id: (context) => HomePage(),
                  DashBordScreen.id: (context) => DashBordScreen(),
                  InboxScreen.id: (context) => InboxScreen(),
                  ExplorePage.id: (context) => ExplorePage(),
                  MapPage.id: (context) => MapPage(),
                  UserProfileScreen.id: (context) => UserProfileScreen(),
                  Setting.id: (context) => Setting(),

                  MyReservations.id: (context) => MyReservations(),
                  BookingProcess.id: (context) {
                    final apartmentModel =
                        ModalRoute.of(context)!.settings.arguments as ApartmentModel;
                    return BookingProcess(apartmentModel: apartmentModel);
                  },
                  ApartmentDetailsPage.id: (context) {
                    final apartmentModel =
                        ModalRoute.of(context)!.settings.arguments as ApartmentModel;
                    return ApartmentDetailsPage(apartmentModel: apartmentModel);
                  },
                  // MyReservations.id:(context)=>MyReservations(),
                },
                home: Hello(),
              );
            },
          ),
        ),
      ),
    );
  }
}
