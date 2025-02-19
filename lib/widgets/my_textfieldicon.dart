import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ivra_app/utils/color_palette.dart';

class MyTextfieldIcon extends StatelessWidget {
  final FormFieldValidator? validator;
  final String labelText;
  final TextStyle? labelStyle;
  final TextStyle? textStyle;
  final TextEditingController textController;
  final Color? colorLine;
  final Color? colorLineBase;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool? enabled;
  final Function()? onTap;
  final bool? toUpperCase;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;
  final bool? formatting;


  const MyTextfieldIcon({
    super.key,
    required this.labelText,
    this.labelStyle,
    required this.textController,
    this.colorLine,
    this.suffixIcon,
    this.textStyle,
    this.enabled,
    this.onTap,
    this.toUpperCase,
    this.keyboardType,
    this.onChanged,
    this.colorLineBase,
    this.formatting,
    this.prefixIcon,
    this.validator
  });

  @override
  Widget build(BuildContext context) {
    return TextField(

      controller: textController,
      inputFormatters:
          toUpperCase != null ? (toUpperCase! ? [UpperCaseTextFormatter()] : (formatting == null ? [TitleCaseTextFormatter()]  :(formatting!? [TitleCaseTextFormatter()] : null)))
          :  (formatting == null ? [TitleCaseTextFormatter()]  :(formatting!? [TitleCaseTextFormatter()] : null)),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: labelStyle?? const TextStyle(fontSize: 16, color: ColorPalette.primaryColor),
        prefixIcon: prefixIcon,
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorLine != null? colorLine! : ColorPalette.primaryColor)),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorLineBase != null? colorLineBase! : ColorPalette.primaryColor)),

        suffixIcon: suffixIcon,
      ),
      style: textStyle?? const TextStyle(fontSize: 16), enableInteractiveSelection: enabled ?? true, readOnly: enabled != null? !enabled! : false,
      onTap: onTap, keyboardType: keyboardType, onChanged: onChanged,
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(), // Convierte el texto a mayúsculas
      selection: newValue.selection,
    );
  }
}

class TitleCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Convierte el texto a título, lo que significa que la primera letra de cada palabra está en mayúscula.
    return TextEditingValue(
      text: toTitleCase(newValue.text),
      selection: newValue.selection,
    );
  }

  String toTitleCase(String text) {
    if (text.isEmpty) {
      return '';
    }
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}
