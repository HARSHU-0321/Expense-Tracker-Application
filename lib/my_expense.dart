import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

class MyExpensePage extends StatefulWidget {
  const MyExpensePage({super.key});

  @override
  State<MyExpensePage> createState() => _MyExpensePageState();
}

class _MyExpensePageState extends State<MyExpensePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Expenses")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .collection("expenses")
            .orderBy("date", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          double total = 0;
          Map<int, double> chartData = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final amount =
            (data['amount'] as num).toDouble();
            final timestamp = data['date'] as Timestamp;
            final date = timestamp.toDate();

            if (selectedIndex == 0) {
              if (DateTime.now()
                  .difference(date)
                  .inDays <= 7) {
                total += amount;
                chartData[date.weekday] =
                    (chartData[date.weekday] ?? 0) +
                        amount;
              }
            } else {
              if (date.month == DateTime.now().month &&
                  date.year == DateTime.now().year) {
                total += amount;
                chartData[date.day] =
                    (chartData[date.day] ?? 0) +
                        amount;
              }
            }
          }

          if (chartData.isEmpty) {
            return const Center(
              child: Text("No data available"),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ToggleButtons(
                  isSelected: [
                    selectedIndex == 0,
                    selectedIndex == 1
                  ],
                  onPressed: (index) {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  children: const [
                    Padding(
                      padding:
                      EdgeInsets.symmetric(horizontal: 20),
                      child: Text("Weekly"),
                    ),
                    Padding(
                      padding:
                      EdgeInsets.symmetric(horizontal: 20),
                      child: Text("Monthly"),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Colors.blue, Colors.cyan],
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        selectedIndex == 0
                            ? "Total Weekly Expense"
                            : "Total Monthly Expense",
                        style: const TextStyle(
                            color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "₹${total.toStringAsFixed(0)}",
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Expanded(
                //   child: BarChart(
                //     BarChartData(
                //       borderData:
                //       FlBorderData(show: false),
                //       barGroups: chartData.entries
                //           .map((entry) {
                //         return BarChartGroupData(
                //           x: entry.key,
                //           barRods: [
                //             BarChartRodData(
                //               toY: entry.value,
                //               width: 14,
                //               borderRadius:
                //               BorderRadius.circular(6),
                //               color: Colors.blue,
                //             )
                //           ],
                //         );
                //       }).toList(),
                //     ),
                //   ),
                // ),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      gridData: FlGridData(show: true),

                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (selectedIndex == 0) {
                                const days = [
                                  "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
                                ];
                                if (value.toInt() >= 1 && value.toInt() <= 7) {
                                  return Text(days[value.toInt() - 1]);
                                }
                              } else {
                                return Text(value.toInt().toString());
                              }
                              return const Text("");
                            },
                          ),
                        ),
                      ),

                      borderData: FlBorderData(show: false),

                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              "₹${rod.toY.toStringAsFixed(0)}",
                              const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),

                      barGroups: chartData.entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value,
                              width: 18,
                              borderRadius: BorderRadius.circular(10),

                              // 🔥 Gradient for modern look
                              gradient: const LinearGradient(
                                colors: [Colors.blue, Colors.cyan],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data()
                      as Map<String, dynamic>;
                      final timestamp =
                      data['date'] as Timestamp;

                      return Card(
                        child: ListTile(
                          title: Text(data['title']),
                          subtitle: Text(
                              timestamp.toDate().toString()),
                          trailing: Text(
                              "₹${data['amount']}"),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}





// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:fl_chart/fl_chart.dart';
//
// class MyExpensePage extends StatefulWidget {
//   const MyExpensePage({super.key});
//
//   @override
//   State<MyExpensePage> createState() => _MyExpensePageState();
// }
//
// class _MyExpensePageState extends State<MyExpensePage> {
//   int selectedIndex = 0; // 0 weekly, 1 monthly
//
//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//
//     if (user == null) {
//       return const Scaffold(
//         body: Center(child: Text("User not logged in")),
//       );
//     }
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("My Expenses")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection("users")
//             .doc(user.uid)
//             .collection("expenses")
//             .orderBy("date", descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           final docs = snapshot.data!.docs;
//
//           double total = 0;
//           Map<int, double> chartData = {};
//
//           for (var doc in docs) {
//             final data = doc.data() as Map<String, dynamic>;
//             final amount = data['amount'] ?? 0.0;
//             final timestamp = data['date'] as Timestamp;
//             final date = timestamp.toDate();
//
//             if (selectedIndex == 0) {
//               // Weekly
//               if (DateTime
//                   .now()
//                   .difference(date)
//                   .inDays <= 7) {
//                 total += amount;
//                 chartData[date.weekday] =
//                     (chartData[date.weekday] ?? 0) + amount;
//               }
//             } else {
//               // Monthly
//               if (date.month == DateTime
//                   .now()
//                   .month &&
//                   date.year == DateTime
//                       .now()
//                       .year) {
//                 total += amount;
//                 chartData[date.day] =
//                     (chartData[date.day] ?? 0) + amount;
//               }
//             }
//           }
//
//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//
//                 // Toggle
//                 ToggleButtons(
//                   isSelected: [selectedIndex == 0, selectedIndex == 1],
//                   onPressed: (index) {
//                     setState(() {
//                       selectedIndex = index;
//                     });
//                   },
//                   children: const [
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 20),
//                       child: Text("Weekly"),
//                     ),
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 20),
//                       child: Text("Monthly"),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Total Card
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     gradient: const LinearGradient(
//                       colors: [Colors.blue, Colors.cyan],
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       Text(
//                         selectedIndex == 0
//                             ? "Total Weekly Expense"
//                             : "Total Monthly Expense",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         "₹${total.toStringAsFixed(0)}",
//                         style: const TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 // Chart
//                 Expanded(
//                   child: BarChart(
//                     BarChartData(
//                       borderData: FlBorderData(show: false),
//                       barGroups: chartData.entries.map((entry) {
//                         return BarChartGroupData(
//                           x: entry.key,
//                           barRods: [
//                             BarChartRodData(
//                               toY: entry.value,
//                               width: 14,
//                               borderRadius: BorderRadius.circular(6),
//                               color: Colors.blue,
//                             )
//                           ],
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Expense List
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: docs.length,
//                     itemBuilder: (context, index) {
//                       final data =
//                       docs[index].data() as Map<String, dynamic>;
//                       final timestamp = data['date'] as Timestamp;
//
//                       return Card(
//                         child: ListTile(
//                           title: Text(data['title']),
//                           subtitle:
//                           Text(timestamp.toDate().toString()),
//                           trailing: Text(
//                               "₹${data['amount'].toString()}"),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }


//
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'expense_provider.dart';
//
// class MyExpensePage extends StatefulWidget {
//   const MyExpensePage({super.key});
//
//   @override
//   State<MyExpensePage> createState() => _MyExpensePageState();
// }
//
// class _MyExpensePageState extends State<MyExpensePage> {
//   int selectedIndex = 0; // 0 weekly, 1 monthly
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ExpenseProvider>(context);
//
//     final total = selectedIndex == 0
//         ? provider.getWeeklyTotal()
//         : provider.getMonthlyTotal();
//
//     final data = selectedIndex == 0
//         ? provider.getWeeklyData()
//         : provider.getMonthlyData();
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("My Expenses")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//
//             // Toggle
//             ToggleButtons(
//               isSelected: [selectedIndex == 0, selectedIndex == 1],
//               onPressed: (index) {
//                 setState(() {
//                   selectedIndex = index;
//                 });
//               },
//               children: const [
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   child: Text("Weekly"),
//                 ),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   child: Text("Monthly"),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 20),
//
//             // Total Card
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(20),
//                 gradient: const LinearGradient(
//                   colors: [Colors.blue, Colors.cyan],
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Text(
//                     selectedIndex == 0
//                         ? "Total Weekly Expense"
//                         : "Total Monthly Expense",
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     "₹${total.toStringAsFixed(0)}",
//                     style: const TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             // Chart
//             Expanded(
//               child: BarChart(
//                 BarChartData(
//                   gridData: FlGridData(
//                     show: true,
//                     drawVerticalLine: false,
//                   ),
//                   titlesData: FlTitlesData(
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 45,
//                         getTitlesWidget: (value, meta) {
//                           if (value >= 1000) {
//                             return Text(
//                                 '${(value / 1000).toStringAsFixed(1)}K');
//                           }
//                           return Text(value.toInt().toString());
//                         },
//                       ),
//                     ),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (value, meta) {
//                           if (selectedIndex == 0) {
//                             const days = [
//                               "Mon",
//                               "Tue",
//                               "Wed",
//                               "Thu",
//                               "Fri",
//                               "Sat",
//                               "Sun"
//                             ];
//                             return Text(days[value.toInt()]);
//                           } else {
//                             return Text(value.toInt().toString());
//                           }
//                         },
//                       ),
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   barGroups: data.entries.map((entry) {
//                     return BarChartGroupData(
//                       x: entry.key,
//                       barRods: [
//                         BarChartRodData(
//                           toY: entry.value.toDouble(),
//                           width: 14,
//                           borderRadius: BorderRadius.circular(6),
//                           color: Colors.blue,
//                         )
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Expense List
//             Expanded(
//               child: ListView.builder(
//                 itemCount: provider.expenses.length,
//                 itemBuilder: (context, index) {
//                   final expense = provider.expenses[index];
//                   return Card(
//                     child: ListTile(
//                       title: Text(expense.title),
//                       subtitle: Text(expense.date.toString()),
//                       trailing:
//                       Text("₹${expense.amount.toStringAsFixed(0)}"),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// class MyExpensePage extends StatefulWidget {
//   const MyExpensePage({super.key});
//
//   @override
//   State<MyExpensePage> createState() => _MyExpensePageState();
// }
//
// class _MyExpensePageState extends State<MyExpensePage> {
//   int selectedIndex = 0; // 0 weekly, 1 monthly
//
//   Stream<QuerySnapshot> getExpenseStream() {
//     final user = FirebaseAuth.instance.currentUser;
//     return FirebaseFirestore.instance
//         .collection("users")
//         .doc(user!.uid)
//         .collection("expenses")
//         .orderBy("date", descending: true)
//         .snapshots();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("My Expenses")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: getExpenseStream(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           final docs = snapshot.data!.docs;
//
//           double total = 0;
//           Map<int, double> chartData = {};
//
//           for (var doc in docs) {
//             final data = doc.data() as Map<String, dynamic>;
//             final amount = (data["amount"] as num).toDouble();
//             final date = (data["date"] as Timestamp).toDate();
//
//             bool include = false;
//
//             if (selectedIndex == 0) {
//               // Weekly
//               final now = DateTime.now();
//               final startOfWeek =
//               now.subtract(Duration(days: now.weekday - 1));
//               include = date.isAfter(startOfWeek);
//             } else {
//               // Monthly
//               final now = DateTime.now();
//               include =
//                   date.month == now.month && date.year == now.year;
//             }
//
//             if (include) {
//               total += amount;
//
//               int key = selectedIndex == 0
//                   ? date.weekday - 1
//                   : date.day;
//
//               chartData[key] =
//                   (chartData[key] ?? 0) + amount;
//             }
//           }
//
//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//
//                 // Toggle
//                 ToggleButtons(
//                   isSelected: [
//                     selectedIndex == 0,
//                     selectedIndex == 1
//                   ],
//                   onPressed: (index) {
//                     setState(() {
//                       selectedIndex = index;
//                     });
//                   },
//                   children: const [
//                     Padding(
//                       padding:
//                       EdgeInsets.symmetric(horizontal: 20),
//                       child: Text("Weekly"),
//                     ),
//                     Padding(
//                       padding:
//                       EdgeInsets.symmetric(horizontal: 20),
//                       child: Text("Monthly"),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Total Card
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     gradient: const LinearGradient(
//                       colors: [Colors.blue, Colors.cyan],
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       Text(
//                         selectedIndex == 0
//                             ? "Total Weekly Expense"
//                             : "Total Monthly Expense",
//                         style: const TextStyle(
//                             color: Colors.white70),
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         "₹${total.toStringAsFixed(0)}",
//                         style: const TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 // Chart
//                 Expanded(
//                   child: BarChart(
//                     BarChartData(
//                       borderData:
//                       FlBorderData(show: false),
//                       barGroups:
//                       chartData.entries.map((entry) {
//                         return BarChartGroupData(
//                           x: entry.key,
//                           barRods: [
//                             BarChartRodData(
//                               toY:
//                               entry.value.toDouble(),
//                               width: 14,
//                               borderRadius:
//                               BorderRadius.circular(
//                                   6),
//                               color: Colors.blue,
//                             )
//                           ],
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // Expense List
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: docs.length,
//                     itemBuilder: (context, index) {
//                       final data = docs[index]
//                           .data() as Map<String, dynamic>;
//
//                       final date = (data["date"]
//                       as Timestamp)
//                           .toDate();
//
//                       return Card(
//                         child: ListTile(
//                           title:
//                           Text(data["title"]),
//                           subtitle:
//                           Text(date.toString()),
//                           trailing: Text(
//                               "₹${data["amount"].toString()}"),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'expense_provider.dart';
// import 'expense_data.dart';
//
// class MyExpensePage extends StatelessWidget {
//   const MyExpensePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ExpenseProvider>(context);
//     final expenses = provider.expenses;
//
//     Map<String, double> weeklyData = getWeeklyExpenses(expenses);
//
//     double total =
//     weeklyData.values.fold(0, (previous, current) => previous + current);
//
//     return Scaffold(
//       backgroundColor: const Color(0xffF5F7FA),
//       appBar: AppBar(
//         title: const Text("My Expenses"),
//         backgroundColor: const Color(0xff0072FF),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             buildTotalCard(total),
//             const SizedBox(height: 10),
//             ModernWeeklyChart(weeklyData: weeklyData),
//             const SizedBox(height: 20),
//             buildExpenseList(expenses),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // 🔹 TOTAL CARD
//   Widget buildTotalCard(double total) {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xff4facfe), Color(0xff00f2fe)],
//         ),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Total Weekly Expense",
//             style: TextStyle(color: Colors.white70),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "₹${total.toStringAsFixed(0)}",
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // 🔹 EXPENSE LIST
//   Widget buildExpenseList(List<ExpenseData> expenses) {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: expenses.length,
//       itemBuilder: (context, index) {
//         final expense = expenses[index];
//
//         return Card(
//           margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//           child: ListTile(
//             title: Text(expense.title),
//             subtitle: Text(expense.date),
//             trailing: Text(
//               "₹${expense.amount}",
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // 🔹 WEEKLY CALCULATION
//   Map<String, double> getWeeklyExpenses(List<ExpenseData> expenses) {
//     Map<String, double> weeklyData = {
//       "Mon": 0,
//       "Tue": 0,
//       "Wed": 0,
//       "Thu": 0,
//       "Fri": 0,
//       "Sat": 0,
//       "Sun": 0,
//     };
//
//     for (var expense in expenses) {
//       DateTime date = DateTime.parse(expense.date);
//       String day = getWeekDay(date.weekday);
//       weeklyData[day] = weeklyData[day]! + expense.amount;
//     }
//
//     return weeklyData;
//   }
//
//   String getWeekDay(int weekday) {
//     switch (weekday) {
//       case 1:
//         return "Mon";
//       case 2:
//         return "Tue";
//       case 3:
//         return "Wed";
//       case 4:
//         return "Thu";
//       case 5:
//         return "Fri";
//       case 6:
//         return "Sat";
//       case 7:
//         return "Sun";
//       default:
//         return "Mon";
//     }
//   }
// }
//
// class ModernWeeklyChart extends StatelessWidget {
//   final Map<String, double> weeklyData;
//
//   const ModernWeeklyChart({super.key, required this.weeklyData});
//
//   @override
//   Widget build(BuildContext context) {
//     final values = weeklyData.values.toList();
//     final maxY = values.isEmpty
//         ? 100.0
//         : (values.reduce((a, b) => a > b ? a : b) + 500).toDouble();
//     // final maxY =
//     // values.isEmpty ? 100 : (values.reduce((a, b) => a > b ? a : b) + 500);
//
//     return Container(
//       padding: const EdgeInsets.all(20),
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.15),
//             blurRadius: 12,
//             offset: const Offset(0, 6),
//           )
//         ],
//       ),
//       child: SizedBox(
//         height: 220,
//         child: BarChart(
//           BarChartData(
//             maxY: maxY,
//             borderData: FlBorderData(show: false),
//             titlesData: FlTitlesData(
//               leftTitles: AxisTitles(
//                 sideTitles: SideTitles(showTitles: true),
//               ),
//               bottomTitles: AxisTitles(
//                 sideTitles: SideTitles(
//                   showTitles: true,
//                   getTitlesWidget: (value, meta) {
//                     List<String> days = weeklyData.keys.toList();
//                     return Text(days[value.toInt()]);
//                   },
//                 ),
//               ),
//             ),
//             barGroups: List.generate(values.length, (index) {
//               return BarChartGroupData(
//                 x: index,
//                 barRods: [
//                   BarChartRodData(
//                     toY: values[index].toDouble(),
//                     // toY: values[index],
//                     width: 20,
//                     borderRadius: BorderRadius.circular(8),
//                     gradient: const LinearGradient(
//                       colors: [
//                         Color(0xff00C6FF),
//                         Color(0xff0072FF),
//                       ],
//                       begin: Alignment.bottomCenter,
//                       end: Alignment.topCenter,
//                     ),
//                   ),
//                 ],
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
// }

