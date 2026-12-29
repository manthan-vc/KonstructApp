// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/attendance/controller/attendance_controller.dart';
import 'package:konstruct/src/attendance/controller/my_attendance_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../widget/camera/custom_camera.dart';
import '../../../widget/custom_text_t.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late final AttendanceController controller;
  late final MyAttendanceController myAttendanceController;
  GoogleMapController? mapController;
  Worker? _latWorker;
  Worker? _lngWorker;

  static const CameraPosition _defaultLocation = CameraPosition(
    target: LatLng(19.0760, 72.8777), // Mumbai
    zoom: 15.0,
  );

  @override
  void initState() {
    super.initState();
    controller = Get.put(AttendanceController());
    myAttendanceController = Get.put(MyAttendanceController());
    _latWorker = ever(
        controller.currentLatitude, (_) => _moveToUserLocationIfAvailable());
    _lngWorker = ever(
        controller.currentLongitude, (_) => _moveToUserLocationIfAvailable());
    _checkTodayAttendanceStatus();
  }

  Future<void> _checkTodayAttendanceStatus() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Fetch today's attendance
    await myAttendanceController.fetchMyAttendance(today, today);

    // Get all records for today
    final todayRecords = myAttendanceController.attendanceList.where((record) {
      final recordDate = record.date;
      return recordDate.year == today.year &&
          recordDate.month == today.month &&
          recordDate.day == today.day;
    }).toList();

    // Default: show Check In button
    controller.isPunchedIn.value = false;

    if (todayRecords.isNotEmpty) {
      // Get the FIRST record (newest entry, since API returns newest first)
      final latestRecord = todayRecords.first;

      // Check if checkout is empty or N/A
      final checkOutEmpty = latestRecord.checkOutTime.isEmpty ||
          latestRecord.checkOutTime.toUpperCase() == 'N/A';

      // If checkOut is empty or N/A, show Check Out button
      // Otherwise show Check In button
      if (checkOutEmpty) {
        controller.isPunchedIn.value = true; // Show Check Out button
      } else {
        controller.isPunchedIn.value = false; // Show Check In button
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _goToUserLocation() {
    final lat = controller.currentLatitude.value;
    final lng = controller.currentLongitude.value;
    final local = mapController;
    if (local != null && lat != 0.0 && lng != 0.0) {
      local.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
    }
  }

  void _moveToUserLocationIfAvailable() {
    final lat = controller.currentLatitude.value;
    final lng = controller.currentLongitude.value;
    final local = mapController;
    if (local != null && lat != 0.0 && lng != 0.0) {
      local.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
    }
  }

  Future<void> _navigateToCamera() async {
    final result = await Get.to(
      () => const CameraScreen(isFrontCamera: true),
      transition: Transition.cupertino,
    );

    if (result != null) {
      controller.capturedPhoto = result;
      await controller.markUserAttendance(result);

      // Wait for 2 seconds to ensure the API has processed the attendance
      await Future.delayed(const Duration(seconds: 2));

      // Refresh button state after marking attendance
      await _checkTodayAttendanceStatus();
    }
  }

  Widget _buildMapSection() {
    return Obx(() => SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.zero,
            child: Stack(
              children: [
                GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: controller.currentLatitude.value != 0.0 &&
                            controller.currentLongitude.value != 0.0
                        ? LatLng(controller.currentLatitude.value,
                            controller.currentLongitude.value)
                        : const LatLng(19.0760, 72.8777),
                    zoom: 15.0,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  markers: _createMarkers(),
                  onTap: (LatLng position) {
                    debugPrint(
                        'Map tapped at: ${position.latitude}, ${position.longitude}');
                  },
                ),
                Positioned(
                  bottom: 100,
                  right: 20,
                  child: FloatingActionButton(
                    heroTag: 'user_location_btn',
                    backgroundColor: ColorConstant.primary,
                    onPressed: _goToUserLocation,
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Set<Marker> _createMarkers() {
    final userLat = controller.currentLatitude.value;
    final userLng = controller.currentLongitude.value;
    final hasUserLocation = userLat != 0.0 && userLng != 0.0;
    final markers = <Marker>{};
    if (hasUserLocation) {
      markers.add(
        Marker(
          markerId: const MarkerId('user'),
          position: LatLng(userLat, userLng),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }
    return markers;
  }

  Widget _buildPunchCard() {
    return Obx(() => Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColorConstant.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorConstant.grey.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TText(
                    controller.currentTime.value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.black,
                    ),
                  ),
                  TText(
                    controller.currentDate.value,
                    style: const TextStyle(
                      fontSize: 16,
                      color: ColorConstant.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      controller.isLoading.value ? null : _navigateToCamera,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.isPunchedIn.value
                        ? ColorConstant.red
                        : ColorConstant.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : TText(
                          controller.isPunchedIn.value
                              ? 'Check Out'
                              : 'Check In',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ));
  }

  @override
  void dispose() {
    _latWorker?.dispose();
    _lngWorker?.dispose();
    mapController?.dispose();
    mapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomAppBar(title: "Attendance"),
      body: SafeArea(
        child: Stack(
          children: [
            _buildMapSection(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildPunchCard(),
            ),
          ],
        ),
      ),
    );
  }
}
