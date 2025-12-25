import 'package:ledger/expense/pages/home_page.dart';
import 'package:ledger/expense/pages/loan/loan_details.dart';

import 'package:flutter/material.dart';

class DrawerUi extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Color(0xff1C1D1F),
      child: ListView(
        children: [
          ListTile(title: Image.asset("assets/images/me.png")),
          ListTile(
            title: Text(
              'Asif K Ashraf',
              style: TextStyle(
                fontFamily: 'InknutAntiqua',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Divider(indent: 15, endIndent: 15),
       
          ListTile(
            title: Text(
              'Expenses',
              style: TextStyle(
                fontFamily: 'InknutAntiqua',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => ExpenseHomePage()),
              );
            },
          ),
          // ListTile(
          //   title: Text(
          //     'Revenue',
          //     style: TextStyle(
          //       fontFamily: 'InknutAntiqua',
          //       fontWeight: FontWeight.bold,
          //       color: Colors.white,
          //     ),
          //   ),
          //   onTap: () {
          //     // Navigate to Revenue page
          //   },
          // ),
          ListTile(
            title: Text(
              'Loans',
              style: TextStyle(
                fontFamily: 'InknutAntiqua',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoanDetailsPage()),
              );
            },
          ),
          ListTile(
            title: Text(
              'Profile',
              style: TextStyle(
                fontFamily: 'InknutAntiqua',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            onTap: () {
              // Navigate to Profile page
            },
          ),
        ],
      ),
    );
  }

  // Function to confirm logout
}
