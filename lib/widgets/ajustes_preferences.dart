import 'package:shared_preferences/shared_preferences.dart';


class PreferenceService {
  Future<bool> getSonido() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.getBool('sonido') ?? false;
  }
  void setSonido(bool sonido) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sonido', sonido) ;
  }
}
