import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyAutocompleteCapital extends StatelessWidget {
  final String labelText;
  final TextStyle labelStyle;
  final TextStyle textStyle;
  final List<String> dropdownItems;
  final TextEditingController textController;
  final Color colorLine;
  final Icon suffixIcon;
  final Function(String?) onValueChanged;
  final bool toUppercase;

  final Function(String?) onValueChange;
  const MyAutocompleteCapital({
    super.key,
    required this.labelText,
    required this.labelStyle,
    required this.dropdownItems,
    required this.textController,
    required this.colorLine,
    required this.suffixIcon,
    required this.textStyle,
    required this.onValueChanged,
    required this.onValueChange,
    required this.toUppercase,
  });

  String getTextFieldText() {
    return textController.text;
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        final String searchText = toUppercase
            ? textEditingValue.text.toUpperCase()
            : textEditingValue.text.toLowerCase();

        return dropdownItems.where((String option) {
          final String optionText = toUppercase ? option.toUpperCase() : option.toLowerCase();
          return optionText.contains(searchText);
        }).toList();
      },
      onSelected: (String selection) {
        onValueChanged(selection);
      },
      fieldViewBuilder: (BuildContext context, TextEditingController textController, FocusNode fieldFocusNode, VoidCallback onFieldSubmitted) {
        return TextField(
          inputFormatters: [UpperCaseTextFormatter()],
          textCapitalization: TextCapitalization.characters,
          onChanged: (String text) {
            onValueChange(text);
          },
          controller: textController,
          focusNode: fieldFocusNode,
          decoration: InputDecoration(
            labelText: labelText,
            labelStyle: labelStyle,
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: colorLine,
              ),
            ),
            suffixIcon: suffixIcon,
          ),
          style: textStyle,
        );
      },
      optionsViewBuilder: (
          BuildContext context,
          AutocompleteOnSelected<String> onSelected,
          Iterable<String> options,
          ) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            child: Container(
              width: 200,
              height: 150,
              color: Colors.white,
              child: ListView.builder(
                padding: const EdgeInsets.all(10.0),
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  final String option = options.elementAt(index);
                  return GestureDetector(
                    onTap: () {
                      onSelected(option);
                    },
                    child: ListTile(
                      title: Text(option, style: TextStyle(color: colorLine)),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
