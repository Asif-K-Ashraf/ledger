
import 'package:flutter/material.dart';
import 'package:ledger/expense/pages/home_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    navigateToMain();
  }

  Future<void> navigateToMain() async {
    await Future.delayed(Duration(seconds: 2)); 
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ExpenseHomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff1C1D1F),
      body: Center(
        child: Text(
          'Ledger',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontFamily: 'InknutAntiqua',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
