import 'package:flutter/material.dart';

class CustomLedgerCard extends StatelessWidget {
  final String title;       // Category name
  final String subtitle;    // Date
  final String trailing;    // Amount
  final Color backgroundColor;
  final Color textColor;

  const CustomLedgerCard({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.backgroundColor = const Color(0xFF2E2E2E),
    this.textColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Category and Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                trailing,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Row 2: Date
          Text(
            subtitle,
            style: TextStyle(
              color: textColor.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
