// import 'package:flutter/material.dart';

// class Inputf extends StatefulWidget {
//   final TextEditingController controller;
//   final String label;
//   final bool ispassword;

//   const Inputf({
//     Key? key,
//     required this.controller,
//     required this.label,
//     this.ispassword = false,
//   }) : super(key: key);

//   @override
//   State<Inputf> createState() => _InputfState();
// }

// class _InputfState extends State<Inputf> {
//   bool _obscure = true;
//   @override
//   void initState() {
//     super.initState();
//     _obscure = widget.ispassword; // Only obscure if it's a password field
//   }

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//         obscureText: _obscure,
//         style: TextStyle(color: Colors.white),
//         decoration: InputDecoration(
//             filled: true,
//             fillColor: Color(0x73423F3F),
//             labelStyle: TextStyle(color: Colors.white),
//             labelText: widget.label,
//             enabledBorder: OutlineInputBorder(
//                 // borderSide: BorderSide(color: Colors.white),
//                 borderRadius: BorderRadius.circular(15)),
//             focusedBorder: OutlineInputBorder(
//                 borderSide: BorderSide(color: Colors.white),
//                 borderRadius: BorderRadius.circular(15))));
//   }
// }
import 'package:flutter/material.dart';

class Inputf extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool ispassword;
  final TextInputType keyboardType;

  final String? Function(String?)? validator; // Add validator parameter

  const Inputf({
    Key? key,

    required this.controller,
    required this.label,
    this.ispassword = false,
    this.keyboardType = TextInputType.text,
    this.validator, // Add validator parameter
  }) : super(key: key);

  @override
  State<Inputf> createState() => _InputfState();
}

class _InputfState extends State<Inputf> {
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _obscure = widget.ispassword; // Obscure only if it's a password field
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      
      controller: widget.controller,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        
        filled: true,
        fillColor: Color(0x73423F3F),
        labelStyle: TextStyle(color: Colors.white),
        labelText: widget.label,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(15),
        ),
        // Show password toggle icon if it's a password field
        suffixIcon: widget.ispassword
            ? IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _obscure = !_obscure;
                  });
                },
              )
            : null,
      ),
      validator: widget.validator, // Pass the validator to TextFormField
    );
  }
}
