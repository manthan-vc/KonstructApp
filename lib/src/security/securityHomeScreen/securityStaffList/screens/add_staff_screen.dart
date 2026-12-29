// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../widget/custom_text_t.dart';
import '../controllers/add_staff_controller.dart';

class AddStaffScreen extends StatelessWidget {
  const AddStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddStaffController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const TText('Add Security Staff',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Obx(() => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    children: [
                      _buildPhotoSection(controller),
                      const SizedBox(height: 24),
                      _buildTextField(
                        controller: controller.firstNameController,
                        label: 'First Name',
                        icon: Icons.person,
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: controller.lastNameController,
                        label: 'Last Name',
                        icon: Icons.person_outline,
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: controller.phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            (v?.isEmpty ?? true) || v!.length != 10
                                ? 'Enter valid 10-digit number'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: controller.aadhaarController,
                        label: 'Aadhaar Card Number',
                        icon: Icons.credit_card,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            (v?.isEmpty ?? true) || v!.length != 12
                                ? 'Enter valid 12-digit Aadhaar'
                                : null,
                      ),
                      const SizedBox(height: 32),
                      _buildSubmitButton(controller),
                    ],
                  ),
                ),
              ),
              if (controller.isLoading.value)
                Container(
                  color: Colors.black26,
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                    ),
                  ),
                ),
            ],
          )),
    );
  }

  Widget _buildPhotoSection(AddStaffController controller) {
    return GestureDetector(
      onTap: controller.pickPhoto,
      child: Container(
        height: 140,
        width: 140,
        decoration: BoxDecoration(
          color: ColorConstant.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: ColorConstant.primary, width: 2),
        ),
        child: Obx(() => controller.selectedPhoto.value != null
            ? ClipOval(
                child: Image.file(
                  controller.selectedPhoto.value!,
                  fit: BoxFit.cover,
                ),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo,
                      size: 40, color: ColorConstant.primary),
                  SizedBox(height: 8),
                  TText('Add Photo',
                      style: TextStyle(color: ColorConstant.primary)),
                ],
              )),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: ColorConstant.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColorConstant.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(AddStaffController controller) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: controller.onboardStaff,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstant.primary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const TText('Add Staff',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      ),
    );
  }
}
