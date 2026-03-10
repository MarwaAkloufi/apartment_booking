

import 'package:apartment_booking_application/cubits/theme_event.dart';
import 'package:apartment_booking_application/cubits/theme_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../pages/enum_app_theme.dart';
import '../pages/theme_cache_helper.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
 ThemeBloc() : super(ThemeInitial()) {
   on<ThemeEvent>((event, emit) async {
     if (event is GetCurrentThemeEvent) {
       final themeIndex = await ThemeCacheHelper().getCachedThemeIndex();
       final theme = AppTheme.values.firstWhere((appTheme) =>
       appTheme.index == themeIndex);
       emit(LoadedThemeState(themeData: appThemeData[theme]!));
     } else if (event is ThemeChangedEvent) {
       final themeIndex = event.theme.index;
       await ThemeCacheHelper().cacheThemeIndex(themeIndex);
       emit(LoadedThemeState(themeData: appThemeData[event.theme]!));
     }
   });
 }}