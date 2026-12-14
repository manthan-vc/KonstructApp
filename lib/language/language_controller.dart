// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

// Project imports:
import 'package:konstruct/widget/toast_dialog.dart';
import '../sessions/local_preference.dart';

class LanguageGetxController extends GetxController {
  final Rx<TranslateLanguage> currentLanguage = TranslateLanguage.english.obs;
  final RxBool isLoading = false.obs;

  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  OnDeviceTranslator? _translator;

  final Map<String, TranslateLanguage> supportedLanguages = {
    'English': TranslateLanguage.english,
    'Hindi': TranslateLanguage.hindi,
    'Marathi': TranslateLanguage.marathi,
  };

  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  Future<void> loadSavedLanguage() async {
    final saved = await LocalPreference.getSelectedLanguage();

    TranslateLanguage language = TranslateLanguage.english;

    if (saved == 'hindi') {
      language = TranslateLanguage.hindi;
    } else if (saved == 'marathi') {
      language = TranslateLanguage.marathi;
    } else {
      language = TranslateLanguage.english;
    }

    currentLanguage.value = language;
    await _prepareTranslator(language);
  }

  Future<void> changeLanguage(
    TranslateLanguage language, {
    BuildContext? context,
  }) async {
    try {
      isLoading.value = true;

      await _prepareTranslator(language);

      currentLanguage.value = language;
      await LocalPreference.setSelectedLanguage(_languageKey(language));

      Get.updateLocale(Locale(_localeCode(language)));

      showToastDialog(msg: "Language changed successfully");
    } catch (e) {
      showToastDialog(msg: "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _prepareTranslator(TranslateLanguage language) async {
    _translator?.close();
    _translator = null;

    if (language == TranslateLanguage.english) {
      return;
    }

    final code = language.bcpCode;
    final isDownloaded = await _modelManager.isModelDownloaded(code);

    if (!isDownloaded) {
      await _modelManager.downloadModel(code);
    }

    _translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: language,
    );
  }

  Future<String> translateTText(String text) async {
    if (text.trim().isEmpty) return text;
    if (currentLanguage.value == TranslateLanguage.english) return text;
    if (_translator == null) return text;

    try {
      String translated = await _translator!.translateText(text);

      if (currentLanguage.value == TranslateLanguage.arabic) {
        translated = _convertDigitsToMarathi(translated);
      } else if (currentLanguage.value == TranslateLanguage.hindi) {
        translated = _convertDigitsToHindi(translated);
      }

      return translated;
    } catch (e) {
      return text;
    }
  }

  String _languageKey(TranslateLanguage language) {
    if (language == TranslateLanguage.hindi) return 'hindi';
    if (language == TranslateLanguage.marathi) return 'marathi';
    return 'english';
  }

  String _localeCode(TranslateLanguage language) {
    if (language == TranslateLanguage.hindi) return 'hi';
    if (language == TranslateLanguage.arabic) return 'mr';
    return 'en';
  }

  String _convertDigitsToMarathi(String text) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const marathi = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(english[i], marathi[i]);
    }
    return text;
  }

  String _convertDigitsToHindi(String text) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const hindi = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(english[i], hindi[i]);
    }
    return text;
  }

  @override
  void onClose() {
    _translator?.close();
    super.onClose();
  }
}
