import 'package:location/location.dart' as location_package;
import '../../core/errors/failures.dart';
import '../../domain/entities/order.dart';

abstract class LocationDataSource {
  Future<Location> getCurrentLocation();
  Future<bool> requestPermission();
  Stream<Location> watchLocation();
}

class LocationDataSourceImpl implements LocationDataSource {
  final location_package.Location locationService = location_package.Location();

  @override
  Future<Location> getCurrentLocation() async {
    try {
      bool serviceEnabled = await locationService.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await locationService.requestService();
        if (!serviceEnabled) {
          throw LocationFailure('Location services are disabled');
        }
      }

      location_package.PermissionStatus permissionGranted = await locationService.hasPermission();
      if (permissionGranted == location_package.PermissionStatus.denied) {
        permissionGranted = await locationService.requestPermission();
        if (permissionGranted != location_package.PermissionStatus.granted) {
          throw LocationFailure('Location permission denied');
        }
      }

      final locationData = await locationService.getLocation();
      return Location(
        latitude: locationData.latitude ?? 0.0,
        longitude: locationData.longitude ?? 0.0,
        accuracy: locationData.accuracy?.toDouble(),
        speed: locationData.speed?.toDouble(),
        heading: locationData.heading?.toDouble(),
      );
    } catch (e) {
      if (e is LocationFailure) rethrow;
      throw LocationFailure('Failed to get location: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      bool serviceEnabled = await locationService.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await locationService.requestService();
        if (!serviceEnabled) {
          return false;
        }
      }

      location_package.PermissionStatus permissionGranted = await locationService.hasPermission();
      if (permissionGranted == location_package.PermissionStatus.denied) {
        permissionGranted = await locationService.requestPermission();
      }

      return permissionGranted == location_package.PermissionStatus.granted;
    } catch (e) {
      return false;
    }
  }

  @override
  Stream<Location> watchLocation() async* {
    try {
      bool serviceEnabled = await locationService.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await locationService.requestService();
        if (!serviceEnabled) {
          throw LocationFailure('Location services are disabled');
        }
      }

      location_package.PermissionStatus permissionGranted = await locationService.hasPermission();
      if (permissionGranted == location_package.PermissionStatus.denied) {
        permissionGranted = await locationService.requestPermission();
        if (permissionGranted != location_package.PermissionStatus.granted) {
          throw LocationFailure('Location permission denied');
        }
      }

      await for (final locationData in locationService.onLocationChanged) {
        yield Location(
          latitude: locationData.latitude ?? 0.0,
          longitude: locationData.longitude ?? 0.0,
          accuracy: locationData.accuracy?.toDouble(),
          speed: locationData.speed?.toDouble(),
          heading: locationData.heading?.toDouble(),
        );
      }
    } catch (e) {
      if (e is LocationFailure) rethrow;
      throw LocationFailure('Failed to watch location: $e');
    }
  }
}

