import 'package:flutter/material.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Us"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            SizedBox(height: 10),

            Text(
              "📞 Phone",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text("+91 98765 43210"),

            SizedBox(height: 20),

            Text(
              "📧 Email",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text("support@example.com"),

            SizedBox(height: 20),

            Text(
              "📍 Address",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text("Telangana, India"),
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'expense_data.dart';
//
// class MyExpensePage extends StatefulWidget {
//   const MyExpensePage({super.key});
//
//   @override
//   State<MyExpensePage> createState() => _MyExpensePageState();
// }
//
// class _MyExpensePageState extends State<MyExpensePage> {
//   // WEEKLY TOTALS (Mon–Sun → 1–7)
//   Map<int, double> weeklyTotals() {
//     Map<int, double> data = {};
//
//     for (var e in expenseList) {
//       final cost = double.tryParse(e['cost'] ?? '0') ?? 0;
//       final day = DateTime.now().weekday; // simple demo logic
//       data[day] = (data[day] ?? 0) + cost;
//     }
//     return data;
//   }
//
//   // MONTHLY TOTALS (Jan–Dec → 1–12)
//   Map<int, double> monthlyTotals() {
//     Map<int, double> data = {};
//
//     for (var e in expenseList) {
//       final cost = double.tryParse(e['cost'] ?? '0') ?? 0;
//       final month = DateTime.now().month;
//       data[month] = (data[month] ?? 0) + cost;
//     }
//     return data;
//   }
//
//   List<BarChartGroupData> buildBars(Map<int, double> data) {
//     return data.entries.map((e) {
//       return BarChartGroupData(
//         x: e.key,
//         barRods: [
//           BarChartRodData(
//             toY: e.value,
//             width: 18,
//             color: Colors.teal,
//             borderRadius: BorderRadius.circular(6),
//           ),
//         ],
//       );
//     }).toList();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final weekly = weeklyTotals();
//     final monthly = monthlyTotals();
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("My Expenses")),
//       body: expenseList.isEmpty
//           ? const Center(
//         child: Text(
//           "No expenses added yet",
//           style: TextStyle(fontSize: 16),
//         ),
//       )
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Weekly Expense Analysis",
//               style:
//               TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               height: 250,
//               child: BarChart(
//                 BarChartData(
//                   barGroups: buildBars(weekly),
//                   borderData: FlBorderData(show: false),
//                   titlesData: FlTitlesData(show: false),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             const Text(
//               "Monthly Expense Analysis",
//               style:
//               TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               height: 250,
//               child: BarChart(
//                 BarChartData(
//                   barGroups: buildBars(monthly),
//                   borderData: FlBorderData(show: false),
//                   titlesData: FlTitlesData(show: false),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//




// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'expense_data.dart';
//
// class MyExpensePage extends StatelessWidget {
//   const MyExpensePage({super.key});
//
//   Map<int, double> weeklyTotals() {
//     Map<int, double> data = {};
//     for (var e in expenseList) {
//       int day = DateTime.now().weekday;
//       data[day] = (data[day] ?? 0) + double.parse(e['cost']!);
//     }
//     return data;
//   }
//
//   Map<int, double> monthlyTotals() {
//     Map<int, double> data = {};
//     for (var e in expenseList) {
//       int month = DateTime.now().month;
//       data[month] = (data[month] ?? 0) + double.parse(e['cost']!);
//     }
//     return data;
//   }
//
//   List<BarChartGroupData> buildBars(Map<int, double> data) {
//     return data.entries.map((e) {
//       return BarChartGroupData(
//         x: e.key,
//         barRods: [
//           BarChartRodData(
//             toY: e.value,
//             width: 20,
//             color: Colors.teal,
//           ),
//         ],
//       );
//     }).toList();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final weekly = weeklyTotals();
//     final monthly = monthlyTotals();
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("My Expenses")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Weekly Expense Comparison",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(
//               height: 250,
//               child: BarChart(
//                 BarChartData(
//                   barGroups: buildBars(weekly),
//                   titlesData: FlTitlesData(show: false),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             const Text(
//               "Monthly Expense Comparison",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(
//               height: 250,
//               child: BarChart(
//                 BarChartData(
//                   barGroups: buildBars(monthly),
//                   titlesData: FlTitlesData(show: false),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

