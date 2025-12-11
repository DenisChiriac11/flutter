import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class MapsLauncherService {
  MapsLauncherService._();

  /// Checks if Google Maps app is installed on the device.
  /// Uses URL scheme checks; works sufficiently for most Android/iOS installs.
  static Future<bool> isGoogleMapsInstalled() async {
    try {
      // comgooglemaps:// is the iOS scheme; google.navigation: and googlemaps:// also used on Android
      final schemes = [
        Uri.parse('comgooglemaps://'),
        Uri.parse('google.navigation:q=0,0'),
        Uri.parse('google.streetview://'),
        Uri.parse('com.google.android.apps.maps://'),
      ];
      for (final uri in schemes) {
        if (await canLaunchUrl(uri)) return true;
      }
    } catch (_) {}
    return false;
  }

  /// Opens Google Maps app (or browser fallback) to navigate from current location to [lat],[lng].
  static Future<void> openGoogleMapsWithDestination(double lat, double lng) async {
    try {
      // Try to open the app with navigation
      final uriApp = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
      if (await canLaunchUrl(uriApp)) {
        try {
          await launchUrl(uriApp, mode: LaunchMode.externalApplication);
          return;
        } catch (_) {}
      }
      
      // Fallback to web version with destination
      final uriWeb = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
      if (await canLaunchUrl(uriWeb)) {
        await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
      } else {
        // Last resort: just open maps with coordinates
        final uriWebSimple = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
        await launchUrl(uriWebSimple, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // If all fails, try simple web version
      try {
        final uriWebSimple = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
        await launchUrl(uriWebSimple, mode: LaunchMode.externalApplication);
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Open Google Maps app (or web) without a specific destination (home view).
  static Future<void> openGoogleMaps() async {
    try {
      // Try to open the app first
      final uriApp = Uri.parse('comgooglemaps://');
      if (await canLaunchUrl(uriApp)) {
        try {
          await launchUrl(uriApp, mode: LaunchMode.externalApplication);
          return;
        } catch (_) {}
      }
      
      // Fallback to web version
      final uriWeb = Uri.parse('https://www.google.com/maps');
      if (await canLaunchUrl(uriWeb)) {
        await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Cannot launch Google Maps');
      }
    } catch (e) {
      // If all fails, try the web version directly
      try {
        final uriWeb = Uri.parse('https://www.google.com/maps');
        await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
      } catch (_) {
        rethrow;
      }
    }
  }

  /// Opens Google Maps app (or browser fallback) to navigate from [startLat,startLng] to [endLat,endLng].
  static Future<void> openGoogleMapsFromTo(double startLat, double startLng, double endLat, double endLng) async {
    final installed = await isGoogleMapsInstalled();
    final uriWeb = Uri.parse('https://www.google.com/maps/dir/?api=1&origin=$startLat,$startLng&destination=$endLat,$endLng&travelmode=driving');

    if (installed) {
      // prefer opening via the https URL which on Android will open the app if available
      try {
        await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {}
    }

    if (await canLaunchUrl(uriWeb)) {
      await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
    }
  }

  /// Request location permission and return current position.
  /// Example usage:
  /// Position pos = await MapsLauncherService.getCurrentPosition();
  static Future<Position> getCurrentPosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied');
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }
}
