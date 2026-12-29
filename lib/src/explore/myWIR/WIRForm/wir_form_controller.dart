// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import '../../MIRForm/projects_model.dart';
import '../../MIRForm/users_model.dart';
import '../my_wirs_controller.dart';
import '../wir_model.dart';
import 'google_map_screen.dart';

class WIRController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  // Project and User Selection
  final projects = <Projects>[].obs;
  final users = <UserModel>[].obs;
  final selectedProject = Rx<Projects?>(null);
  final selectedUser = Rx<UserModel?>(null);
  final isLoadingProjects = false.obs;
  final isLoadingUsers = false.obs;
  final isSubmitting = false.obs;

  // Basic Details
  final projectNameController = TextEditingController();
  final inspectionRequestNoController = TextEditingController();
  final dateOfInspection = ''.obs;
  final dateOfSubmission = ''.obs;
  final timeOfInspection = ''.obs;
  final isEditMode = false.obs;
  final wirId = Rxn<int>();
  final originalWirData = Rxn<WirModel>();
  final originalClientLogoUrl = Rxn<String>();
  final originalPmcLogoUrl = Rxn<String>();
  final originalContractorLogoUrl = Rxn<String>();
  final hasNewClientLogo = false.obs;
  final hasNewPmcLogo = false.obs;
  final hasNewContractorLogo = false.obs;

  // Work Category
  final workCategorySelected = <String>[].obs;
  final workCategories = [
    'Civil',
    'PEB',
    'Infra Structure',
    'Mechanical',
    'Electrical',
    'Plumbing',
    'Fire Fighting',
    'ELV',
    'Landscape',
  ];

  // Location Details
  final locationGridlinesController = TextEditingController();
  final zoneController = TextEditingController();
  final wmsRefController = TextEditingController();
  final elementController = TextEditingController();

  // Description of work
  final descriptionOfWorkController = TextEditingController();

  // Logos
  final clientLogo = Rx<XFile?>(null);
  final pmcLogo = Rx<XFile?>(null);
  final contractorLogo = Rx<XFile?>(null);

  // Attachments - Changed structure to match API with file support
  final attachments = <Map<String, dynamic>>[
    {
      'title': 'Area of Inspection Requested, Marked in Key Plan',
      'key': 'att_key_plan',
      'uploaded': false,
      'file': null
    },
    {
      'title': 'Checklist of the Activity',
      'key': 'att_checklist',
      'uploaded': false,
      'file': null
    },
    {
      'title': 'MEP / Interface / Area Clearance Form',
      'key': 'att_clearance',
      'uploaded': false,
      'file': null
    },
    {
      'title': 'GFC / Shop Drawing / Matched or Referred',
      'key': 'att_drawing',
      'uploaded': false,
      'file': null
    },
    {
      'title': 'Other Documents',
      'key': 'att_other',
      'uploaded': false,
      'file': null
    },
  ].obs;

  // Other attachment text
  final attOtherTextController = TextEditingController();

  // Contractor
  final contractorNameController = TextEditingController();
  final contractorDateController = TextEditingController();
  late SignatureController contractorSignatureController;
  final contractorSignatureSaved = false.obs;
  final contractorSignatureBytes = Rx<Uint8List?>(null);

  // Consultant Comments
  final consultantCommentsController = TextEditingController();
  final selectedAction = ''.obs;
  final actions = ['A', 'B', 'C', 'D'];

  // Inspector fields
  final inspectorNameController = TextEditingController();
  final inspectorDateController = TextEditingController();
  late SignatureController inspectorSignatureController;
  final inspectorSignatureSaved = false.obs;
  final inspectorSignatureBytes = Rx<Uint8List?>(null);

  // Extra data fields
  final projectDisplayNameController = TextEditingController();
  final wirTitleController = TextEditingController();
  final requestNoteController = TextEditingController();
  final contractorRequiredActionsController = TextEditingController();

  // Forward comment
  final forwardCommentController = TextEditingController();

  // Expandable sections state
  final isProjectSelectionExpanded = true.obs;
  final isBasicDetailsExpanded = true.obs;
  final isWorkCategoryExpanded = true.obs;
  final isDescriptionLocationExpanded = true.obs;
  final isLogosExpanded = true.obs;
  final isAttachmentsExpanded = true.obs;
  final isContractorExpanded = true.obs;
  final isConsultantExpanded = true.obs;
  final isInspectorExpanded = true.obs;
  var isExtraDataExpanded = true.obs;

  @override
  void onInit() {
    super.onInit();
    contractorSignatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    inspectorSignatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );

    // Auto-select today's date for Date of Submission
    final now = DateTime.now();
    dateOfSubmission.value =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Set default WIR title
    wirTitleController.text = 'WORK INSPECTION REQUEST (WIR)';

    fetchProjects();
  }

  void initializeController({bool isEdit = false, WirModel? wirData}) async {
    isEditMode.value = isEdit;

    if (isEdit && wirData != null) {
      originalWirData.value = wirData;
      wirId.value = wirData.id;

      // Wait for projects to load before prefilling
      await fetchProjects();

      // Now prefill with loaded data
      await prefillDataFromWir(wirData);
    }
  }

  Future<void> prefillDataFromWir(WirModel wir) async {
    debugPrint('=== PREFILLING WIR DATA ===');

    // Basic Details
    inspectionRequestNoController.text = wir.inspectionRequestNo;
    dateOfSubmission.value = wir.dateOfSubmission;
    dateOfInspection.value = wir.dateOfInspection ?? '';
    timeOfInspection.value = wir.timeOfInspection;
    originalClientLogoUrl.value = wir.clientLogo;
    originalPmcLogoUrl.value = wir.pmcLogo;
    originalContractorLogoUrl.value = wir.contractorLogo;

    // Work details
    descriptionOfWorkController.text = wir.descriptionOfWork;
    workCategorySelected.value = List<String>.from(wir.workTypes);

    // Location Details
    locationGridlinesController.text = wir.locationGridlines;
    zoneController.text = wir.zoneArea;
    wmsRefController.text = wir.approvedWmsRefNo;
    elementController.text = wir.element;

    // Attachments boolean values - Mark as uploaded (but no actual files)
    attachments[0]['uploaded'] = wir.attKeyPlan;
    attachments[1]['uploaded'] = wir.attChecklist;
    attachments[2]['uploaded'] = wir.attClearance;
    attachments[3]['uploaded'] = wir.attDrawing;
    attachments[4]['uploaded'] = wir.attOther;
    attOtherTextController.text = wir.attOtherText;
    attachments.refresh();

    // Contractor Details
    contractorNameController.text = wir.contractorRepName;
    contractorDateController.text = wir.contractorRepSignDate ?? '';

    // Load Contractor Signature from network
    if (wir.contractorRepSign.isNotEmpty) {
      try {
        final signatureBytes =
            await _loadImageFromNetwork(wir.contractorRepSign);
        if (signatureBytes != null) {
          contractorSignatureBytes.value = signatureBytes;
          contractorSignatureSaved.value = true;
          debugPrint('✓ Contractor signature loaded');
        }
      } catch (e) {
        debugPrint('✗ Error loading contractor signature: $e');
      }
    }

    // Consultant Comments
    consultantCommentsController.text = wir.consultantComments;
    selectedAction.value = wir.decision;

    // Inspector Details
    inspectorNameController.text = wir.inspectorName;
    inspectorDateController.text = wir.inspectorSignDate ?? '';

    // Load Inspector Signature from network
    if (wir.inspectorSign != null && wir.inspectorSign!.isNotEmpty) {
      try {
        final signatureBytes = await _loadImageFromNetwork(wir.inspectorSign!);
        if (signatureBytes != null) {
          inspectorSignatureBytes.value = signatureBytes;
          inspectorSignatureSaved.value = true;
          debugPrint('✓ Inspector signature loaded');
        }
      } catch (e) {
        debugPrint('✗ Error loading inspector signature: $e');
      }
    }

    // Extra Data
    wirTitleController.text = wir.wirTitle;
    if (wir.extraData.isNotEmpty) {
      projectDisplayNameController.text =
          wir.extraData['project_display_name'] ?? '';
      requestNoteController.text = wir.extraData['request_note'] ?? '';
      contractorRequiredActionsController.text =
          wir.extraData['contractor_required_actions'] ?? '';
    }

    // Load Logos from network
    await _loadLogosFromNetwork(wir);

    // Set project and load users
    final project = projects.firstWhereOrNull((p) => p.id == wir.projectId);
    if (project != null) {
      selectedProject.value = project;
      projectNameController.text = project.name;
      projectDisplayNameController.text = project.name;

      // Wait for users to load
      await fetchUsers(project.id);

      // Set current assignee as selected user
      final user = users.firstWhereOrNull((u) => u.id == wir.currentAssignee);
      if (user != null) {
        selectedUser.value = user;
        debugPrint('✓ Selected user: ${user.username}');
      }
    }

    debugPrint('=== PREFILL COMPLETE ===');
  }

// Helper method to load images from network
  // Helper method to load images from network
  Future<Uint8List?> _loadImageFromNetwork(String url) async {
    try {
      if (url.isEmpty) return null;

      // If it's a relative URL, prepend base URL
      String fullUrl = url;
      if (!url.startsWith('http')) {
        fullUrl = '${ApplicationUrl.baseUrl}$url';
      }

      final response = await getHttp(fullUrl);
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      debugPrint('Error loading image from $url: $e');
      return null;
    }
  }

// Helper method to load logos from network (UPDATED)
  Future<void> _loadLogosFromNetwork(WirModel wir) async {
    // Load Client Logo
    if (wir.clientLogo != null && wir.clientLogo!.isNotEmpty) {
      try {
        final bytes = await _loadImageFromNetwork(wir.clientLogo!);
        if (bytes != null) {
          // Create XFile with network URL path so we can detect it later
          final tempFile =
              await _bytesToTempFile(bytes, 'client_logo_original.png');
          clientLogo.value = XFile(tempFile.path);
          // Mark as network file by storing original URL
          clientLogo.value!.name; // This will be the temp path
          debugPrint('✓ Client logo loaded from network');
        }
      } catch (e) {
        debugPrint('✗ Error loading client logo: $e');
      }
    }

    // Load PMC Logo
    if (wir.pmcLogo != null && wir.pmcLogo!.isNotEmpty) {
      try {
        final bytes = await _loadImageFromNetwork(wir.pmcLogo!);
        if (bytes != null) {
          final tempFile =
              await _bytesToTempFile(bytes, 'pmc_logo_original.png');
          pmcLogo.value = XFile(tempFile.path);
          debugPrint('✓ PMC logo loaded from network');
        }
      } catch (e) {
        debugPrint('✗ Error loading pmc logo: $e');
      }
    }

    // Load Contractor Logo
    if (wir.contractorLogo != null && wir.contractorLogo!.isNotEmpty) {
      try {
        final bytes = await _loadImageFromNetwork(wir.contractorLogo!);
        if (bytes != null) {
          final tempFile =
              await _bytesToTempFile(bytes, 'contractor_logo_original.png');
          contractorLogo.value = XFile(tempFile.path);
          debugPrint('✓ Contractor logo loaded from network');
        }
      } catch (e) {
        debugPrint('✗ Error loading contractor logo: $e');
      }
    }
  }

  Future<void> updateWIR() async {
    debugPrint('=== WIR UPDATE STARTED ===');

    // ... validation code ...
    if (dateOfInspection.value.isEmpty) {
      debugPrint("ERROR: No decision selected");
      Fluttertoast.showToast(
        msg: "Please Enter Date of Inspection",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (inspectorSignatureBytes.value == null) {
      debugPrint("ERROR: No inspector signature");
      Fluttertoast.showToast(
        msg: "Please Fill Inspector Signature",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (timeOfInspection.value.isEmpty) {
      debugPrint("ERROR: No decision selected");
      Fluttertoast.showToast(
        msg: "Please Enter time of Inspection",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (isEditMode.value) {
      final hasContractorDrawn = contractorSignatureController.isNotEmpty;
      final hasInspectorDrawn = inspectorSignatureController.isNotEmpty;
      final contractorSaved = contractorSignatureSaved.value;
      final inspectorSaved = inspectorSignatureSaved.value;

      if (hasContractorDrawn && !contractorSaved) {
        Fluttertoast.showToast(
            msg: 'Save the Contractor Signature first',
            backgroundColor: Colors.red);
        return;
      }
      if (hasInspectorDrawn && !inspectorSaved) {
        Fluttertoast.showToast(
            msg: 'Save the Inspector Signature first',
            backgroundColor: Colors.red);
        return;
      }
    }
    try {
      isSubmitting.value = true;
      debugPrint('Starting WIR update process...');

      final url =
          '${ApplicationUrl.baseUrl}users/wir/$wirId/'; // Added trailing slash
      debugPrint('API URL: $url');

      // Build extra_data object
      final extraData = {
        'project_display_name': projectDisplayNameController.text,
        'wir_title': wirTitleController.text,
        'request_note': requestNoteController.text,
        'contractor_required_actions': contractorRequiredActionsController.text,
      };

      // Build the data object for update
      final dataObject = {
        'project_id': selectedProject.value!.id,
        'date_of_submission': dateOfSubmission.value,
        'inspection_request_no': inspectionRequestNoController.text,
        'date_of_inspection': dateOfInspection.value,
        'time_of_inspection': timeOfInspection.value,
        'description_of_work': descriptionOfWorkController.text,
        'work_types': workCategorySelected.toList(),
        'location_gridlines': locationGridlinesController.text,
        'zone_area': zoneController.text,
        'approved_wms_ref_no': wmsRefController.text,
        'element': elementController.text,
        'att_key_plan': attachments[0]['uploaded'] ?? false,
        'att_checklist': attachments[1]['uploaded'] ?? false,
        'att_clearance': attachments[2]['uploaded'] ?? false,
        'att_drawing': attachments[3]['uploaded'] ?? false,
        'att_other': attachments[4]['uploaded'] ?? false,
        'att_other_text': attOtherTextController.text,
        'consultant_comments': consultantCommentsController.text,
        'decision': selectedAction.value,
        'contractor_rep_name': contractorNameController.text,
        'contractor_rep_sign_date': contractorDateController.text.isEmpty
            ? null
            : contractorDateController.text,
        'inspector_name': inspectorNameController.text,
        'inspector_sign_date': inspectorDateController.text.isEmpty
            ? null
            : inspectorDateController.text,
        'extra_data': extraData,
      };

      debugPrint('--- UPDATE DATA OBJECT ---');
      debugPrint('Data JSON: ${jsonEncode(dataObject)}');

      // CHANGED: Use patchHttp instead of patchHttpTokenAttachments
      final response = await patchHttp(url, jsonEncode(dataObject));

      debugPrint('--- API RESPONSE ---');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✓ SUCCESS: WIR updated successfully');
        Fluttertoast.showToast(
          msg: 'WIR updated successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG,
        );
        Get.back(result: true);
      } else {
        debugPrint('✗ FAILURE: Status ${response.statusCode}');
        try {
          final error = json.decode(response.body);
          Fluttertoast.showToast(
            msg: error['message'] ?? error['detail'] ?? 'Failed to update WIR',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        } catch (e) {
          Fluttertoast.showToast(
            msg: 'Failed to update WIR (${response.statusCode})',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('=== EXCEPTION CAUGHT ===');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isSubmitting.value = false;
      debugPrint('=== WIR UPDATE ENDED ===\n');
    }
  }

  // Fetch Projects
  Future<void> fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      final orgID = await LocalPreference.getOrg();
      if (orgID == null) {
        Fluttertoast.showToast(
          msg: 'Organization ID not found',
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }

      String url =
          '${ApplicationUrl.baseUrl}projects/projects/by_ownership/?organization_id=$orgID';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        projects.value = data.map((json) => Projects.fromJson(json)).toList();
        debugPrint('✓ Loaded ${projects.length} projects');
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to load projects',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error loading projects: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoadingProjects.value = false;
    }
  }

  Future<void> fetchUsers(int projectId) async {
    try {
      isLoadingUsers.value = true;
      users.clear();
      selectedUser.value = null;
      String url =
          '${ApplicationUrl.baseUrl}users/by-project/?project_id=$projectId';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        users.value = data.map((json) => UserModel.fromJson(json)).toList();
        debugPrint('✓ Loaded ${users.length} users for project $projectId');
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to load users',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error loading users: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoadingUsers.value = false;
    }
  }

  void onProjectSelected(Projects? project) {
    selectedProject.value = project;
    if (project != null) {
      projectNameController.text = project.name;
      projectDisplayNameController.text = project.name;
      fetchUsers(project.id);
    } else {
      projectNameController.clear();
      projectDisplayNameController.clear();
      users.clear();
      selectedUser.value = null;
    }
  }

  // Logo Picker Methods
  // Logo Picker Methods - UPDATED
  Future<void> pickLogo(String type) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        if (type == 'client') {
          clientLogo.value = image;
          hasNewClientLogo.value = true; // Mark as new
          // Upload immediately in edit mode
          if (isEditMode.value && wirId.value != null) {
            await updateClientLogoToAPI(wirId.value!);
          }
        } else if (type == 'pmc') {
          pmcLogo.value = image;
          hasNewPmcLogo.value = true; // Mark as new
          // Upload immediately in edit mode
          if (isEditMode.value && wirId.value != null) {
            await updatePmcLogoToAPI(wirId.value!);
          }
        } else if (type == 'contractor') {
          contractorLogo.value = image;
          hasNewContractorLogo.value = true; // Mark as new
          // Upload immediately in edit mode
          if (isEditMode.value && wirId.value != null) {
            await updateContractorLogoToAPI(wirId.value!);
          }
        }

        Get.snackbar('Success', '$type logo selected',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick logo: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  /// Upload PMC logo to specific API endpoint in edit mode
  Future<void> updatePmcLogoToAPI(int wirId) async {
    if (pmcLogo.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/logos/';
      debugPrint('Uploading PMC logo to $url');

      // Convert image to temp file same pattern as signature
      final file = File(pmcLogo.value!.path);
      final bytes = await file.readAsBytes();
      final logoTempFile = await _bytesToTempFile(bytes, 'pmc_logo.png');

      // Empty form fields - MUST be Map<String, String> not Map<String, dynamic>
      final fields = <String, String>{}; // Changed from <String, dynamic>

      // Single attachment - logo file
      final List<File> attachmentFiles = [logoTempFile];
      final List<String> fieldNames = [
        'pmc_logo'
      ]; // Matches expected field name

      // binary payload
      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      debugPrint('Upload response status: ${response.statusCode}');
      debugPrint('Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'PMC logo uploaded successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
        hasNewPmcLogo.value = false; // Reset flag after successful upload
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to upload PMC logo',
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error uploading PMC logo: $e');
      Fluttertoast.showToast(
        msg: 'Network error uploading logo',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  /// Upload contractor logo to specific API endpoint in edit mode
  Future<void> updateContractorLogoToAPI(int wirId) async {
    if (contractorLogo.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/logos/';
      debugPrint('Uploading contractor logo to $url');

      // Convert image to temp file same pattern as signature
      final file = File(contractorLogo.value!.path);
      final bytes = await file.readAsBytes();
      final logoTempFile = await _bytesToTempFile(bytes, 'contractor_logo.png');

      // Empty form fields - MUST be Map<String, String> not Map<String, dynamic>
      final fields = <String, String>{}; // Changed from <String, dynamic>

      // Single attachment - logo file
      final List<File> attachmentFiles = [logoTempFile];
      final List<String> fieldNames = [
        'contractor_logo'
      ]; // Matches expected field name

      // binary payload
      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      debugPrint('Upload response status: ${response.statusCode}');
      debugPrint('Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Contractor logo uploaded successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
        hasNewContractorLogo.value =
            false; // Reset flag after successful upload
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to upload contractor logo',
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error uploading contractor logo: $e');
      Fluttertoast.showToast(
        msg: 'Network error uploading logo',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  // Upload client logo to specific API endpoint in edit mode
  // Upload client logo to specific API endpoint in edit mode using postHttpTokenAttchement
  Future<void> updateClientLogoToAPI(int wirId) async {
    if (clientLogo.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/logos/';
      debugPrint('Uploading client logo to: $url');

      // Convert image to temp file (same pattern as signature)
      final file = File(clientLogo.value!.path);
      final bytes = await file.readAsBytes();
      final logoTempFile = await _bytesToTempFile(bytes, 'client_logo.png');

      // Empty form fields - MUST be Map<String, String> not Map<String, dynamic>
      final fields = <String, String>{}; // Changed from <String, dynamic>

      // Single attachment - logo file
      final List<File> attachmentFiles = [logoTempFile];
      final List<String> fieldNames = [
        'client_logo'
      ]; // Matches expected field name (binary payload)

      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      debugPrint('Upload response status: ${response.statusCode}');
      debugPrint('Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Client logo uploaded successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
        hasNewClientLogo.value = false; // Reset flag after successful upload
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to upload client logo',
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error uploading client logo: $e');
      Fluttertoast.showToast(
        msg: 'Network error uploading logo',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> saveContractorSignatureToAPI(int wirId) async {
    if (contractorSignatureBytes.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/sign-contractor/';
      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // Prepare signature as temp file (like submitForm)
      final signatureTempFile = await _bytesToTempFile(
          contractorSignatureBytes.value!, 'contractor_signature.png');

      // Form fields (JSON-like structure)
      final fields = {
        "name": contractorNameController.text,
        "sign_date": dateString,
      };

      // Single attachment: signature file
      final List<File> attachmentFiles = [signatureTempFile];
      final List<String> fieldNames = [
        'signature'
      ]; // Matches expected field name

      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Contractor signature saved to server',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to save contractor signature',
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error saving contractor signature: $e');
      Fluttertoast.showToast(
        msg: 'Network error saving signature',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> saveInspectorSignatureToAPI(int wirId) async {
    if (inspectorSignatureBytes.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/wir/$wirId/sign-inspector/';
      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // Prepare signature as temp file (like submitForm)
      final signatureTempFile = await _bytesToTempFile(
          inspectorSignatureBytes.value!, 'inspector_signature.png');

      // Form fields (JSON-like structure)
      final fields = {
        "name": inspectorNameController.text,
        "sign_date": dateString,
      };

      // Single attachment: signature file
      final List<File> attachmentFiles = [signatureTempFile];
      final List<String> fieldNames = [
        'signature'
      ]; // Matches expected field name

      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Inspector signature saved to server',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to save inspector signature',
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error saving inspector signature: $e');
      Fluttertoast.showToast(
        msg: 'Network error saving signature',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> saveSignature(String type) async {
    SignatureController controller;
    if (type == 'contractor') {
      controller = contractorSignatureController;
    } else {
      controller = inspectorSignatureController;
    }

    if (controller.isNotEmpty) {
      final signature = await controller.toPngBytes();
      if (signature == null) {
        Get.snackbar(
          'Error',
          'Failed to export signature',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      if (type == 'contractor') {
        contractorSignatureBytes.value = signature;
        contractorSignatureSaved.value = true;
        contractorDateController.text = dateString;
      } else {
        inspectorSignatureBytes.value = signature;
        inspectorSignatureSaved.value = true;
        inspectorDateController.text = dateString;
      }

      Get.snackbar(
        'Success',
        'Signature saved with current date',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        'Please draw signature first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    if (isEditMode.value && wirId.value != null) {
      if (type == 'contractor') {
        await saveContractorSignatureToAPI(wirId.value!);
      } else {
        await saveInspectorSignatureToAPI(wirId.value!);
      }
    }
  }

  // Add this method to WIRController class
  Future<void> openLocationPicker() async {
    final result = await Get.to(() => GoogleMapScreen(
          initialLocation: locationGridlinesController.text,
        ));

    if (result != null && result is String) {
      locationGridlinesController.text = result;
      Get.snackbar(
        'Success',
        'Location updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  void clearSignature(String type) {
    if (type == 'contractor') {
      contractorSignatureController.clear();
      contractorSignatureSaved.value = false;
      contractorSignatureBytes.value = null;
    } else {
      inspectorSignatureController.clear();
      inspectorSignatureSaved.value = false;
      inspectorSignatureBytes.value = null;
    }
  }

  void toggleWorkCategory(String category) {
    if (workCategorySelected.contains(category)) {
      workCategorySelected.remove(category);
    } else {
      workCategorySelected.add(category);
    }
  }

  void pickDate(BuildContext context, TextEditingController controller) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      controller.text =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  void pickTime(BuildContext context, TextEditingController controller) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      controller.text = time.format(context);
    }
  }

  void pickDateRx(BuildContext context, RxString dateVariable) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      dateVariable.value =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  void pickTimeRx(BuildContext context, RxString timeVariable) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      timeVariable.value = time.format(context);
    }
  }

  // File Picker for attachments (supports PDF, Excel, Word, Images)
  Future<void> uploadAttachment(int index) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'jpg',
          'jpeg',
          'png'
        ],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        attachments[index]['file'] = file;
        attachments[index]['uploaded'] = true;
        attachments.refresh();

        Get.snackbar(
          'Success',
          'File attached: ${result.files.single.name}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick file: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removeAttachment(int index) {
    attachments[index]['file'] = null;
    attachments[index]['uploaded'] = false;
    attachments.refresh();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<File> _bytesToTempFile(Uint8List bytes, String fileName) async {
    final dir = Directory.systemTemp;
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void submitForm() async {
    debugPrint('=== WIR SUBMISSION STARTED ===');

    // Validation
    if (selectedProject.value == null) {
      debugPrint('ERROR: No project selected');
      Get.snackbar('Error', 'Please select a project');
      return;
    }

    if (contractorSignatureBytes.value == null) {
      debugPrint("ERROR: No contractor signature");
      Fluttertoast.showToast(
        msg: "Please Fill Contractor Signature",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (selectedUser.value == null) {
      debugPrint('ERROR: No user selected');
      Get.snackbar('Error', 'Please select a user');
      return;
    }

    if (dateOfInspection.value.isEmpty) {
      debugPrint("ERROR: No decision selected");
      Fluttertoast.showToast(
        msg: "Please Enter Date of Inspection",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (timeOfInspection.value.isEmpty) {
      debugPrint("ERROR: No decision selected");
      Fluttertoast.showToast(
        msg: "Please Enter time of Inspection",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
      return;
    }

    if (inspectionRequestNoController.text.isEmpty) {
      debugPrint('ERROR: Inspection Request No is empty');
      Get.snackbar('Error', 'Inspection Request Number is required');
      return;
    }

    try {
      isSubmitting.value = true;
      debugPrint('Starting WIR submission process...');

      final url = '${ApplicationUrl.baseUrl}users/wir/full-create/';
      debugPrint('API URL: $url');

      // Build extra_data object
      final extraData = {
        'project_display_name': projectDisplayNameController.text,
        'wir_title': wirTitleController.text,
        'request_note': requestNoteController.text,
        'contractor_required_actions': contractorRequiredActionsController.text,
      };

      // Build the data object matching the working payload structure
      final dataObject = {
        'project_id': selectedProject.value!.id,
        'date_of_submission': dateOfSubmission.value,
        // 'client_name':"Horizon",
        'inspection_request_no': inspectionRequestNoController.text,
        'date_of_inspection': dateOfInspection.value,
        'time_of_inspection': timeOfInspection.value,
        'description_of_work': descriptionOfWorkController.text,
        'work_types': workCategorySelected.toList(),
        'location_gridlines': locationGridlinesController.text,
        'zone_area': zoneController.text,
        'approved_wms_ref_no': wmsRefController.text,
        'element': elementController.text,
        'att_key_plan': attachments[0]['uploaded'] ?? false,
        'att_checklist': attachments[1]['uploaded'] ?? false,
        'att_clearance': attachments[2]['uploaded'] ?? false,
        'att_drawing': attachments[3]['uploaded'] ?? false,
        'att_other': attachments[4]['uploaded'] ?? false,
        'att_other_text': attOtherTextController.text,
        'consultant_comments': consultantCommentsController.text,
        'decision':
            selectedAction.value.isEmpty ? 'NONE' : selectedAction.value,
        'contractor_rep_name': contractorNameController.text,
        'contractor_rep_sign_date': contractorDateController.text.isEmpty
            ? null
            : contractorDateController.text,
        'inspector_name': inspectorNameController.text,
        'inspector_sign_date': inspectorDateController.text.isEmpty
            ? null
            : inspectorDateController.text,
        'extra_data': extraData,
        'forward_to_user_id': selectedUser.value!.id,
        'forward_comment': forwardCommentController.text,
      };

      final fields = {
        'data': jsonEncode(dataObject),
      };

      debugPrint('--- DATA OBJECT ---');
      debugPrint('Data JSON: ${jsonEncode(dataObject)}');

      // Prepare attachments
      final List<File> attachmentFiles = [];
      final List<String> fieldNames = [];

      debugPrint('--- ATTACHMENTS ---');

      // Client Logo
      if (clientLogo.value != null) {
        try {
          final file = File(clientLogo.value!.path);
          final exists = await file.exists();
          final size = exists ? await file.length() : 0;
          debugPrint('Client Logo: ${clientLogo.value!.path}');
          debugPrint(' Exists: $exists, Size: $size bytes');
          if (exists) {
            attachmentFiles.add(file);
            fieldNames.add('client_logo');
          }
        } catch (e) {
          debugPrint(' ERROR with client logo: $e');
        }
      }

      // PMC Logo
      if (pmcLogo.value != null) {
        try {
          final file = File(pmcLogo.value!.path);
          final exists = await file.exists();
          final size = exists ? await file.length() : 0;
          debugPrint('PMC Logo: ${pmcLogo.value!.path}');
          debugPrint(' Exists: $exists, Size: $size bytes');
          if (exists) {
            attachmentFiles.add(file);
            fieldNames.add('pmc_logo');
          }
        } catch (e) {
          debugPrint(' ERROR with pmc logo: $e');
        }
      }

      // Contractor Logo
      if (contractorLogo.value != null) {
        try {
          final file = File(contractorLogo.value!.path);
          final exists = await file.exists();
          final size = exists ? await file.length() : 0;
          debugPrint('Contractor Logo: ${contractorLogo.value!.path}');
          debugPrint(' Exists: $exists, Size: $size bytes');
          if (exists) {
            attachmentFiles.add(file);
            fieldNames.add('contractor_logo');
          }
        } catch (e) {
          debugPrint(' ERROR with contractor logo: $e');
        }
      }

      // Process checklist files (from attachments)
      for (int i = 0; i < attachments.length; i++) {
        if (attachments[i]['file'] != null) {
          try {
            final file = attachments[i]['file'] as File;
            final exists = await file.exists();
            final size = exists ? await file.length() : 0;
            debugPrint('Checklist File ${i + 1}: ${file.path}');
            debugPrint(' Exists: $exists, Size: $size bytes');
            if (exists) {
              attachmentFiles.add(file);
              fieldNames
                  .add('checklist_files'); // All files go under same field name
            }
          } catch (e) {
            debugPrint(' ERROR with checklist file ${i + 1}: $e');
          }
        }
      }

      // Contractor Signature
      if (contractorSignatureBytes.value != null) {
        try {
          debugPrint(
              'Contractor Signature: Converting bytes (${contractorSignatureBytes.value!.length} bytes)');
          final temp = await _bytesToTempFile(
            contractorSignatureBytes.value!,
            'contractor_signature.png',
          );
          final exists = await temp.exists();
          final size = exists ? await temp.length() : 0;
          debugPrint(' Temp file: ${temp.path}');
          debugPrint(' Exists: $exists, Size: $size bytes');
          if (exists) {
            attachmentFiles.add(temp);
            fieldNames.add('contractor_signature');
          }
        } catch (e) {
          debugPrint(' ERROR with contractor signature: $e');
        }
      }
      // Inspector Signature
      if (inspectorSignatureBytes.value != null) {
        try {
          debugPrint(
              "Inspector Signature: Converting bytes ${inspectorSignatureBytes.value!.length} bytes...");
          final temp = await _bytesToTempFile(
            inspectorSignatureBytes.value!,
            'inspector_signature.png',
          );
          final exists = await temp.exists();
          final size = exists ? await temp.length() : 0;
          debugPrint("  Temp file: ${temp.path}");
          debugPrint("  Exists: $exists, Size: $size bytes");
          if (exists) {
            attachmentFiles.add(temp);
            fieldNames.add('inspector_signature');
          }
        } catch (e) {
          debugPrint("  ERROR with inspector signature: $e");
        }
      }

      debugPrint('--- SUMMARY ---');
      debugPrint('Total attachments: ${attachmentFiles.length}');
      debugPrint('Field names: ${fieldNames.join(", ")}');
      debugPrint('Calling API...');

      final response = await postHttpTokenAttchement(
          url, fields, attachmentFiles, fieldNames);

      debugPrint('--- API RESPONSE ---');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('Response Headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final controller = Get.find<MyWirsController>();
        await controller.fetchWirs();

        debugPrint('✓ SUCCESS: WIR submitted successfully');
        Fluttertoast.showToast(
          msg: 'WIR submitted successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG,
        );
        Get.back();
      } else {
        debugPrint('✗ FAILURE: Status ${response.statusCode}');
        try {
          final error = json.decode(response.body);
          debugPrint('Error details: ${error.toString()}');
          Fluttertoast.showToast(
            msg: error['message'] ?? error['detail'] ?? 'Failed to submit WIR',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        } catch (e) {
          debugPrint('Could not parse error response: $e');
          Fluttertoast.showToast(
            msg: 'Failed to submit WIR (${response.statusCode})',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('=== EXCEPTION CAUGHT ===');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isSubmitting.value = false;
      debugPrint('=== WIR SUBMISSION ENDED ===\n');
    }
  }

  @override
  void onClose() {
    projectNameController.dispose();
    inspectionRequestNoController.dispose();
    locationGridlinesController.dispose();
    wmsRefController.dispose();
    elementController.dispose();
    contractorNameController.dispose();
    contractorDateController.dispose();
    consultantCommentsController.dispose();
    inspectorNameController.dispose();
    inspectorDateController.dispose();
    descriptionOfWorkController.dispose();
    projectDisplayNameController.dispose();
    wirTitleController.dispose();
    requestNoteController.dispose();
    contractorRequiredActionsController.dispose();
    attOtherTextController.dispose();
    forwardCommentController.dispose();
    contractorSignatureController.dispose();
    inspectorSignatureController.dispose();
    super.onClose();
  }
}
