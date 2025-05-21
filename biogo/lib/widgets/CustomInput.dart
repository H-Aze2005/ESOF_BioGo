import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final Color inputColor;
  final bool darkMode;
  final String? hintText;
  final bool obscureText;
  final TextInputType keyboardType;
  final Function(String)? onChanged;
  final bool readOnly;
  final String? errorText;

  const CustomInput({
    super.key,
    required this.controller,
    required this.label,
    required this.inputColor,
    this.darkMode = false,
    this.hintText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.readOnly = false,
    this.errorText,
  });

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.errorText != null ? Colors.red : widget.inputColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(80, 48, 123, 221),
                blurRadius: 10,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            obscureText: _obscure,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
            readOnly: widget.readOnly,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hintText,
              labelStyle: GoogleFonts.montserrat(
                color: widget.darkMode ? Colors.white : const Color.fromRGBO(131, 131, 131, 1.0),
                fontWeight: FontWeight.w600,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(color: borderColor, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(color: borderColor, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(color: Colors.red, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(color: Colors.red, width: 1.5),
              ),
              filled: true,
              fillColor: widget.darkMode
                  ? const Color.fromRGBO(32, 30, 80, 1.0)
                  : Colors.white,
              suffixIcon: widget.readOnly
                  ? Icon(
                      Icons.lock_outline,
                      color: widget.darkMode
                          ? Colors.white
                          : const Color.fromRGBO(131, 131, 131, 1.0),
                    )
                  : (widget.obscureText
                      ? IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: widget.darkMode
                                ? Colors.white
                                : const Color.fromRGBO(131, 131, 131, 1.0),
                          ),
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                        )
                      : null),
            ),
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 2.0, left: 8.0),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.montserrat(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}