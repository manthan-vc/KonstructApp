// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'training_event_details_screen.dart';
import 'training_event_model.dart';

class TrainingEventController extends GetxController {
  var events = <TrainingEventModel>[].obs;
  var isLoading = true.obs;
  var searchQuery = ''.obs;
  var selectedTab = 'TBT Training'.obs;
  var selectedFilter = 'All'.obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
  }

  void fetchEvents() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 1));
    events.value = [
      TrainingEventModel(
        id: 'TE001',
        title: 'Working at Height TBT',
        status: 'Pending',
        maker: 'Ashish',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Site A',
      ),
      TrainingEventModel(
        id: 'TE002',
        title: 'Hot Work Awareness',
        status: 'Scheduled',
        maker: 'Ashish',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Plant A',
      ),
      TrainingEventModel(
        id: 'TE003',
        title: 'Electrical Safety TBT',
        status: 'Completed',
        maker: 'Sudhir',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Warehouse',
      ),
      TrainingEventModel(
        id: 'TE004',
        title: 'Working at Height TBT',
        status: 'Pending',
        maker: 'Ashish',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Site A',
      ),
      TrainingEventModel(
        id: 'TE005',
        title: 'Safety Training Event',
        status: 'Scheduled',
        maker: 'Ashish',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Plant A',
      ),
      TrainingEventModel(
        id: 'TE006',
        title: 'Monthly Safety TBT',
        status: 'Completed',
        maker: 'Sudhir',
        reviewer: 'Ashish',
        date: '22/08/2025',
        time: '10:00 AM',
        location: 'Warehouse',
      ),
    ];
    isLoading.value = false;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void updateSelectedTab(String tab) {
    selectedTab.value = tab;
  }

  void updateFilter(String filter) {
    selectedFilter.value = filter;
  }

  List<TrainingEventModel> get filteredEvents {
    var filtered = events.value;

    // Filter by tab
    if (selectedTab.value == 'TBT Training') {
      // Filter only TBT events
      filtered = filtered
          .where((event) => event.title.toLowerCase().contains('tbt'))
          .toList();
    } else if (selectedTab.value == 'Training & Events') {
      // Filter training & events (non-TBT)
      filtered = filtered
          .where((event) => !event.title.toLowerCase().contains('tbt'))
          .toList();
    }

    // Filter by status or other filters if needed
    if (selectedFilter.value != 'All') {
      // Add specific filtering logic here based on maker/reviewer
      if (selectedFilter.value == 'Maker') {
        // Could filter by current user as maker
      } else if (selectedFilter.value == 'Reviewer') {
        // Could filter by current user as reviewer
      }
    }

    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where((event) =>
              event.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              event.maker
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              event.reviewer
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              event.location
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    return filtered;
  }

  void refreshData() {
    fetchEvents();
  }

  void onEventSelected(TrainingEventModel event) {
    Get.to(() => TrainingEventDetailsScreen(event: event),
        transition: Transition.cupertino
        // duration: Duration(milliseconds: 300),
        );
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'scheduled':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
