import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive/hive.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final box = Hive.box('expensesBox');
    final data = box.values.toList();

    double income = 0;
    double expense = 0;

    for (var e in data) {
      double amount = e["amount"];

      if (amount > 0) {
        income += amount;
      } else {
        expense += amount.abs();
      }
    }

    double total = income + expense;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(height: 20),

            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: income,
                      color: Colors.green,
                      title: "Income",
                      radius: 80,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    PieChartSectionData(
                      value: expense,
                      color: Colors.red,
                      title: "Expense",
                      radius: 80,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            Text(
              "Total Income: ₹${income.toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 18),
            ),

            Text(
              "Total Expense: ₹${expense.toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 18),
            ),

            Text(
              "Balance: ₹${(income - expense).toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}