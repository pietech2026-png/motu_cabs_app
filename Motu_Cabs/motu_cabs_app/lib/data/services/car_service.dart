import 'dart:convert';
import '../models/car_category.dart';
import 'api_service.dart';

class CarService {
  static Future<List<CarCategory>> getCarCategories() async {
    // Only return Travellers
    return [
      CarCategory(
        id: 'traveller_13',
        name: '13 Seater',
        displayName: '13 Seater Traveller',
        seater: 13,
        baseFare: 6000.0,
        perKmRate: 30.0,
        status: 'Active',
      ),
      CarCategory(
        id: 'traveller_17',
        name: '17 Seater',
        displayName: '17 Seater Traveller',
        seater: 17,
        baseFare: 7000.0,
        perKmRate: 35.0,
        status: 'Active',
      ),
      CarCategory(
        id: 'traveller_25',
        name: '25 Seater',
        displayName: '25 Seater Traveller',
        seater: 25,
        baseFare: 9000.0,
        perKmRate: 40.0,
        status: 'Active',
      ),
    ];
  }

  static Future<Map<String, dynamic>> calculatePrice({
    required String rideType,
    required String sourceCity,
    required String destinationCity,
    required String category,
    required double distance,
    int? days,
    String? state,
  }) async {
    try {
      final response = await ApiService.post('/pricing-rules/calculate', {
        'rideType': rideType,
        'sourceCity': sourceCity,
        'destinationCity': destinationCity,
        'category': category,
        'distance': distance,
        'days': days ?? 1,
        'state': state ?? '',
      });

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Error calculating price: $e');
      return {};
    }
  }
}
