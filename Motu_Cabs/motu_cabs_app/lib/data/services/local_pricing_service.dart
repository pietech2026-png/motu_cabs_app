import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPricingService {
  static const String _pricingKey = 'admin_pricing_config';

  // Get pricing for a specific vehicle, trip type, state, and city
  static Future<Map<String, dynamic>> calculatePrice({
    required String rideType,
    required String sourceCity,
    required String destinationCity,
    required String category,
    required double distance,
    int days = 1,
    String state = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final configString = prefs.getString(_pricingKey);
    
    // Default fallback pricing if not configured
    Map<String, dynamic> fallback = {
      'fare': 6000.0 * days,
      'details': {
        'baseFare': 6000.0,
        'perKm': 30.0,
        'includedKm': 300 * days,
        'perDayFare': 6000.0,
      }
    };

    if (configString == null) return fallback;

    try {
      List<dynamic> configs = jsonDecode(configString);
      
      // Find matching config based on priority: City -> State -> Default
      Map<String, dynamic>? bestMatch;
      int highestPriority = -1; // 0: Default, 1: State, 2: City

      for (var config in configs) {
        if (config['vehicleType'] == category && config['tripType'] == rideType && config['status'] == 'Active') {
          String configCity = config['city'] ?? '';
          String configState = config['state'] ?? '';

          if (configCity.isNotEmpty && (configCity.toLowerCase() == sourceCity.toLowerCase())) {
            if (highestPriority < 2) {
              bestMatch = config;
              highestPriority = 2;
            }
          } else if (configState.isNotEmpty && (configState.toLowerCase() == state.toLowerCase())) {
            if (highestPriority < 1) {
              bestMatch = config;
              highestPriority = 1;
            }
          } else if (configCity.isEmpty && configState.isEmpty) {
            if (highestPriority < 0) {
              bestMatch = config;
              highestPriority = 0;
            }
          }
        }
      }

      if (bestMatch != null) {
        double baseFare = (bestMatch['baseFare'] ?? 0).toDouble();
        double perKm = (bestMatch['extraKmRate'] ?? 0).toDouble();
        double includedKm = (bestMatch['includedKm'] ?? 0).toDouble();
        double perDayFare = (bestMatch['perDayFare'] ?? 0).toDouble();

        double finalFare = 0.0;
        double totalIncludedKm = 0.0;

        if (rideType == 'Oneway') {
           finalFare = baseFare;
           totalIncludedKm = includedKm;
        } else if (rideType == 'Roundtrip Same Day') {
           finalFare = baseFare;
           totalIncludedKm = includedKm;
        } else if (rideType == 'Multi-Day Roundtrip' || rideType == 'Roundtrip') {
           finalFare = perDayFare * days;
           totalIncludedKm = includedKm * days;
        }

        // Calculate Extra KM charge if distance exceeds included KM
        // Note: distance here is total distance for the trip.
        // We might just pass the raw base fare to the UI, and extra KM is calculated later,
        // but for now, we return base fare and details.
        
        return {
          'fare': finalFare,
          'details': {
            'baseFare': finalFare,
            'perKm': perKm,
            'includedKm': totalIncludedKm,
            'perDayFare': perDayFare,
            'pickupTime': bestMatch['pickupTime'] ?? '',
            'returnTimeLimit': bestMatch['returnTimeLimit'] ?? '',
            'nightCharge': bestMatch['nightCharge'] ?? 0,
            'taxesIncluded': bestMatch['taxesIncluded'] ?? false,
          }
        };
      }
    } catch (e) {
      print('Error parsing local pricing config: $e');
    }

    return fallback;
  }

  static Future<List<Map<String, dynamic>>> getConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final configString = prefs.getString(_pricingKey);
    if (configString == null) return [];
    try {
      List<dynamic> configs = jsonDecode(configString);
      return configs.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveConfigs(List<Map<String, dynamic>> configs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pricingKey, jsonEncode(configs));
  }
}
