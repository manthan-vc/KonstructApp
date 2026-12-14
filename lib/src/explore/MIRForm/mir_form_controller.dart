// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../constant/color_constant.dart';
import '../../../constant/function_constant.dart';
import '../../../widget/custom_text_t.dart';
import '../myMIRs/mir_model.dart';
import '../myMIRs/my_mirs_controller.dart';
import '../myMIRs/my_mirs_screen.dart';
import '../myWIR/WIRForm/google_map_screen.dart';
import 'projects_model.dart';
import 'users_model.dart';

class MaterialInspectionReportController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  // Selection Section
  // final projects = <Accesses>[].obs;
  // final projects = <ProjectModel>[].obs;
  final users = <UserModel>[].obs;
  final selectedProject = Rx<Accesses?>(null);
  // final selectedProject = Rx<ProjectModel?>(null);
  final selectedUser = Rx<UserModel?>(null);
  RxBool isInHouse = false.obs;
  RxList<UserModel> filteredUsers = <UserModel>[].obs;
  RxInt? selectedProjectId;

  final isLoadingProjects = false.obs;
  final isLoadingUsers = false.obs;
  final isSubmitting = false.obs;

  final selectionExpanded = true.obs;
  final headerExpanded = true.obs;
  final materialDetailsExpanded = true.obs;
  final inspectionExpanded = true.obs;
  final quantitiesExpanded = true.obs;
  final isEditMode = false.obs;
  final additionalInfoExpanded = true.obs;
  final additionalDisplayNameController = TextEditingController();
  final additionalDescriptionController = TextEditingController();
  final additionalAttachments = <File>[].obs;
  final mirId = Rxn<int>();
  final originalMirData = Rxn<dynamic>();
  final originalLogoUrl = Rxn<String>();
  final hasNewLogo = false.obs;

  // final isInHouse = true.obs;

  // Logo
  final logoImage = Rx<XFile?>(null);

  // Header
  final mirNoController = TextEditingController();
  final manufacturerNameController = TextEditingController();
  final certificateNoController = TextEditingController();
  final selectedDate = Rx<DateTime?>(null);
  final certificateDate = Rx<DateTime?>(null);
  final supplierQcDate = Rx<DateTime?>(null);

  // Additional Header Fields
  final imsTitleController = TextEditingController();
  final reportTitleController = TextEditingController();
  final companyNameController = TextEditingController();

  // Material Details
  final materialIdController = TextEditingController();
  final materialNameController = TextEditingController();
  final materialSpecController = TextEditingController();
  final materialDescController = TextEditingController();
  final materialUniqueIdController = TextEditingController();
  final materialImagesCaptionController = TextEditingController();

  final materialImages = <File>[].obs; // for material_images
  final attachmentFile = Rx<XFile?>(null); // for attachments

  // Inspection - Supplier
  final supplierInternalQualityController = TextEditingController();
  final supplierTestDetailsController = TextEditingController();
  final supplierMinLimitController = TextEditingController();
  final supplierMaxLimitController = TextEditingController();

  // Inspection - Actual
  final actualInspectionDetailsController = TextEditingController();
  final actualMinLimitController = TextEditingController();
  final actualMaxLimitController = TextEditingController();

  final testInProcessCompatibility = false.obs;
  final otherTestDetailsController = TextEditingController();

  // Additional Inspection Fields
  final detailsOfInspectionController = TextEditingController();
  final visualTestResultController = TextEditingController();
  final criteriaTestResultController = TextEditingController();
  final supplierQcReportNoController = TextEditingController();

  // STC fields
  final stcMinLimitController = TextEditingController();
  final stcMaxLimitController = TextEditingController();
  final inspectionMinLimitController = TextEditingController();
  final inspectionMaxLimitController = TextEditingController();
  final inspectionActualValueController = TextEditingController();
  final stcParameterNameController = TextEditingController();
  final processCompatibilityTestController = TextEditingController();
  final otherRequiredTestsController = TextEditingController();

  // Checkbox states for test results
  final supplierTestAccepted = false.obs;
  final actualInspectionAccepted = false.obs;

  // Quantities
  final locationController = TextEditingController();
  final totalQtyController = TextEditingController();
  final acceptedQtyController = TextEditingController();
  final rejectedQtyController = TextEditingController();
  final rejectionReasonController = TextEditingController();

  // Attachments meta
  // final attachmentsNameController = TextEditingController();
  // final attachmentsDescriptionController = TextEditingController();

  // Signatures section
  final storeTeamNameController = TextEditingController();
  final qcTeamNameController = TextEditingController();
  final projectInchargeNameController = TextEditingController();

  final storeTeamSignDate = Rx<DateTime?>(null);
  final qcTeamSignDate = Rx<DateTime?>(null);
  final projectInchargeSignDate = Rx<DateTime?>(null);

  // Forward comment
  final forwardCommentController = TextEditingController();

  // Signatures
  late SignatureController qcSignatureController;
  late SignatureController storeSignatureController;
  late SignatureController projectSignatureController;

  final qcSignatureSaved = false.obs;
  final storeSignatureSaved = false.obs;
  final projectSignatureSaved = false.obs;

  final qcSignatureBytes = Rx<Uint8List?>(null);
  final storeSignatureBytes = Rx<Uint8List?>(null);
  final projectSignatureBytes = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();

    qcSignatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    storeSignatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    projectSignatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );

    // Set default Arkade logo
    // _setDefaultLogo();

    fetchProjects();
    companyNameController.text = "ARKADE DEVELOPERS LTD";
  }

  // Future<void> _setDefaultLogo() async {
  //   final byteData = await rootBundle.load('assets/image/arkadeLogo.png');
  //   final file = File('${(await getTemporaryDirectory()).path}/arkadeLogo.png');
  //   await file.writeAsBytes(byteData.buffer.asUint8List());
  //
  //   logoImage.value = XFile(file.path);
  //   hasNewLogo.value = false;
  // }

  void initializeController({bool isEdit = false, dynamic mirData}) async {
    isEditMode.value = isEdit;
    if (isEdit && mirData != null) {
      originalMirData.value = mirData;

      // Cast to MirModel and access property directly
      final MirModel mir = mirData as MirModel;
      mirId.value = mir.id; // ✅ Use property access instead of map access

      // Wait for projects to load before prefilling
      // await fetchProjects();
      //projects.value = await LocalPreference.getAccessList() ?? [];

      // Now prefill with loaded data
      await prefillDataFromMir(mir); // Pass the MirModel object
    }
  }

  Future<XFile?> urlToXFile(String imageUrl) async {
    try {
      final response = await getHttp(imageUrl);

      if (response.statusCode == 200) {
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/arkade.png';

        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        return XFile(file.path);
      }
    } catch (e) {
      log("Image download error: $e");
    }

    return null;
  }

// Add prefill method
  // Add this helper method to load signatures from network
  Future<void> _loadSignatureFromNetwork(String url, String type) async {
    try {
      if (url.isEmpty) return;

      String fullUrl = url;
      if (!url.startsWith('http')) {
        fullUrl = '${ApplicationUrl.baseUrl}$url';
      }

      debugPrint('Loading $type signature from: $fullUrl');
      final response = await getHttp(fullUrl);

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;

        // Set the signature bytes and mark as saved
        if (type == 'store') {
          storeSignatureBytes.value = bytes;
          storeSignatureSaved.value = true;
          debugPrint(
              '✓ Store signature loaded from network (${bytes.length} bytes)');
        } else if (type == 'qc') {
          qcSignatureBytes.value = bytes;
          qcSignatureSaved.value = true;
          debugPrint(
              '✓ QC signature loaded from network (${bytes.length} bytes)');
        } else if (type == 'project') {
          projectSignatureBytes.value = bytes;
          projectSignatureSaved.value = true;
          debugPrint(
              '✓ Project signature loaded from network (${bytes.length} bytes)');
        }
      } else {
        debugPrint('✗ Failed to load $type signature: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('✗ Error loading $type signature: $e');
    }
  }

// Updated prefillDataFromMir method
  Future<void> prefillDataFromMir(MirModel mir) async {
    debugPrint("🔄 PREFILLING MIR DATA");

    // Header Section
    mirNoController.text = mir.mirNumber;
    manufacturerNameController.text = mir.manufacturerName;
    certificateNoController.text = mir.certificateNo;

    // Parse dates
    if (mir.date != null) {
      try {
        selectedDate.value = DateTime.parse(mir.date!);
      } catch (e) {
        debugPrint('Error parsing date: $e');
      }
    }
    if (mir.certificateDate != null) {
      try {
        certificateDate.value = DateTime.parse(mir.certificateDate!);
      } catch (e) {
        debugPrint('Error parsing certificate date: $e');
      }
    }
    if (mir.supplierQcReportDate != null) {
      try {
        supplierQcDate.value = DateTime.parse(mir.supplierQcReportDate!);
      } catch (e) {
        debugPrint('Error parsing supplier QC date: $e');
      }
    }

    // Additional Header Fields
    imsTitleController.text = mir.imsTitle;
    reportTitleController.text = mir.reportTitle;
    companyNameController.text = mir.companyName;

    // Material Details
    materialIdController.text = mir.materialId;
    materialNameController.text = mir.materialName;
    materialSpecController.text = mir.materialSpecification;
    materialDescController.text = mir.materialDescription;
    materialUniqueIdController.text = mir.materialUniqueId;

    // Inspection Details
    detailsOfInspectionController.text = mir.detailsOfInspection;
    visualTestResultController.text = mir.visualTestResult;
    criteriaTestResultController.text = mir.criteriaTestResult;
    supplierQcReportNoController.text = mir.supplierQcReportNo;

    // STC fields
    // stcMinLimitController.text = mir.stcMinLimit?.toString() ?? "";
    stcMinLimitController.text = mir.stcMinLimitTxt?.toString() ?? "";
    // stcMaxLimitController.text = mir.stcMaxLimit?.toString() ?? "";
    stcMaxLimitController.text = mir.stcMaxLimitTxt?.toString() ?? "";
    // inspectionMinLimitController.text = mir.inspectionMinLimit?.toString() ?? "";
    inspectionMinLimitController.text =
        mir.inspectionMinLimitTxt?.toString() ?? "";
    // inspectionMaxLimitController.text = mir.inspectionMaxLimit?.toString() ?? "";
    inspectionMaxLimitController.text =
        mir.inspectionMaxLimitTxt?.toString() ?? "";
    // inspectionActualValueController.text = mir.inspectionActualValue?.toString() ?? "";
    inspectionActualValueController.text =
        mir.inspectionActualValueTxt?.toString() ?? "";
    stcParameterNameController.text =
        mir.stcDocReference; // Fixed: was commented out
    processCompatibilityTestController.text = mir.processCompatibilityTest;
    otherRequiredTestsController.text = mir.otherRequiredTests;

    // Checkbox states (with null-safe handling for backward compatibility)
    try {
      supplierTestAccepted.value =
          (originalMirData.value?['stc_parameter_name'] ?? false) as bool;
      actualInspectionAccepted.value =
          (originalMirData.value?['inspection_actual_value_txt'] ?? false)
              as bool;
    } catch (e) {
      debugPrint(
          'Note: Checkbox fields not found in existing MIR data (expected for older records)');
    }

    // Quantities
    locationController.text = mir.location;
    // totalQtyController.text = mir.totalQty ?? "";
    totalQtyController.text = mir.totalQtyTxt ?? "";
    // acceptedQtyController.text = mir.acceptedQty ?? "";
    acceptedQtyController.text = mir.acceptedQtyTxt ?? "";
    // rejectedQtyController.text = mir.rejectedQty ?? "";
    rejectedQtyController.text = mir.rejectedQtyTxt ?? "";
    rejectionReasonController.text = mir.rejectionReason;

    // Signatures - Names
    storeTeamNameController.text = mir.storeTeamName;
    qcTeamNameController.text = mir.qcTeamName;
    projectInchargeNameController.text = mir.projectInchargeName;

    // Parse signature dates
    if (mir.storeTeamSignDate != null) {
      try {
        storeTeamSignDate.value = DateTime.parse(mir.storeTeamSignDate!);
      } catch (e) {
        debugPrint('Error parsing store team sign date: $e');
      }
    }
    if (mir.qcTeamSignDate != null) {
      try {
        qcTeamSignDate.value = DateTime.parse(mir.qcTeamSignDate!);
      } catch (e) {
        debugPrint('Error parsing QC team sign date: $e');
      }
    }
    if (mir.projectInchargeSignDate != null) {
      try {
        projectInchargeSignDate.value =
            DateTime.parse(mir.projectInchargeSignDate!);
      } catch (e) {
        debugPrint('Error parsing project incharge sign date: $e');
      }
    }

    // Load signature images from network URLs
    debugPrint('📝 Loading signatures...');
    if (mir.storeTeamSign != null && mir.storeTeamSign!.isNotEmpty) {
      await _loadSignatureFromNetwork(mir.storeTeamSign!, 'store');
    }
    if (mir.qcTeamSign != null && mir.qcTeamSign!.isNotEmpty) {
      await _loadSignatureFromNetwork(mir.qcTeamSign!, 'qc');
    }
    if (mir.projectInchargeSign != null &&
        mir.projectInchargeSign!.isNotEmpty) {
      await _loadSignatureFromNetwork(mir.projectInchargeSign!, 'project');
    }

    // Store original logo URL
    originalLogoUrl.value = mir.logo;

    // Load logo from network if available
    if (mir.logo != null && mir.logo!.isNotEmpty) {
      debugPrint('🖼️ Loading logo...');
      await _loadLogoFromNetwork(mir.logo!);
    }

    // Set project and load users
    debugPrint('👥 Setting project and loading users...');
    // final project = projects.firstWhereOrNull((p) => p.projectId == mir.projectId);
    final project = await LocalPreference.getSelectedProject();
    if (project != null) {
      selectedProject.value = project;
      await fetchUsers(project.projectId ?? 0);
    } else {
      debugPrint('⚠️ Project not found with ID: ${mir.projectId}');
    }

    // Set current assignee if available
    final user = users.firstWhereOrNull((u) => u.id == mir.currentAssignee);
    if (user != null) {
      selectedUser.value = user;
      debugPrint('✓ Current assignee set: ${user.username}');
    } else {
      debugPrint('⚠️ User not found with ID: ${mir.currentAssignee}');
    }

    debugPrint("✅ PREFILL COMPLETE");
  }

  Future<void> pickAdditionalAttachments() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      );

      if (result != null) {
        List<File> files = result.paths.map((path) => File(path!)).toList();

        // Separate images and non-image files
        List<File> imageFiles = [];
        List<File> nonImageFiles = [];

        for (var file in files) {
          final fileName = file.path.toLowerCase();
          if (fileName.endsWith('.jpg') ||
              fileName.endsWith('.jpeg') ||
              fileName.endsWith('.png')) {
            imageFiles.add(file);
          } else {
            nonImageFiles.add(file);
          }
        }

        // Compress image files
        if (imageFiles.isNotEmpty) {
          debugPrint('📦 Compressing ${imageFiles.length} image file(s)...');
          final compressedImages = await _compressMultipleImages(imageFiles);
          additionalAttachments.addAll(compressedImages);
        }

        // Add non-image files directly (PDF, DOC, DOCX)
        additionalAttachments.addAll(nonImageFiles);

        debugPrint('✓ Picked ${files.length} additional files');
        Fluttertoast.showToast(
          msg: '${files.length} file(s) added',
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      debugPrint('Error picking additional files: $e');
      Fluttertoast.showToast(
        msg: 'Error picking files: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> pickAdditionalAttachmentFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final File imageFile = File(image.path);
        debugPrint('📷 Compressing captured image...');

        // Compress the image
        final compressedFile = await _compressImageIfNeeded(imageFile);

        if (compressedFile != null) {
          additionalAttachments.add(compressedFile);
          debugPrint('✓ Image captured and compressed successfully');
          Fluttertoast.showToast(
            msg: 'Image captured successfully',
            backgroundColor: Colors.green,
          );
        } else {
          additionalAttachments.add(imageFile);
          debugPrint('✓ Image captured (compression skipped)');
        }
      }
    } catch (e) {
      debugPrint('Error capturing image from camera: $e');
      Fluttertoast.showToast(
        msg: 'Error capturing image: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> pickAdditionalAttachmentFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        debugPrint('📦 Compressing ${images.length} image(s) from gallery...');

        // Convert XFile list to File list
        List<File> imageFiles =
            images.map((xFile) => File(xFile.path)).toList();

        // Compress all images
        final compressedFiles = await _compressMultipleImages(imageFiles);

        // Add compressed files to attachments
        additionalAttachments.addAll(compressedFiles);

        debugPrint(
            '✓ ${compressedFiles.length} image(s) picked and compressed from gallery');
        Fluttertoast.showToast(
          msg: '${compressedFiles.length} image(s) added',
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      debugPrint('Error picking images from gallery: $e');
      Fluttertoast.showToast(
        msg: 'Error picking images: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  void showAdditionalAttachmentSourceDialog() {
    Get.dialog(
      AlertDialog(
        title: const TText('Add Attachment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: ColorConstant.primary),
              title: const TText('Camera'),
              subtitle: const TText('Take a photo'),
              onTap: () {
                Get.back();
                pickAdditionalAttachmentFromCamera();
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: ColorConstant.primary),
              title: const TText('Gallery'),
              subtitle: const TText('Choose from gallery'),
              onTap: () {
                Get.back();
                pickAdditionalAttachmentFromGallery();
              },
            ),
            ListTile(
              leading: Icon(Icons.attach_file, color: ColorConstant.primary),
              title: const TText('Files'),
              subtitle: const TText('Pick documents'),
              onTap: () {
                Get.back();
                pickAdditionalAttachments();
              },
            ),
          ],
        ),
      ),
    );
  }

  void removeAdditionalAttachment(int index) {
    if (index >= 0 && index < additionalAttachments.length) {
      additionalAttachments.removeAt(index);
    }
  }

  Future uploadLogoToAPI(int mirId) async {
    if (logoImage.value == null || !hasNewLogo.value) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/mir/$mirId/logo/';
      debugPrint('Uploading logo to: $url');

      // Prepare logo file
      final logoFile = File(logoImage.value!.path);

      // Check if file exists
      if (!await logoFile.exists()) {
        debugPrint('✗ Logo file does not exist');
        return;
      }

      final List<File> attachmentFiles = [logoFile];
      final List<String> fieldNames = ['logo'];
      final Map<String, String> fields =
          {}; // Empty fields, just uploading file

      final response = await postHttpTokenAttchement(
        url,
        fields,
        attachmentFiles,
        fieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✓ Logo uploaded successfully');
        Fluttertoast.showToast(
          msg: "Logo updated successfully",
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
        hasNewLogo.value = false; // Reset flag after successful upload
      } else {
        debugPrint('✗ Failed to upload logo: ${response.statusCode}');
        Fluttertoast.showToast(
          msg: "Failed to update logo",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('✗ Error uploading logo: $e');
      Fluttertoast.showToast(
        msg: "Network error uploading logo",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> openLocationPicker() async {
    final result = await Get.to(() => GoogleMapScreen(
          initialLocation: locationController.text,
        ));

    if (result != null && result is String) {
      locationController.text = result;
      showToastDialog(msg: 'Location updated successfully');
    }
  }

// Add logo loading helper
  Future<void> _loadLogoFromNetwork(String url) async {
    try {
      if (url.isEmpty) return;

      String fullUrl = url;
      if (!url.startsWith('http')) {
        fullUrl = '${ApplicationUrl.baseUrl}$url';
      }

      final response = await getHttp(fullUrl);
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final tempFile = await _bytesToTempFile(bytes, 'logo_original.png');
        logoImage.value = XFile(tempFile.path);
        debugPrint('✓ Logo loaded from network');
      }
    } catch (e) {
      debugPrint('✗ Error loading logo: $e');
    }
  }

  //Fetch Projects
  Future fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      final orgID = await LocalPreference.getOrg();
      if (orgID == 0) {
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
        final Map<String, dynamic> data = json.decode(response.body);
        // logoImage.value = File(data["organization_logo"])
        String logoPath = data["organization_logo"] ?? "";
        if (logoPath.isNotEmpty) {
          String fullUrl = "https://konstruct.world$logoPath";
          final xfile = await urlToXFile(fullUrl);
          if (xfile != null) {
            logoImage.value = xfile;
          }
        }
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

  //Add these methods to MaterialInspectionReportController class

  Future<void> saveStoreSignatureToAPI(int mirId) async {
    if (storeSignatureBytes.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/mir/$mirId/sign_store/';

      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // Prepare signature as temp file
      final signatureTempFile = await _bytesToTempFile(
        storeSignatureBytes.value!,
        'store_signature.png',
      );

      // Form fields
      final fields = {
        'name': storeTeamNameController.text,
        'sign_date': dateString,
      };

      // Single attachment: signature file
      final List<File> attachmentFiles = [signatureTempFile];
      final List<String> fieldNames = [
        'signature'
      ]; // Matches expected field name

      final response = await postHttpTokenAttchement(
        url,
        fields,
        attachmentFiles,
        fieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: "Store signature saved to server",
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: "Failed to save store signature",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error saving store signature: $e');
      Fluttertoast.showToast(
        msg: "Network error saving signature",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> saveQCSignatureToAPI(int mirId) async {
    if (qcSignatureBytes.value == null) return;

    try {
      final url = '${ApplicationUrl.baseUrl}users/mir/$mirId/sign_qc/';

      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final signatureTempFile = await _bytesToTempFile(
        qcSignatureBytes.value!,
        'qc_signature.png',
      );

      final fields = {
        'name': qcTeamNameController.text,
        'sign_date': dateString,
      };

      final List<File> attachmentFiles = [signatureTempFile];
      final List<String> fieldNames = ['signature'];

      final response = await postHttpTokenAttchement(
        url,
        fields,
        attachmentFiles,
        fieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: "QC signature saved to server",
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: "Failed to save QC signature",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error saving QC signature: $e');
      Fluttertoast.showToast(
        msg: "Network error saving signature",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> saveProjectInchargeSignatureToAPI(int mirId) async {
    if (projectSignatureBytes.value == null) return;

    try {
      final url =
          '${ApplicationUrl.baseUrl}users/mir/$mirId/sign_project_incharge/';

      final now = DateTime.now();
      final dateString =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final signatureTempFile = await _bytesToTempFile(
        projectSignatureBytes.value!,
        'project_incharge_signature.png',
      );

      final fields = {
        'name': projectInchargeNameController.text,
        'sign_date': dateString,
      };

      final List<File> attachmentFiles = [signatureTempFile];
      final List<String> fieldNames = ['signature'];

      final response = await postHttpTokenAttchement(
        url,
        fields,
        attachmentFiles,
        fieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: "Project Incharge signature saved to server",
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: "Failed to save project incharge signature",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('Error saving project incharge signature: $e');
      Fluttertoast.showToast(
        msg: "Network error saving signature",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  // Fetch Users
  Future fetchUsers(int projectId) async {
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
        applyUserFilter();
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

  void applyUserFilter() {
    // Current condition commented out:
    // filteredUsers.value = users.where((user) {
    //   final role = user.role?.toUpperCase();
    //   return role == 'CHECKER';
    // }).toList();

    // Show all users received from response in dropdown
    filteredUsers.value = users;
  }

  void toggleInHouse(bool value) {
    isInHouse.value = value;
    applyUserFilter();
  }

  void onProjectSelected() async {
    // selectedProject.value = project;
    final p = await LocalPreference.getSelectedProject();
    selectedProject.value = p;
    if (p != null) {
      selectedProjectId?.value = p.projectId ?? 0;
      fetchUsers(p.projectId ?? 0);
    } else {
      users.clear();
      selectedUser.value = null;
    }
  }

  void toggleSection(String section) {
    switch (section) {
      case 'selection':
        selectionExpanded.toggle();
        break;
      case 'header':
        headerExpanded.toggle();
        break;
      case 'material':
        materialDetailsExpanded.toggle();
        break;
      case 'inspection':
        inspectionExpanded.toggle();
        break;
      case 'quantities':
        quantitiesExpanded.toggle();
        break;
      case 'additionalInfo':
        additionalInfoExpanded.toggle();
        break;
    }
  }

  Future selectDate() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) selectedDate.value = picked;
  }

  Future selectCertificateDate() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: certificateDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) certificateDate.value = picked;
  }

  Future selectSupplierQcDate() async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: supplierQcDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) supplierQcDate.value = picked;
  }

  Future pickLogo() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      logoImage.value = image;
      hasNewLogo.value = true; // Mark as new logo
    }
  }

  Future<void> addMoreAttachments() async {
    if (mirId.value == null) {
      debugPrint('✗ ERROR: MIR ID is null');
      return;
    }

    if (additionalAttachments.isEmpty) {
      Fluttertoast.showToast(
        msg: "No attachments selected",
        backgroundColor: Colors.orange,
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    try {
      final url =
          'https://konstruct.world/users/mir/${mirId.value}/attachments/';
      debugPrint(
          '📎 Uploading ${additionalAttachments.length} attachments to: $url');

      // Prepare files
      final List<File> attachmentFiles = [];
      final List<String> fieldNames = [];

      for (var file in additionalAttachments) {
        if (await file.exists()) {
          attachmentFiles.add(file);
          fieldNames
              .add('files'); // 'files' is the field name expected by the API
        }
      }

      if (attachmentFiles.isEmpty) {
        Fluttertoast.showToast(
          msg: "No valid files to upload",
          backgroundColor: Colors.red,
        );
        return;
      }

      final Map<String, String> fields =
          {}; // Empty fields, only uploading files

      final response = await postHttpTokenAttchement(
        url,
        fields,
        attachmentFiles,
        fieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✓ Attachments uploaded successfully');
        Fluttertoast.showToast(
          msg: "Attachments uploaded successfully",
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_SHORT,
        );

        // Clear the attachments list after successful upload
        additionalAttachments.clear();
      } else {
        debugPrint('✗ Failed to upload attachments: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
        Fluttertoast.showToast(
          msg: "Failed to upload attachments",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      debugPrint('✗ Error uploading attachments: $e');
      Fluttertoast.showToast(
        msg: "Network error uploading attachments",
        backgroundColor: Colors.red,
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> updateMIR() async {
    debugPrint('=== MIR UPDATE STARTED ===');

    // Validation
    if (selectedProject.value == null) {
      debugPrint('ERROR: No project selected');
      Get.snackbar('Error', 'Please select a project');
      return;
    }

    if (isEditMode.value) {
      final hasQCDrawn = qcSignatureController.isNotEmpty;
      final hasStoreDrawn = storeSignatureController.isNotEmpty;
      final hasProjectDrawn = projectSignatureController.isNotEmpty;

      final qcSaved = qcSignatureSaved.value;
      final storeSaved = storeSignatureSaved.value;
      final projectSaved = projectSignatureSaved.value;

      if (hasQCDrawn && !qcSaved) {
        Fluttertoast.showToast(
          msg: 'Save the QC Signature first',
          backgroundColor: Colors.red,
        );
        return;
      }

      if (hasStoreDrawn && !storeSaved) {
        Fluttertoast.showToast(
          msg: 'Save the Store Signature first',
          backgroundColor: Colors.red,
        );
        return;
      }

      if (hasProjectDrawn && !projectSaved) {
        Fluttertoast.showToast(
          msg: 'Save the Project Incharge Signature first',
          backgroundColor: Colors.red,
        );
        return;
      }
    }

    if (mirNoController.text.isEmpty) {
      debugPrint('ERROR: MIR Number is empty');
      Get.snackbar('Error', 'MIR Number is required');
      return;
    }

    try {
      isSubmitting.value = true;
      debugPrint('Starting MIR update process...');

      final url = '${ApplicationUrl.baseUrl}users/mir/${mirId.value}/';
      debugPrint('API URL: $url');

      // Build the data object
      final dataObject = {
        // 'ims_title': imsTitleController.text,
        // 'ims_title': "INTEGRATED MANAGEMENT SYSTEM",
        // 'report_title': "Material Inspection Report",
        // 'report_title': reportTitleController.text,
        'company_name': companyNameController.text,
        'date': _formatDate(selectedDate.value),
        'mir_number': mirNoController.text,
        'manufacturer_name': manufacturerNameController.text,
        'certificate_no': certificateNoController.text,
        'certificate_date': _formatDate(certificateDate.value),
        'material_id': materialIdController.text,
        'material_name': materialNameController.text,
        'material_specification': materialSpecController.text,
        'material_description': materialDescController.text,
        'material_unique_id': materialUniqueIdController.text,
        'supplier_qc_report_no': supplierQcReportNoController.text,
        'supplier_qc_report_date': _formatDate(supplierQcDate.value),
        'details_of_inspection': detailsOfInspectionController.text,
        'location': locationController.text,
        // 'total_qty': totalQtyController.text,
        'total_qty_txt': totalQtyController.text,
        // 'accepted_qty': acceptedQtyController.text,
        'accepted_qty_txt': acceptedQtyController.text,
        // 'rejected_qty': rejectedQtyController.text,
        'rejected_qty_txt': rejectedQtyController.text,
        'rejection_reason': rejectionReasonController.text,
        'visual_test_result': visualTestResultController.text,
        'criteria_test_result': criteriaTestResultController.text,
        // 'stc_min_limit': stcMinLimitController.text,
        'stc_min_limit_txt': stcMinLimitController.text,
        // 'stc_max_limit': stcMaxLimitController.text,
        'stc_max_limit_txt': stcMaxLimitController.text,
        // 'inspection_min_limit': inspectionMinLimitController.text,
        'inspection_min_limit_txt': inspectionMinLimitController.text,
        'inspection_max_limit': inspectionMaxLimitController.text,
        'inspection_max_limit_txt': inspectionMaxLimitController.text,
        //'inspection_actual_value': inspectionActualValueController.text,
        //'stc_parameter_name': stcParameterNameController.text,
        'stc_parameter_name': supplierTestAccepted.value.toString(),
        'inspection_actual_value_txt':
            actualInspectionAccepted.value.toString(),
        'stc_doc_reference': '',
        'inspection_doc_reference': '',
        'process_compatibility_test': processCompatibilityTestController.text,
        'other_required_tests': otherRequiredTestsController.text,
        'attachments_name': additionalDisplayNameController.text,
        'attachments_description': additionalDescriptionController.text,
      };

      debugPrint('--- UPDATE DATA OBJECT ---');
      debugPrint('Data JSON: ${jsonEncode(dataObject)}');

      // Use PATCH method (same as WIR updateWIR)
      final response = await patchHttp(url, jsonEncode(dataObject));

      debugPrint('--- API RESPONSE ---');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✓ SUCCESS: MIR updated successfully');
        if (hasNewLogo.value && logoImage.value != null) {
          debugPrint('🖼️ Compressing and uploading new logo...');
          final file = File(logoImage.value!.path);
          final compressedLogo = await _compressImageIfNeeded(file);

          if (compressedLogo != null) {
            // Update logoImage with compressed version
            logoImage.value = XFile(compressedLogo.path);
            await uploadLogoToAPI(mirId.value!);
          }
        }

        // Compress additional attachments before uploading
        if (additionalAttachments.isNotEmpty) {
          debugPrint('📎 Compressing additional attachments...');

          // Separate image and non-image files
          List<File> imagesToCompress = [];
          List<File> nonImageFiles = [];

          for (var file in additionalAttachments) {
            final fileName = file.path.toLowerCase();
            if (fileName.endsWith('.jpg') ||
                fileName.endsWith('.jpeg') ||
                fileName.endsWith('.png')) {
              imagesToCompress.add(file);
            } else {
              nonImageFiles.add(file);
            }
          }

          // Compress images
          final compressedImages =
              await _compressMultipleImages(imagesToCompress);

          // Update attachments list with compressed versions
          additionalAttachments.clear();
          additionalAttachments.addAll(compressedImages);
          additionalAttachments.addAll(nonImageFiles);

          await addMoreAttachments();
        }
        Fluttertoast.showToast(
          msg: 'MIR updated successfully',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG,
        );
        Get.back(result: true);
      } else {
        debugPrint('✗ FAILURE: Status ${response.statusCode}');
        try {
          final error = json.decode(response.body);
          Fluttertoast.showToast(
            msg: error['message'] ?? error['detail'] ?? 'Failed to update MIR',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        } catch (e) {
          Fluttertoast.showToast(
            msg: 'Failed to update MIR (${response.statusCode})',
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
      debugPrint('=== MIR UPDATE ENDED ===\n');
    }
  }

  // Replace the old pickMaterialImage method with this:
  Future<void> pickMaterialImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        // ✅ For gallery, allow multiple selection
        final List<XFile> images = await _picker.pickMultiImage();
        if (images.isNotEmpty) {
          for (var image in images) {
            materialImages.add(File(image.path));
          }
          debugPrint('✅ ${images.length} material images added from gallery');
          Fluttertoast.showToast(
            msg: '${images.length} images added',
            backgroundColor: Colors.green,
          );
        }
      } else {
        // ✅ For camera, single selection only
        final XFile? image = await _picker.pickImage(source: source);
        if (image != null) {
          materialImages.add(File(image.path));
          debugPrint('✅ Material image added from camera: ${image.path}');
          Fluttertoast.showToast(
            msg: 'Image captured',
            backgroundColor: Colors.green,
          );
        }
      }
    } catch (e) {
      debugPrint('Error picking material image: $e');
      Fluttertoast.showToast(
        msg: 'Error picking image: $e',
        backgroundColor: Colors.red,
      );
    }
  }

// Add method to remove material image
  void removeMaterialImage(int index) {
    if (index >= 0 && index < materialImages.length) {
      materialImages.removeAt(index);
      debugPrint('✅ Material image removed at index $index');
    }
  }

// Add method to show image source dialog
  void showMaterialImageSourceDialog() {
    Get.dialog(
      AlertDialog(
        title: const TText('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: ColorConstant.primary),
              title: const TText('Camera'),
              onTap: () {
                Get.back();
                pickMaterialImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: ColorConstant.primary),
              title: const TText('Gallery'),
              onTap: () {
                Get.back();
                pickMaterialImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future pickAttachment() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      attachmentFile.value = image;
    }
  }

  // Signature Methods
  Future<void> pickSignatureFromImage(String type, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        final File imageFile = File(image.path);
        final Uint8List imageBytes = await imageFile.readAsBytes();

        // Set current date when signature is uploaded
        final now = DateTime.now();

        if (type == 'qc') {
          qcSignatureBytes.value = imageBytes;
          qcSignatureSaved.value = true;
          qcTeamSignDate.value = now;
          qcSignatureController.clear(); // Clear drawn signature
        } else if (type == 'store') {
          storeSignatureBytes.value = imageBytes;
          storeSignatureSaved.value = true;
          storeTeamSignDate.value = now;
          storeSignatureController.clear();
        } else {
          projectSignatureBytes.value = imageBytes;
          projectSignatureSaved.value = true;
          projectInchargeSignDate.value = now;
          projectSignatureController.clear();
        }

        Fluttertoast.showToast(
          msg: 'Signature uploaded successfully',
          backgroundColor: Colors.green,
        );

        // Upload to server if in edit mode
        if (isEditMode.value && mirId.value != null) {
          if (type == 'qc') {
            await saveQCSignatureToAPI(mirId.value!);
          } else if (type == 'store') {
            await saveStoreSignatureToAPI(mirId.value!);
          } else {
            await saveProjectInchargeSignatureToAPI(mirId.value!);
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking signature image: $e');
      Fluttertoast.showToast(
        msg: 'Error uploading signature: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  void showSignatureSourceDialog(String type, String title) {
    Get.dialog(
      AlertDialog(
        title: TText('$title Signature'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: ColorConstant.primary),
              title: const TText('Take Photo'),
              onTap: () {
                Get.back();
                pickSignatureFromImage(type, ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: ColorConstant.primary),
              title: const TText('Choose from Gallery'),
              onTap: () {
                Get.back();
                pickSignatureFromImage(type, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.draw, color: ColorConstant.primary),
              title: const TText('Draw Signature'),
              onTap: () {
                Get.back();
                // The signature pad is already visible, user can just draw
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> saveSignature(String type) async {
    SignatureController controller;
    if (type == 'qc') {
      controller = qcSignatureController;
    } else if (type == 'store') {
      controller = storeSignatureController;
    } else {
      controller = projectSignatureController;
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

      // Set current date when signature is saved
      final now = DateTime.now();

      if (type == 'qc') {
        qcSignatureBytes.value = signature;
        qcSignatureSaved.value = true;
        qcTeamSignDate.value = now;
      } else if (type == 'store') {
        storeSignatureBytes.value = signature;
        storeSignatureSaved.value = true;
        storeTeamSignDate.value = now;
      } else {
        projectSignatureBytes.value = signature;
        projectSignatureSaved.value = true;
        projectInchargeSignDate.value = now;
      }

      Get.snackbar(
        'Success',
        'Signature saved with current date',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // NEW: Upload to server if in edit mode
      if (isEditMode.value && mirId.value != null) {
        if (type == 'qc') {
          await saveQCSignatureToAPI(mirId.value!);
        } else if (type == 'store') {
          await saveStoreSignatureToAPI(mirId.value!);
        } else {
          await saveProjectInchargeSignatureToAPI(mirId.value!);
        }
      }
    } else {
      Get.snackbar(
        'Error',
        'Please draw signature first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void clearSignature(String type) {
    if (type == 'qc') {
      qcSignatureController.clear();
      qcSignatureSaved.value = false;
      qcSignatureBytes.value = null;
      qcTeamSignDate.value = null;
    } else if (type == 'store') {
      storeSignatureController.clear();
      storeSignatureSaved.value = false;
      storeSignatureBytes.value = null;
      storeTeamSignDate.value = null;
    } else {
      projectSignatureController.clear();
      projectSignatureSaved.value = false;
      projectSignatureBytes.value = null;
      projectInchargeSignDate.value = null;
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // SUBMIT FORM
  Future submitForm() async {
    debugPrint('=== MIR SUBMISSION STARTED ===');

    // Validation checks with logs
    if (selectedProject.value == null) {
      debugPrint('ERROR: No project selected');
      Get.snackbar('Error', 'Please select a project');
      return;
    }
    debugPrint('✓ Project selected: ${selectedProject.value!.projectId}');

    if (selectedUser.value == null) {
      debugPrint('ERROR: No user selected');
      Get.snackbar('Error', 'Please select a user');
      return;
    }
    debugPrint('✓ User selected: ${selectedUser.value!.id}');

    // if (mirNoController.text.isEmpty) {
    //   debugPrint('ERROR: MIR Number is empty');
    //   Get.snackbar('Error', 'MIR Number is required');
    //   return;
    // }
    debugPrint('✓ MIR Number: ${mirNoController.text}');

    try {
      isSubmitting.value = true;
      debugPrint('Starting submission process...');

      final url = '${ApplicationUrl.baseUrl}users/mir/full-create/';
      debugPrint('API URL: $url');

      // Build the data object that will be sent as JSON
      final dataObject = {
        'project_id': selectedProject.value!.projectId.toString(),
        'mir_number': mirNoController.text,
        'date': _formatDate(selectedDate.value),
        'location': locationController.text,
        'source_type': isInHouse.value ? 'CONTRACTOR' : 'INHOUSE',
        // 'ims_title': imsTitleController.text,
        'ims_title': "INTEGRATED MANAGEMENT SYSTEM",
        'report_title': "Material Inspection Report",
        // 'report_title': reportTitleController.text,
        'company_name': companyNameController.text,
        'manufacturer_name': manufacturerNameController.text,
        'certificate_no': certificateNoController.text,
        'certificate_date': _formatDate(certificateDate.value),
        'material_id': materialIdController.text,
        'material_name': materialNameController.text,
        'material_specification': materialSpecController.text,
        'material_description': materialDescController.text,
        'material_unique_id': materialUniqueIdController.text,
        'supplier_qc_report_no': supplierQcReportNoController.text,
        'supplier_qc_report_date': _formatDate(supplierQcDate.value),
        'details_of_inspection': detailsOfInspectionController.text,
        // 'total_qty': totalQtyController.text,
        'total_qty_txt': totalQtyController.text,
        // 'accepted_qty': acceptedQtyController.text,
        'accepted_qty_txt': acceptedQtyController.text,
        // 'rejected_qty': rejectedQtyController.text,
        'rejected_qty_txt': rejectedQtyController.text,
        'rejection_reason': rejectionReasonController.text,
        'visual_test_result': visualTestResultController.text,
        'criteria_test_result': criteriaTestResultController.text,
        // 'stc_min_limit': stcMinLimitController.text,
        'stc_min_limit_txt': stcMinLimitController.text,
        // 'stc_max_limit': stcMaxLimitController.text,
        'stc_max_limit_txt': stcMaxLimitController.text,
        // 'inspection_min_limit': inspectionMinLimitController.text,
        'inspection_min_limit_txt': inspectionMinLimitController.text,
        // 'inspection_max_limit': inspectionMaxLimitController.text,
        'inspection_max_limit_txt': inspectionMaxLimitController.text,
        //'inspection_actual_value': inspectionActualValueController.text,
        //'stc_parameter_name': stcParameterNameController.text,
        'stc_parameter_name': supplierTestAccepted.value.toString(),
        'inspection_actual_value_txt':
            actualInspectionAccepted.value.toString(),
        'process_compatibility_test': processCompatibilityTestController.text,
        'other_required_tests': otherRequiredTestsController.text,
        'material_images_caption': materialImagesCaptionController.text,
        // 'attachments_name': attachmentsNameController.text,
        // 'attachments_description': attachmentsDescriptionController.text,
        'store_team_name': storeTeamNameController.text,
        'store_team_sign_date': _formatDate(storeTeamSignDate.value),
        'qc_team_name': qcTeamNameController.text,
        'qc_team_sign_date': _formatDate(qcTeamSignDate.value),
        'project_incharge_name': projectInchargeNameController.text,
        'project_incharge_sign_date':
            _formatDate(projectInchargeSignDate.value),
        'forward_to_user_id': selectedUser.value!.id.toString(),
        'forward_comment': forwardCommentController.text,
        'attachments_name': additionalDisplayNameController.text,
        "attachments_description": additionalDescriptionController.text,
        'extra_data': {},
      };

      // Wrap everything inside a 'data' field as the API expects
      final fields = <String, String>{
        'data': jsonEncode(dataObject),
      };

      debugPrint('--- DATA OBJECT ---');
      debugPrint('Data JSON: ${jsonEncode(dataObject)}');

      // Prepare attachments
// COMPRESS AND PREPARE ATTACHMENTS
      final List<File> attachments = [];
      final List<String> fieldNames = [];

      // Logo - Compress before upload
      if (logoImage.value != null) {
        try {
          final file = File(logoImage.value!.path);
          final compressedLogo = await _compressImageIfNeeded(file);

          if (compressedLogo != null && await compressedLogo.exists()) {
            attachments.add(compressedLogo);
            fieldNames.add('logo');
            debugPrint('✓ Logo compressed and ready');
          }
        } catch (e) {
          debugPrint('✗ Error with logo compression: $e');
        }
      }

      // Material images - Compress in batch
      if (materialImages.isNotEmpty) {
        try {
          debugPrint('Compressing ${materialImages.length} material images...');
          final compressedMaterialImages =
              await _compressMultipleImages(materialImages);

          for (var compressedFile in compressedMaterialImages) {
            if (await compressedFile.exists()) {
              attachments.add(compressedFile);
              fieldNames.add('material_images');
            }
          }
          debugPrint(
              '✓ ${compressedMaterialImages.length} material images compressed');
        } catch (e) {
          debugPrint('✗ Error compressing material images: $e');
        }
      }

      // Additional Attachments - Compress only image files
      if (additionalAttachments.isNotEmpty) {
        for (int i = 0; i < additionalAttachments.length; i++) {
          try {
            final file = additionalAttachments[i];
            final fileName = file.path.toLowerCase();

            // Check if it's an image file
            if (fileName.endsWith('.jpg') ||
                fileName.endsWith('.jpeg') ||
                fileName.endsWith('.png')) {
              debugPrint('Compressing additional attachment $i (image)');
              final compressed = await _compressImageIfNeeded(file);
              if (compressed != null && await compressed.exists()) {
                attachments.add(compressed);
                fieldNames.add('attachments');
              }
            } else {
              // Non-image files (PDF, DOC, etc.) - add directly
              if (await file.exists()) {
                attachments.add(file);
                fieldNames.add('attachments');
                debugPrint('✓ Added non-image attachment $i');
              }
            }
          } catch (e) {
            debugPrint('✗ Error with additional attachment $i: $e');
          }
        }
      }

      debugPrint('--- ATTACHMENTS ---');

//       // Logo
//       if (logoImage.value != null) {
//         try {
//           final file = File(logoImage.value!.path);
//           final exists = await file.exists();
//           final size = exists ? await file.length() : 0;
//           debugPrint('Logo: ${logoImage.value!.path}');
//           debugPrint('  Exists: $exists, Size: ${size} bytes');
//
//           if (exists) {
//             attachments.add(file);
//             fieldNames.add('logo');
//           } else {
//             debugPrint('  WARNING: Logo file does not exist!');
//           }
//         } catch (e) {
//           debugPrint('  ERROR with logo: $e');
//         }
//       } else {
//         debugPrint('Logo: Not provided');
//       }
//
//       // Material images
//       // Replace the Material images section (around line 980) with this:
// // Material images
// if (materialImages.isNotEmpty) {
//   for (int i = 0; i < materialImages.length; i++) {
//     try {
//       final file = materialImages[i];
//       final exists = await file.exists();
//       final size = exists ? await file.length() : 0;
//       debugPrint('Material Image $i: ${file.path}');
//       debugPrint('  Exists: $exists, Size: ${size} bytes');
//
//       if (exists) {
//         attachments.add(file);
//         fieldNames.add('material_images'); // ✅ Same field name for all
//       } else {
//         debugPrint('  WARNING: Material image file does not exist!');
//       }
//     } catch (e) {
//       debugPrint('  ERROR with material image $i: $e');
//     }
//   }
// } else {
//   debugPrint('Material Images: Not provided');
// }
//
//       // Additional Attachments
//       if (additionalAttachments.isNotEmpty) {
//         for (int i = 0; i < additionalAttachments.length; i++) {
//           try {
//             final file = additionalAttachments[i];
//             final exists = await file.exists();
//             final size = exists ? await file.length() : 0;
//             debugPrint('Additional Attachment $i: ${file.path}');
//             debugPrint('  Exists: $exists, Size: $size bytes');
//             if (exists) {
//               attachments.add(file);
//               fieldNames.add('attachments');
//             }
//           } catch (e) {
//             debugPrint('  ERROR with additional attachment $i: $e');
//           }
//         }
//       } else {
//         debugPrint('Additional Attachments: Not provided');
//       }
//
//
//       // Attachments
//       if (attachmentFile.value != null) {
//         try {
//           final file = File(attachmentFile.value!.path);
//           final exists = await file.exists();
//           final size = exists ? await file.length() : 0;
//           debugPrint('Attachment: ${attachmentFile.value!.path}');
//           debugPrint('  Exists: $exists, Size: ${size} bytes');
//
//           if (exists) {
//             attachments.add(file);
//             fieldNames.add('attachments');
//           } else {
//             debugPrint('  WARNING: Attachment file does not exist!');
//           }
//         } catch (e) {
//           debugPrint('  ERROR with attachment: $e');
//         }
//       } else {
//         debugPrint('Attachment: Not provided');
//       }

      // Store Signature

      if (storeSignatureBytes.value != null) {
        try {
          debugPrint(
              'Store Signature: Converting bytes (${storeSignatureBytes.value!.length} bytes)');
          final temp = await _bytesToTempFile(
            storeSignatureBytes.value!,
            'store_signature.png',
          );
          final exists = await temp.exists();
          final size = exists ? await temp.length() : 0;
          debugPrint('  Temp file: ${temp.path}');
          debugPrint('  Exists: $exists, Size: ${size} bytes');

          if (exists) {
            attachments.add(temp);
            fieldNames.add('store_signature');
          } else {
            debugPrint('  WARNING: Store signature temp file creation failed!');
          }
        } catch (e) {
          debugPrint('  ERROR with store signature: $e');
        }
      } else {
        debugPrint('Store Signature: Not provided');
      }

      // QC Signature
      if (qcSignatureBytes.value != null) {
        try {
          debugPrint(
              'QC Signature: Converting bytes (${qcSignatureBytes.value!.length} bytes)');
          final temp = await _bytesToTempFile(
            qcSignatureBytes.value!,
            'qc_signature.png',
          );
          final exists = await temp.exists();
          final size = exists ? await temp.length() : 0;
          debugPrint('  Temp file: ${temp.path}');
          debugPrint('  Exists: $exists, Size: ${size} bytes');

          if (exists) {
            attachments.add(temp);
            fieldNames.add('qc_signature');
          } else {
            debugPrint('  WARNING: QC signature temp file creation failed!');
          }
        } catch (e) {
          debugPrint('  ERROR with QC signature: $e');
        }
      } else {
        debugPrint('QC Signature: Not provided');
      }

      // Project Incharge Signature
      if (projectSignatureBytes.value != null) {
        try {
          debugPrint(
              'Project Signature: Converting bytes (${projectSignatureBytes.value!.length} bytes)');
          final temp = await _bytesToTempFile(
            projectSignatureBytes.value!,
            'project_incharge_signature.png',
          );
          final exists = await temp.exists();
          final size = exists ? await temp.length() : 0;
          debugPrint('  Temp file: ${temp.path}');
          debugPrint('  Exists: $exists, Size: ${size} bytes');

          if (exists) {
            attachments.add(temp);
            fieldNames.add('project_incharge_signature');
          } else {
            debugPrint(
                '  WARNING: Project signature temp file creation failed!');
          }
        } catch (e) {
          debugPrint('  ERROR with project signature: $e');
        }
      } else {
        debugPrint('Project Signature: Not provided');
      }

      debugPrint('--- SUMMARY ---');
      debugPrint('Total attachments: ${attachments.length}');
      debugPrint('Field names: ${fieldNames.join(", ")}');
      debugPrint('Calling API...');

      final response =
          await postHttpTokenAttchement(url, fields, attachments, fieldNames);

      debugPrint('--- API RESPONSE ---');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('Response Headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✓ SUCCESS: MIR submitted successfully');

        MirModel? createdMir;
        try {
          final decoded = json.decode(response.body);
          if (decoded is Map<String, dynamic>) {
            final mirJson = decoded['mir'] is Map<String, dynamic>
                ? decoded['mir'] as Map<String, dynamic>
                : (decoded['data'] is Map<String, dynamic>
                    ? decoded['data'] as Map<String, dynamic>
                    : decoded);
            if (mirJson['id'] != null) {
              createdMir = MirModel.fromJson(mirJson);
            }
          }
        } catch (e) {
          debugPrint('Could not parse created MIR from response: $e');
        }

        _showMirSuccessDialog(createdMir: createdMir);
      } else {
        debugPrint('✗ FAILURE: Status ${response.statusCode}');
        try {
          final error = json.decode(response.body);
          debugPrint('Error details: ${error.toString()}');
          Fluttertoast.showToast(
            msg: error['message'] ??
                error['detail'] ??
                'Failed to submit MIR ${response.statusCode}',
            backgroundColor: Colors.red,
            toastLength: Toast.LENGTH_LONG,
          );
        } catch (e) {
          debugPrint('Could not parse error response: $e');
          Fluttertoast.showToast(
            msg: 'Failed to submit MIR (${response.statusCode})',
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
      debugPrint('=== MIR SUBMISSION ENDED ===\n');
    }
  }

  void _showMirSuccessDialog({MirModel? createdMir}) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green.shade600,
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              const TText(
                "MIR Created Successfully",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              TText(
                "Your Material Inspection Report has been created and submitted.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back(); // Close dialog
                    if (Get.isRegistered<MyMirsController>()) {
                      final myMirsController = Get.find<MyMirsController>();
                      if (createdMir != null &&
                          createdMir.id != 0 &&
                          !myMirsController.mirs
                              .any((m) => m.id == createdMir.id)) {
                        myMirsController.mirs.insert(0, createdMir);
                      }
                      Get.back(result: true);
                      myMirsController.fetchMirs(
                        silent: true,
                        ensureMir: createdMir,
                      );
                    } else {
                      Get.off(() => const MyMirsScreen());
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const TText(
                    "OK",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<File> _bytesToTempFile(Uint8List bytes, String fileName) async {
    final dir = Directory.systemTemp;
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void saveReport() {
    if (selectedProject.value == null) {
      Get.snackbar('Error', 'Please select a project');
      return;
    }

    if (selectedUser.value == null) {
      Get.snackbar('Error', 'Please select a user');
      return;
    }

    // if (mirNoController.text.isEmpty) {
    //   Get.snackbar('Error', 'MIR Number is required');
    //   return;
    // }

    submitForm();
  }

  Future<File?> _compressImageIfNeeded(File file) async {
    try {
      final originalSize = await file.length();

      final compressed = await FunctionConstant.compressImage(file);

      if (compressed != null) {
        final compressedSize = await compressed.length();
        debugPrint(
            'Compressed size: ${(compressedSize / 1024).toStringAsFixed(2)} KB');
        debugPrint(
            '✓ Saved ${((originalSize - compressedSize) / 1024).toStringAsFixed(2)} KB');
        return compressed;
      }

      return file;
    } catch (e) {
      debugPrint('✗ Compression error: $e');
      return file;
    }
  }

  Future<List<File>> _compressMultipleImages(List<File> files) async {
    debugPrint('📦 Compressing ${files.length} images...');
    List<File> compressedFiles = [];

    for (int i = 0; i < files.length; i++) {
      debugPrint('Compressing image ${i + 1}/${files.length}');
      final compressed = await _compressImageIfNeeded(files[i]);
      if (compressed != null) {
        compressedFiles.add(compressed);
      }
    }

    return compressedFiles;
  }

  @override
  void onClose() {
    mirNoController.dispose();
    locationController.dispose();
    manufacturerNameController.dispose();
    certificateNoController.dispose();
    materialIdController.dispose();
    materialNameController.dispose();
    materialSpecController.dispose();
    materialDescController.dispose();
    additionalDisplayNameController.dispose();
    additionalDescriptionController.dispose();
    materialUniqueIdController.dispose();
    supplierInternalQualityController.dispose();
    supplierTestDetailsController.dispose();
    supplierMinLimitController.dispose();
    supplierMaxLimitController.dispose();
    actualInspectionDetailsController.dispose();
    actualMinLimitController.dispose();
    actualMaxLimitController.dispose();
    otherTestDetailsController.dispose();
    totalQtyController.dispose();
    acceptedQtyController.dispose();
    rejectedQtyController.dispose();
    rejectionReasonController.dispose();
    detailsOfInspectionController.dispose();
    visualTestResultController.dispose();
    criteriaTestResultController.dispose();
    supplierQcReportNoController.dispose();
    imsTitleController.dispose();
    reportTitleController.dispose();
    companyNameController.dispose();
    materialImagesCaptionController.dispose();
    // attachmentsNameController.dispose();
    // attachmentsDescriptionController.dispose();
    storeTeamNameController.dispose();
    qcTeamNameController.dispose();
    projectInchargeNameController.dispose();
    stcMinLimitController.dispose();
    stcMaxLimitController.dispose();
    inspectionMinLimitController.dispose();
    inspectionMaxLimitController.dispose();
    inspectionActualValueController.dispose();
    stcParameterNameController.dispose();
    processCompatibilityTestController.dispose();
    otherRequiredTestsController.dispose();
    forwardCommentController.dispose();

    qcSignatureController.dispose();
    storeSignatureController.dispose();
    projectSignatureController.dispose();
    super.onClose();
  }
}
