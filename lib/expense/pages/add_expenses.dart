// import 'package:flutter/material.dart';

// // Import your pages
// import 'tab_pages/add_expense_page.dart';
// import 'tab_pages/add_income_page.dart';
// import 'tab_pages/add_loan_page.dart';

// class AddTransactionPage extends StatefulWidget {
//   const AddTransactionPage({super.key});

//   @override
//   State<AddTransactionPage> createState() => _AddTransactionPageState();
// }

// class _AddTransactionPageState extends State<AddTransactionPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);

//     _tabController.addListener(() {
//       if (_tabController.indexIsChanging) return; // Prevents double triggers

//       switch (_tabController.index) {
//         case 0:
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AddExpensePage()),
//           );
//           break;
//         case 1:
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AddIncomePage()),
//           );
//           break;
//         case 2:
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AddLoanPage()),
//           );
//           break;
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Add Transactions"),
//         bottom: TabBar(
//           controller: _tabController,
//           tabs: const [
//             Tab(text: "Expense"),
//             Tab(text: "Income"),
//             Tab(text: "Loans"),
//           ],
//         ),
//       ),
//       body: const Center(
//         child: Text(
//           "Select a tab to add details",
//           style: TextStyle(fontSize: 16, color: Colors.grey),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import 'tab_pages/add_expense_page.dart';
import 'tab_pages/add_income_page.dart';
import 'tab_pages/add_loan_page.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _pageTitle = "Add Expense";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _pageTitle = "Add Expense";
              break;
            case 1:
              _pageTitle = "Add Income";
              break;
            case 2:
              _pageTitle = "Add Loan";
              break;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text(
          _pageTitle,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: "InknutAntiqua",
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.greenAccent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.greenAccent,
          tabs: const [
            Tab(text: "Expense"),
            Tab(text: "Income"),
            Tab(text: "Loans"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          AddExpensePage(),
          AddIncomePage(),
          AddLoanPage(),
        ],
      ),
    );
  }
}
