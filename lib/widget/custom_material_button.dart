// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'custom_text_t.dart';

class CustomMaterialButton extends StatelessWidget {
  const CustomMaterialButton({
    super.key,
    this.onPressed,
    required this.title,
    this.buttonColor,
  });

  final Function()? onPressed;
  final String title;
  final MaterialColor? buttonColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: MaterialButton(
        shape: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.transparent)),
        height: 50.0,
        minWidth: double.infinity,
        color: buttonColor ?? ColorConstant.primary,
        onPressed: onPressed,
        child: TText(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: ColorConstant.white,
              ),
        ),
      ),
    );
  }
}
