// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';

class AttendanceController extends GetxController {
  // Observable variables for attendance screen
  final RxString currentTime = ''.obs;
  final RxString currentDate = ''.obs;
  final RxBool isPunchedIn = false.obs;
  final RxBool isLoading = false.obs;

  // Location tracking
  final RxDouble currentLatitude = 0.0.obs;
  final RxDouble currentLongitude = 0.0.obs;
  StreamSubscription<Position>? _positionSubscription;

  Timer? _timeTimer;

  // User and project data
  int? userID;
  int? projectId;

  // Photo for attendance
  XFile? capturedPhoto;

  @override
  void onInit() {
    super.onInit();
    _initUserData();
    _updateDateTime();
    _startTimeUpdate();
    _initLocation();
  }

  Future<void> _initUserData() async {
    userID = await LocalPreference.getUserID();
    final projects = await LocalPreference.getAccessList();
    projectId = projects?.first.projectId ?? 0;
  }

  void _updateDateTime() {
    final now = DateTime.now();
    currentTime.value =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    currentDate.value =
        '${now.day.toString().padLeft(2, '0')} ${_getMonthName(now.month)} ${now.year}';
  }

  void _startTimeUpdate() {
    _timeTimer?.cancel();
    _timeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateDateTime();
    });
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  // Request permission and fetch live location
  Future<void> _initLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    currentLatitude.value = position.latitude;
    currentLongitude.value = position.longitude;

    // Listen to position changes
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).listen((Position pos) {
      currentLatitude.value = pos.latitude;
      currentLongitude.value = pos.longitude;
    });
  }

  Future<File> compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 50,
        minWidth: 800,
        minHeight: 800,
        format: CompressFormat.jpeg,
      );

      if (compressedFile == null) return file;

      final compressedSize = await File(compressedFile.path).length();
      if (compressedSize > 1024 * 1024) {
        final aggressivePath = path.join(
          tempDir.path,
          'aggressive_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );

        final aggressiveFile = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path,
          aggressivePath,
          quality: 30,
          minWidth: 600,
          minHeight: 600,
          format: CompressFormat.jpeg,
        );

        if (aggressiveFile != null) {
          return File(aggressiveFile.path);
        }
      }

      return File(compressedFile.path);
    } catch (e) {
      return file;
    }
  }

  Future<void> markUserAttendance(XFile photoFile) async {
    try {
      isLoading.value = true;

      // Get user ID from local preference
      final userID = await LocalPreference.getUserID();
      if (userID == null || userID == 0) {
        Fluttertoast.showToast(
          msg: 'User ID not found',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
        );
        return;
      }

      if (projectId == null || projectId == 0) {
        Fluttertoast.showToast(
          msg: 'Project ID not found',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
        );
        return;
      }

      // Check if location is available
      if (currentLatitude.value == 0.0 && currentLongitude.value == 0.0) {
        Fluttertoast.showToast(
          msg: 'Location not available. Please enable location services.',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
        );
        return;
      }

      File photoFileConverted = File(photoFile.path);
      final compressedFile = await compressImage(photoFileConverted);
      photoFileConverted = compressedFile;

      final url = '${ApplicationUrl.baseUrl}/users/v2/attendance/mark/';

      // Updated payload with latitude and longitude
      final requestData = {
        'user_id': userID.toString(),
        'project_id': projectId.toString(),
        'lat': currentLatitude.value.toString(),
        'lon': currentLongitude.value.toString(),
      };

      final response = await postHttpTokenAttchement(
        url,
        requestData,
        [photoFileConverted],
        ['photo'],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        isPunchedIn.value = !isPunchedIn.value;
        Fluttertoast.showToast(
          msg: isPunchedIn.value
              ? 'Check-in successful'
              : 'Check-out successful',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.green,
        );
      } else {
        try {
          final errorData = json.decode(response.body);
          Fluttertoast.showToast(
            msg: 'Operation failed: ${errorData.toString()}',
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red,
          );
        } catch (parseError) {
          Fluttertoast.showToast(
            msg: 'Operation failed: Status ${response.statusCode}',
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error during attendance: $e',
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.red,
      );
      debugPrint('Error marking attendance: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _positionSubscription?.cancel();
    _timeTimer?.cancel();
    super.onClose();
  }
}
