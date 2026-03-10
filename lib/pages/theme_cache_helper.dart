import 'package:shared_preferences/shared_preferences.dart';

class ThemeCacheHelper {
  Future <void> cacheThemeIndex (int themeIndex) async {
    final sharedPreferenes = await SharedPreferences.getInstance();
    sharedPreferenes.setInt("THEME_INDEX",themeIndex);

  }
  Future <int> getCachedThemeIndex() async  {
    final sharedPreferenes = await SharedPreferences.getInstance();
    final cachedThemeIndex=sharedPreferenes.getInt( "THEME_INDEX");
    if( cachedThemeIndex != null){
      return cachedThemeIndex;
    }
    else {

      return 0;
    }
  }

}