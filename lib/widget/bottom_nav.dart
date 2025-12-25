import 'package:flutter/material.dart';

class CustomBottomNav extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  CustomBottomNav({required this.selectedIndex, required this.onTabSelected});

  @override
  _CustomBottomNavState createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  final List<String> _icons = [
    'assets/images/reusable/add.png',
    'assets/images/reusable/home.png',
    'assets/images/reusable/report.png',
  ];

  final List<String> _labels = ["Add", "Home", "Report"];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 10, bottom: 15), 
      decoration: BoxDecoration(
        color: Color(0xFFF5F1EE),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          _icons.length,
          (index) => GestureDetector(
            onTap: () {
              widget.onTabSelected(index);
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(
                0,
                widget.selectedIndex == index
                    ? -12
                    : 0, 
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 5),
                  Image.asset(
                    _icons[index],
                    width: widget.selectedIndex == index ? 55 : 45,
                    height: widget.selectedIndex == index ? 55 : 45,
                    fit: BoxFit.contain, // Ensures image is fully visible
                    // color: widget.selectedIndex == index
                    //     ? null // Keep original color on selection
                    //     : Colors.black.withOpacity(0.5), // Dim unselected icons
                  ),
                  SizedBox(height: 5),
                  Text(
                    _labels[index],
                    style: TextStyle(
                      color: widget.selectedIndex == index
                          ? Colors.black
                          : Colors.grey,
                      fontWeight: widget.selectedIndex == index
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';

// class CustomBottomNav extends StatefulWidget {
//   final int selectedIndex;
//   final Function(int) onTabSelected;
//   final List<Widget> pages; // Custom list of pages

//   CustomBottomNav({
//     required this.selectedIndex,
//     required this.onTabSelected,
//     required this.pages, // Pass pages dynamically
//   });

//   @override
//   _CustomBottomNavState createState() => _CustomBottomNavState();
// }

// class _CustomBottomNavState extends State<CustomBottomNav> {
//   final List<String> _icons = [
//     'assets/images/reusable/add.png',
//     'assets/images/reusable/home.png',
//     'assets/images/reusable/report.png',
//   ];

//   final List<String> _labels = ["Add", "Home", "Report"];

//   void _navigateToPage(int index) {
//     if (index != widget.selectedIndex) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => widget.pages[index]),
//       );
//     }
//     widget.onTabSelected(index);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.only(top: 10, bottom: 15),
//       decoration: BoxDecoration(
//         color: Color(0xFFF5F1EE),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(25),
//           topRight: Radius.circular(25),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black26,
//             blurRadius: 8,
//             spreadRadius: 2,
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: List.generate(
//           _icons.length,
//           (index) => GestureDetector(
//             onTap: () => _navigateToPage(index),
//             child: AnimatedContainer(
//               duration: Duration(milliseconds: 300),
//               curve: Curves.easeOut,
//               transform: Matrix4.translationValues(
//                 0,
//                 widget.selectedIndex == index ? -12 : 0,
//                 0,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Image.asset(
//                     _icons[index],
//                     width: widget.selectedIndex == index ? 55 : 45,
//                     height: widget.selectedIndex == index ? 55 : 45,
//                     fit: BoxFit.contain,
//                   ),
//                   SizedBox(height: 5),
//                   Text(
//                     _labels[index],
//                     style: TextStyle(
//                       color: widget.selectedIndex == index
//                           ? Colors.black
//                           : Colors.grey,
//                       fontWeight: widget.selectedIndex == index
//                           ? FontWeight.bold
//                           : FontWeight.normal,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
