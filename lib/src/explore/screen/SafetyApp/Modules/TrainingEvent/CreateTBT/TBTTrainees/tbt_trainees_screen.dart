// File: tbt_trainees_screen.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'tbt_trainees_controller.dart';

class TbtTraineesScreen extends StatelessWidget {
  const TbtTraineesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = Get.find<TbtTraineesController>();
    final TbtTraineesController controller = Get.put(TbtTraineesController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Select Trainees Section
          _buildSectionHeader("Select Trainees", isRequired: true),
          const SizedBox(height: 16),

          // Search Bar
          _buildSearchField(controller),
          const SizedBox(height: 16),

          // ADD REVIEWER Button
          Center(
            child: OutlinedButton.icon(
              onPressed: () => controller.showTraineeSelectionDialog(),
              icon: const Icon(
                Icons.add,
                color: ColorConstant.primary,
                size: 20,
              ),
              label: const TText(
                "ADD REVIEWER",
                style: TextStyle(
                  color: ColorConstant.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: "Inter",
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: ColorConstant.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),

          // Selected Trainees List
          const SizedBox(height: 16),
          Obx(() => controller.selectedTrainees.isNotEmpty
              ? _buildSelectedTraineesList(controller)
              : _buildEmptyTraineesState()),

          const SizedBox(height: 30),

          // Take Group Photo Section
          _buildSectionHeader("Take Group Photo", isRequired: true),
          const SizedBox(height: 16),
          _buildGroupPhotoSection(controller),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black,
          fontFamily: "Inter",
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: "*",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField(TbtTraineesController controller) {
    return TextField(
      controller: controller.searchController,
      style: const TextStyle(
        fontFamily: "Inter",
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: "Search trainees...",
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontFamily: "Inter",
          fontSize: 14,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: Colors.grey[600],
        ),
        filled: true,
        fillColor: ColorConstant.primary.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ColorConstant.primary,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      onChanged: (value) => controller.filterTrainees(value),
    );
  }

  Widget _buildSelectedTraineesList(TbtTraineesController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(
          "Selected Trainees (${controller.selectedTrainees.length})",
          style: const TextStyle(
            fontFamily: "Inter",
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        ...controller.selectedTrainees.map((trainee) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: ColorConstant.primary,
                    child: TText(
                      trainee['name']![0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TText(
                          trainee['name']!,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TText(
                          trainee['designation']!,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.removeTrainee(trainee),
                    icon: const Icon(Icons.close, size: 20, color: Colors.red),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildEmptyTraineesState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.group_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          TText(
            "No trainees selected",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupPhotoSection(TbtTraineesController controller) {
    return Column(
      children: [
        Obx(() => controller.groupPhotos.isNotEmpty
            ? _buildPhotoGrid(controller)
            : _buildPhotoPlaceholder(controller)),
        const SizedBox(height: 12),
        TText(
          "Maximum 10 photos",
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontFamily: "Inter",
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoPlaceholder(TbtTraineesController controller) {
    return GestureDetector(
      onTap: () => controller.takeGroupPhoto(),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorConstant.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ColorConstant.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt,
              size: 48,
              color: ColorConstant.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            TText(
              "Tap to take group photo",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                color: ColorConstant.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(TbtTraineesController controller) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: controller.groupPhotos.length +
              (controller.groupPhotos.length < 10 ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == controller.groupPhotos.length &&
                controller.groupPhotos.length < 10) {
              return GestureDetector(
                onTap: () => controller.takeGroupPhoto(),
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: ColorConstant.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    Icons.add_a_photo,
                    color: ColorConstant.primary,
                    size: 32,
                  ),
                ),
              );
            }

            return Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(controller.groupPhotos[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => controller.removePhoto(index),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
