// import 'package:ledger/expense/pages/add_expenses.dart';
// import 'package:ledger/widget/drawer_ui.dart';
// import 'package:flutter/material.dart';

// import 'package:ledger/expense/pages/expense_report.dart';
// import 'package:ledger/widget/appbar_ui.dart';
// import 'package:ledger/widget/bottom_nav.dart';

// class ExpenseHomePage extends StatefulWidget {
//   const ExpenseHomePage({super.key});

//   @override
//   State<ExpenseHomePage> createState() => _ExpenseHomePageState();
// }

// class _ExpenseHomePageState extends State<ExpenseHomePage> {
//   int _selectedIndex = 1;

//   // Pages list
//   final List<Widget Function()> _pages = [
//     () => AddTransactionPage(),
//     () => ExpenseMainScreen(),
//     () => ExpenseReportPage(),
//   ];

//   void _onTabSelected(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xff1C1D1F),
//       body: _pages[_selectedIndex](),
//       bottomNavigationBar: CustomBottomNav(
//         selectedIndex: _selectedIndex,
//         onTabSelected: _onTabSelected,
//       ),
//     );
//   }
// }

// class ExpenseMainScreen extends StatelessWidget {
//   const ExpenseMainScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppbarUi(title: 'Expenses'),
//       drawer: DrawerUi(),
//       backgroundColor: const Color(0xff1C1D1F),
//       body: const Center(
//         child: Text(
//           'Expense Dashboard',
//           style: TextStyle(color: Colors.white70, fontSize: 16),
//         ),
//       ),
//     );
//   }
// }

// Replace your existing file with this content.

import 'package:ledger/expense/models_expense/expense_category_data.dart';
import 'package:ledger/expense/pages/add_expenses.dart';
import 'package:ledger/expense/pages/pie_chart.dart';
import 'package:ledger/expense/utils/expense_data_loader.dart';
import 'package:ledger/expense/utils/expense_summery_card.dart';
import 'package:ledger/widget/drawer_ui.dart';
import 'package:flutter/material.dart';

import 'package:ledger/expense/pages/expense_report.dart';
import 'package:ledger/widget/appbar_ui.dart';
import 'package:ledger/widget/bottom_nav.dart';

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  int _selectedIndex = 1;

  // Use Widgets (not widget factories) so IndexedStack preserves state properly.
  final List<Widget> _pages = [
    AddTransactionPage(),
    const ExpenseMainScreen(), // body-only (no Scaffold)
    const ExpenseReportPage(),
  ];

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1C1D1F),

      // Parent scaffold owns AppBar and Drawer
      appBar: AppbarUi(title: 'Expenses'),
      drawer: DrawerUi(),

      // IndexedStack keeps page state (and avoids re-creating widgets)
      body: IndexedStack(index: _selectedIndex, children: _pages),

      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}

///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///

/// Body-only screen. IMPORTANT: no Scaffold here.
class ExpenseMainScreen extends StatelessWidget {
  const ExpenseMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ExpenseCategoryData>>(
      future: loadCategorySummary(),
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final categories = snapshot.data ?? [];

        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        // available vertical space is implicitly the scaffold body between appBar & bottomNav
        // We'll reserve a top fixed height for the pie card (adjust as needed for your design).
        const double topZoneHeight = 380; // reserved area for card + spacing
        const double cardHeight =
            320; // card height containing background + pie
        const double pieDiameter =
            240; // pie size -- MUST be less than cardHeight

        return SafeArea(
          child: Column(
            children: [
              // Title (optional)
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    'Pie Chart',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Top zone: centers the card (and therefore the pie) and prevents it from being pushed
              SizedBox(
                height: topZoneHeight,
                width: double.infinity,
                child: Center(
                  child: Container(
                    height: 700,
                    width: MediaQuery.of(context).size.width * 0.92,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: Opacity(
                            opacity: 0.45,
                            child: Image.asset(
                              'assets/images/expense.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        // Pie chart forced to fit inside the card
                        Center(
                          child: SizedBox(
                            width: pieDiameter,
                            height: pieDiameter,
                            child: ExpenseRingChart(
                              categories: categories,
                              size: pieDiameter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Bottom area: summary. It's scrollable so it won't push the top zone.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: SingleChildScrollView(
                    child: ExpenseSummaryCard(categories: categories),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
