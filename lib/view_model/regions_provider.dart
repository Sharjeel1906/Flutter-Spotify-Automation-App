import 'package:flutter/material.dart';
import '../model/api_services.dart';
import '../model/firestore_database.dart';
import '../view/ui_helper.dart';

class RegionsProvider extends ChangeNotifier {
  final ApiServices api_service = ApiServices();
  var database  = FirestoreDatabase();

  // Playlist name controller
  final playlist_name_cont = TextEditingController();
  final FocusNode play_name_Focus = FocusNode();

  // Regions state
  List<String> regions = [];
  List<Map<String, String>> regionsData = [];
  String? selectedRegionName;
  String? selectedRegionSlug;
  bool isLoading = false;
  String? error;
  bool isLoading_play = false;

  // Selected values
  String? selectedRegion;
  DateTime? selectedDate;

  Future<bool> createPlaylistAndNotify(
      BuildContext context,
      String token,
      String date,
      String region,
      String name,
      ) async {
    try {
      final result = await api_service.create_playlist(token, date, region, name);
      if (!context.mounted) return false;

      if (result["code"] == 200) {
        database.savePlaylistToFirestore(name: playlist_name_cont.text, date: region, region: name);
        notifyListeners();
        return true; // Success
      } else {
        return false; // Failed
      }
    } catch (e) {
      if (!context.mounted) return false;
      return false; // Exception occurred
    }
  }


  /// Fetch regions and manage loading/error
  Future<void> fetchRegions() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final result = await api_service.region_names(); // returns list of maps

      // Save the full data
      regionsData = result.map<Map<String, String>>((e) {
        return {
          "name": e["name"] as String,
          "slug": e["slug"] as String,
        };
      }).toList();

      // Only extract names for the dropdown
      regions = regionsData.map((e) => e["name"]!).toList();

    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  /// Pick chart date
  void pickDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void selectRegion(String name) {
    selectedRegionName = name;
    selectedRegionSlug = regionsData.firstWhere((element) => element["name"] == name)["slug"];
    notifyListeners();
  }

  void setLoading(bool value) {
    isLoading_play = value;
    notifyListeners();
  }
  /// Original API methods (unchanged)
  Future<List> region_names() async {
    final result = await api_service.region_names();
    return result;
  }

  Future<List> region_songs(String region) async {
    final result = await api_service.region_songs(region);
    return result;
  }
}
