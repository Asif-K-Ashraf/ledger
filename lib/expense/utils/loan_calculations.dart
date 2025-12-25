import 'dart:math';

/// Calculate EMI based on Principal, Annual Interest Rate (%), and Tenure (months)
double calculateEmi({
  required double principal,
  required double annualRate,
  required int months,
}) {
  double monthlyRate = annualRate / 12 / 100;
  double emi = (principal * monthlyRate * pow(1 + monthlyRate, months)) /
      (pow(1 + monthlyRate, months) - 1);
  return emi;
}

/// Calculate Interest Rate from EMI, Principal and Tenure
/// Uses binary search to approximate rate
double calculateInterestRate({
  required double principal,
  required double emi,
  required int months,
}) {
  double low = 0.0;
  double high = 1.0;
  double rate = 0.0;

  for (int i = 0; i < 100; i++) {
    rate = (low + high) / 2;
    double calcEmi =
        (principal * rate * pow(1 + rate, months)) / (pow(1 + rate, months) - 1);
    if ((calcEmi - emi).abs() < 0.01) break;
    if (calcEmi > emi) {
      high = rate;
    } else {
      low = rate;
    }
  }

  return rate * 12 * 100; // annual percentage
}

/// Calculate total repayable amount
double calculateTotalRepayable(double emi, int months) => emi * months;

/// Calculate total interest
double calculateTotalInterest(double totalRepayable, double principal) =>
    totalRepayable - principal;
