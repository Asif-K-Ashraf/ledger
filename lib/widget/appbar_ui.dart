// import 'package:flutter/material.dart';

// class AppbarUi extends StatelessWidget implements PreferredSizeWidget {
//   final String title;

//   const AppbarUi({super.key, required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       iconTheme: IconThemeData(color: Color(0xffC9C78C)),
//       backgroundColor: Color(0xff1C1D1F),
//       title: Text(
//         title,
//         style: TextStyle(
//           fontFamily: 'InknutAntiqua',
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//     );
//   }

//   @override
//   Size get preferredSize => Size.fromHeight(kToolbarHeight);
// }

import 'package:flutter/material.dart';

class AppbarUi extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool centerTitle;

  const AppbarUi({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      iconTheme: const IconThemeData(color: Color(0xffC9C78C)),
      backgroundColor: const Color(0xff1C1D1F),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'InknutAntiqua',
          fontWeight: FontWeight.bold,
          fontSize: 35,
          color: Colors.white,
        ),
      ),
      actions: actions,
      centerTitle: centerTitle,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
