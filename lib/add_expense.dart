import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final TextEditingController typeController = TextEditingController();
  final TextEditingController costController = TextEditingController();

  void addExpense() async {
    final type = typeController.text.trim();
    final cost = costController.text.trim();

    if (type.isEmpty || cost.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("expenses")
        .add({
      "title": type,
      "amount": double.parse(cost),
      "date": Timestamp.now(),
    });

    typeController.clear();
    costController.clear();
  }

  void editExpense(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final editTypeController =
    TextEditingController(text: data['title']);
    final editCostController =
    TextEditingController(text: data['amount'].toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Expense"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editTypeController,
                decoration:
                const InputDecoration(labelText: "Expense Type"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: editCostController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration:
                const InputDecoration(labelText: "Cost"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await doc.reference.update({
                  "title": editTypeController.text.trim(),
                  "amount":
                  double.parse(editCostController.text.trim()),
                });
                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Add Expenses")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FORM
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: typeController,
                      decoration: const InputDecoration(
                        labelText: "Expense Type",
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: costController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: "Cost",
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: addExpense,
                        child: const Text("Add Expense"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // FIRESTORE TABLE
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(user!.uid)
                    .collection("expenses")
                    .orderBy("date", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return SingleChildScrollView(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("Date")),
                        DataColumn(label: Text("Type")),
                        DataColumn(label: Text("Cost")),
                        DataColumn(label: Text("Actions")),
                      ],
                      rows: docs.map((doc) {
                        final data =
                        doc.data() as Map<String, dynamic>;
                        final timestamp = data['date'] as Timestamp;

                        return DataRow(cells: [
                          // DataCell(Text(
                          //     timestamp.toDate().toString())),
                          DataCell(Text(
                              "${timestamp.toDate().year}-${timestamp.toDate().month.toString().padLeft(2, '0')}-${timestamp.toDate().day.toString().padLeft(2, '0')}"
                          )),
                          DataCell(Text(data['title'])),
                          DataCell(Text(
                              "₹${data['amount'].toString()}")),
                          DataCell(Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blue),
                                onPressed: () => editExpense(doc),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () {
                                  doc.reference.delete();
                                },
                              ),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'expense_provider.dart';
//
// class AddExpensePage extends StatefulWidget {
//   const AddExpensePage({super.key});
//
//   @override
//   State<AddExpensePage> createState() => _AddExpensePageState();
// }
//
// class _AddExpensePageState extends State<AddExpensePage> {
//   final TextEditingController typeController = TextEditingController();
//   final TextEditingController costController = TextEditingController();
//
//   void addExpense() async {
//     final type = typeController.text.trim();
//     final cost = costController.text.trim();
//
//     if (type.isEmpty || cost.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//
//     // 🔥 Save to Firestore
//     await FirebaseFirestore.instance
//         .collection("users")
//         .doc(user.uid)
//         .collection("expenses")
//         .add({
//       "title": type,
//       "amount": double.parse(cost),
//       "date": Timestamp.now(),
//     });
//
//     // Keep your Provider logic
//     Provider.of<ExpenseProvider>(context, listen: false).addExpense(
//       type,
//       double.parse(cost),
//       DateTime.now(),
//     );
//
//     typeController.clear();
//     costController.clear();
//   }
//
//   void editExpense(int index, String oldTitle, double oldAmount) {
//     final editTypeController = TextEditingController(text: oldTitle);
//     final editCostController =
//     TextEditingController(text: oldAmount.toStringAsFixed(0));
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Edit Expense"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: editTypeController,
//                 decoration: const InputDecoration(
//                   labelText: "Expense Type",
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: editCostController,
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                 ],
//                 decoration: const InputDecoration(
//                   labelText: "Cost",
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 final user = FirebaseAuth.instance.currentUser;
//                 if (user == null) return;
//
//                 final snapshot = await FirebaseFirestore.instance
//                     .collection("users")
//                     .doc(user.uid)
//                     .collection("expenses")
//                     .get();
//
//                 await snapshot.docs[index].reference.update({
//                   "title": editTypeController.text.trim(),
//                   "amount":
//                   double.parse(editCostController.text.trim()),
//                 });
//
//                 Provider.of<ExpenseProvider>(context, listen: false)
//                     .updateExpense(
//                   index,
//                   editTypeController.text.trim(),
//                   double.parse(editCostController.text.trim()),
//                 );
//
//                 Navigator.pop(context);
//               },
//               child: const Text("Update"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ExpenseProvider>(context);
//     final expenses = provider.expenses;
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("Add Expenses")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // FORM
//             Card(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     TextField(
//                       controller: typeController,
//                       decoration: const InputDecoration(
//                         labelText: "Expense Type",
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: costController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly,
//                       ],
//                       decoration: const InputDecoration(
//                         labelText: "Cost",
//                       ),
//                     ),
//                     const SizedBox(height: 15),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: addExpense,
//                         child: const Text("Add Expense"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // TABLE
//             Expanded(
//               child: SingleChildScrollView(
//                 child: DataTable(
//                   columns: const [
//                     DataColumn(label: Text("Date")),
//                     DataColumn(label: Text("Type")),
//                     DataColumn(label: Text("Cost")),
//                     DataColumn(label: Text("Actions")),
//                   ],
//                   rows: List.generate(expenses.length, (index) {
//                     final expense = expenses[index];
//
//                     return DataRow(cells: [
//                       DataCell(Text(
//                         "${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}",
//                       )),
//                       DataCell(Text(expense.title)),
//                       DataCell(
//                           Text("₹${expense.amount.toStringAsFixed(0)}")),
//                       DataCell(
//                         Row(
//                           children: [
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.edit,
//                                 size: 18,
//                                 color: Colors.blue,
//                               ),
//                               onPressed: () {
//                                 editExpense(
//                                   index,
//                                   expense.title,
//                                   expense.amount,
//                                 );
//                               },
//                             ),
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.delete,
//                                 size: 18,
//                                 color: Colors.red,
//                               ),
//                               onPressed: () async {
//                                 final user =
//                                     FirebaseAuth.instance.currentUser;
//                                 if (user == null) return;
//
//                                 final snapshot =
//                                 await FirebaseFirestore.instance
//                                     .collection("users")
//                                     .doc(user.uid)
//                                     .collection("expenses")
//                                     .get();
//
//                                 await snapshot.docs[index]
//                                     .reference
//                                     .delete();
//
//                                 provider.deleteExpense(index);
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ]);
//                   }),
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
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'expense_provider.dart';
//
// class AddExpensePage extends StatefulWidget {
//   const AddExpensePage({super.key});
//
//   @override
//   State<AddExpensePage> createState() => _AddExpensePageState();
// }
//
// class _AddExpensePageState extends State<AddExpensePage> {
//   final TextEditingController typeController = TextEditingController();
//   final TextEditingController costController = TextEditingController();
//
//   // ✅ ADD EXPENSE
//   void addExpense() async {
//     final type = typeController.text.trim();
//     final cost = costController.text.trim();
//
//     if (type.isEmpty || cost.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//
//     await FirebaseFirestore.instance
//         .collection("users")
//         .doc(user.uid)
//         .collection("expenses")
//         .add({
//       "title": type,
//       "amount": double.parse(cost),
//       "date": Timestamp.now(),
//     });
//
//     Provider.of<ExpenseProvider>(context, listen: false)
//         .addExpense(type, double.parse(cost), DateTime.now());
//
//     typeController.clear();
//     costController.clear();
//   }
//
//   // ✅ DELETE CONFIRMATION
//   void deleteExpense(int index) async {
//     final confirm = await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Delete Expense"),
//         content: const Text("Are you sure you want to delete this expense?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text("Delete"),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//
//     final snapshot = await FirebaseFirestore.instance
//         .collection("users")
//         .doc(user.uid)
//         .collection("expenses")
//         .get();
//
//     await snapshot.docs[index].reference.delete();
//
//     Provider.of<ExpenseProvider>(context, listen: false)
//         .deleteExpense(index);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ExpenseProvider>(context);
//     final expenses = provider.expenses;
//
//     double total = expenses.fold(
//         0, (sum, item) => sum + item.amount);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Add Expenses"),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//
//             // ✅ TOTAL EXPENSE CARD
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       "Total Expense",
//                       style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       "₹${total.toStringAsFixed(0)}",
//                       style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.red),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // ✅ FORM CARD
//             Card(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     TextField(
//                       controller: typeController,
//                       decoration: const InputDecoration(
//                         labelText: "Expense Type",
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: costController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly,
//                       ],
//                       decoration: const InputDecoration(
//                         labelText: "Cost",
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                     const SizedBox(height: 15),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: addExpense,
//                         child: const Text("Add Expense"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // ✅ EXPENSE LIST (Mobile Friendly)
//             Expanded(
//               child: ListView.builder(
//                 itemCount: expenses.length,
//                 itemBuilder: (context, index) {
//                   final expense = expenses[index];
//
//                   return Card(
//                     margin:
//                     const EdgeInsets.symmetric(vertical: 8),
//                     child: ListTile(
//                       title: Text(
//                         expense.title,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold),
//                       ),
//                       subtitle: Text(
//                           "${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}"),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(
//                             "₹${expense.amount.toStringAsFixed(0)}",
//                             style: const TextStyle(
//                                 fontWeight: FontWeight.bold),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete,
//                                 color: Colors.red),
//                             onPressed: () =>
//                                 deleteExpense(index),
//                           ),
//                         ],
//                       ),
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
//
//
//
//







// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'expense_provider.dart';
//
// class AddExpensePage extends StatefulWidget {
//   const AddExpensePage({super.key});
//
//   @override
//   State<AddExpensePage> createState() => _AddExpensePageState();
// }
//
// class _AddExpensePageState extends State<AddExpensePage> {
//   final TextEditingController typeController = TextEditingController();
//   final TextEditingController costController = TextEditingController();
//
//   void addExpense() {
//     final type = typeController.text.trim();
//     final cost = costController.text.trim();
//
//     if (type.isEmpty || cost.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     Provider.of<ExpenseProvider>(context, listen: false).addExpense(
//       type,
//       double.parse(cost),
//       DateTime.now(),
//     );
//
//     typeController.clear();
//     costController.clear();
//   }
//
//   void editExpense(int index, String oldTitle, double oldAmount) {
//     final editTypeController = TextEditingController(text: oldTitle);
//     final editCostController =
//     TextEditingController(text: oldAmount.toStringAsFixed(0));
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text("Edit Expense"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: editTypeController,
//                 decoration: const InputDecoration(
//                   labelText: "Expense Type",
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: editCostController,
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                 ],
//                 decoration: const InputDecoration(
//                   labelText: "Cost",
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Provider.of<ExpenseProvider>(context, listen: false)
//                     .updateExpense(
//                   index,
//                   editTypeController.text.trim(),
//                   double.parse(editCostController.text.trim()),
//                 );
//
//                 Navigator.pop(context);
//               },
//               child: const Text("Update"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ExpenseProvider>(context);
//     final expenses = provider.expenses;
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("Add Expenses")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//
//             // FORM
//             Card(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     TextField(
//                       controller: typeController,
//                       decoration: const InputDecoration(
//                         labelText: "Expense Type",
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextField(
//                       controller: costController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly,
//                       ],
//                       decoration: const InputDecoration(
//                         labelText: "Cost",
//                       ),
//                     ),
//                     const SizedBox(height: 15),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: addExpense,
//                         child: const Text("Add Expense"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // TABLE
//             Expanded(
//               child: SingleChildScrollView(
//                 child: DataTable(
//                   columns: const [
//                     DataColumn(label: Text("Date")),
//                     DataColumn(label: Text("Type")),
//                     DataColumn(label: Text("Cost")),
//                     DataColumn(label: Text("Actions")),
//                   ],
//                   rows: List.generate(expenses.length, (index) {
//                     final expense = expenses[index];
//
//                     return DataRow(cells: [
//                       DataCell(Text(
//                         "${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}",
//                       )),
//                       DataCell(Text(expense.title)),
//                       DataCell(Text("₹${expense.amount.toStringAsFixed(0)}")),
//                       DataCell(
//                         Row(
//                           children: [
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.edit,
//                                 size: 18,
//                                 color: Colors.blue,
//                               ),
//                               onPressed: () {
//                                 editExpense(
//                                   index,
//                                   expense.title,
//                                   expense.amount,
//                                 );
//                               },
//                             ),
//                             IconButton(
//                               icon: const Icon(
//                                 Icons.delete,
//                                 size: 18,
//                                 color: Colors.red,
//                               ),
//                               onPressed: () =>
//                                   provider.deleteExpense(index),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ]);
//                   }),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
