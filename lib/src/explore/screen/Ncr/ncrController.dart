// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';

class NcrController extends GetxController {
  var isLoading = false.obs;
  var ncrList = <dynamic>[].obs;
  var summaryData = {}.obs;
  var isMaker = false.obs;

  var searchQuery = ''.obs;
  var selectedStatusFilter = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNcrList();
  }

  int get totalCount => ncrList.length;

  int get openCount => ncrList.where((e) {
        final s = (e['status'] ?? '').toString().toLowerCase();
        return s.contains('open') ||
            s.contains('maker') ||
            s.contains('assigned') ||
            s.contains('pending');
      }).length;

  int get inReviewCount => ncrList.where((e) {
        final s = (e['status'] ?? '').toString().toLowerCase();
        return s.contains('submitted') ||
            s.contains('review') ||
            s.contains('checker');
      }).length;

  int get closedCount => ncrList.where((e) {
        final s = (e['status'] ?? '').toString().toLowerCase();
        return s.contains('close') || s.contains('approve');
      }).length;

  List<dynamic> get filteredNcrList {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = selectedStatusFilter.value;

    return ncrList.where((item) {
      final status = (item['status'] ?? '').toString().toLowerCase();

      // Status Filter Matching
      if (filter == 'Open') {
        final isOpen = status.contains('open') ||
            status.contains('maker') ||
            status.contains('assigned') ||
            status.contains('pending');
        if (!isOpen) return false;
      } else if (filter == 'In Review') {
        final isReview = status.contains('submitted') ||
            status.contains('review') ||
            status.contains('checker');
        if (!isReview) return false;
      } else if (filter == 'Resubmit') {
        final isResubmit = status.contains('resubmit') ||
            status.contains('resubmission') ||
            status.contains('reject');
        if (!isResubmit) return false;
      } else if (filter == 'Closed') {
        final isClosed = status.contains('close') || status.contains('approve');
        if (!isClosed) return false;
      }

      // Search Query Matching
      if (query.isNotEmpty) {
        final ncrNo = (item['ncr_no'] ?? '').toString().toLowerCase();
        final id = (item['id'] ?? '').toString().toLowerCase();
        final project = (item['project_name'] ?? item['project'] ?? '')
            .toString()
            .toLowerCase();
        final location = (item['location_text'] ??
                item['tower_name'] ??
                item['location'] ??
                '')
            .toString()
            .toLowerCase();
        final title = (item['non_conformity_related_to'] ??
                item['identification_of_non_conformance'] ??
                item['title'] ??
                '')
            .toString()
            .toLowerCase();

        final matches = ncrNo.contains(query) ||
            id.contains(query) ||
            project.contains(query) ||
            location.contains(query) ||
            title.contains(query);

        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  Future<void> fetchNcrList() async {
    isLoading.value = true;
    try {
      final token = await LocalPreference.getAccessToken();

      String url =
          "${ApplicationUrl.baseUrl}checklists/ncr/?page=1&page_size=50";

      final singleRole = (await LocalPreference.getRole()).trim().toUpperCase();
      isMaker.value = singleRole.contains("MAKER");

      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("NCR List Response Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is List) {
          ncrList.value = parsed;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            ncrList.value = parsed['results'];
          } else if (parsed['data'] is List) {
            ncrList.value = parsed['data'];
          }
          if (parsed['summary'] is Map) {
            summaryData.value = parsed['summary'];
          }
        }
      } else {
        debugPrint("Error fetching NCR List: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error in fetchNcrList: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
