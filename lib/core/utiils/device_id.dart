// // lib/core/utils/device_id.dart

// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uuid/uuid.dart';

// class DeviceId {
//   static const String _key = 'device_id';
  
//   /// Get device ID - creates one if it doesn't exist
//   static Future<String> get() async {
//     final prefs = await SharedPreferences.getInstance();
    
//     // Check if ID already exists
//     String? id = prefs.getString(_key);
    
//     // If not, create and save new one
//     if (id == null) {
//       id = const Uuid().v4();
//       await prefs.setString(_key, id);
//     }
    
//     return id;
//   }
// }