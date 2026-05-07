import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/add_expense_screen.dart';
import 'screens/analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('expensesBox');
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final box = Hive.box('expensesBox');

  List get expenses => box.values.toList();

  void addExpense(String title, double amount) {
    box.add({"title": title, "amount": amount});
    setState(() {});
  }

  void deleteExpense(int index) {
    box.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    double balance = expenses.fold(
      0,
          (sum, e) => sum + e["amount"],
    );

    return Scaffold(

      appBar: AppBar(
        title: const Text("Finance"),
        centerTitle: false,
        backgroundColor: Colors.black,
        elevation: 0,

        // 📊 PIE CHART BUTTON
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AnalyticsScreen(),
                ),
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // 🔵 ANIMATED BALANCE CARD
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: balance),
              duration: const Duration(milliseconds: 800),

              builder: (context, value, child) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        "Total Balance",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "₹ ${value.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Transactions",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,

                itemBuilder: (context, index) {

                  final e = expenses[index];
                  final isIncome = e["amount"] > 0;

                  return Dismissible(
                    key: Key(index.toString()),

                    onDismissed: (_) {
                      deleteExpense(index);
                    },

                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),

                    child: AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 300),

                      child: AnimatedScale(
                        scale: 1,
                        duration: const Duration(milliseconds: 200),

                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: const Color(0xFF1C1C1C),
                            borderRadius: BorderRadius.circular(15),
                          ),

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [

                              Text(
                                e["title"],
                                style: const TextStyle(fontSize: 16),
                              ),

                              Text(
                                "${isIncome ? '+' : '-'} ₹${e["amount"].abs()}",
                                style: TextStyle(
                                  color: isIncome ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 🔵 ANIMATED FAB
      floatingActionButton: AnimatedScale(
        scale: 1,
        duration: const Duration(milliseconds: 150),

        child: FloatingActionButton(
          backgroundColor: Colors.blue,

          onPressed: () async {

            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddExpenseScreen(),
              ),
            );

            if (result != null) {
              addExpense(result["title"], result["amount"]);
            }
          },

          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}