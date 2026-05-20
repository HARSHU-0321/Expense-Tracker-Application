import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home.dart';
import 'contact.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // ✅ Updated Logout with Confirmation Dialog
  void logout(BuildContext context) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Cancel
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), // Confirm
            child: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    // ❌ If cancelled
    if (confirm != true) return;

    // ✅ If confirmed
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomePage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("User data not found"));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                const SizedBox(height: 20),

                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),

                const SizedBox(height: 20),

                Text(
                  userData['name'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  user!.email ?? "",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 30),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text("Settings"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                  ),
                ),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text("Help & Support"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ContactPage()),
                      );
                    },
                  ),
                ),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text("Logout"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => logout(context), // ✅ Uses confirmation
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
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'home.dart';
// import 'contact.dart';
//
// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});
//
//   void logout(BuildContext context) async {
//     await FirebaseAuth.instance.signOut();
//
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) =>HomePage()),
//           (route) => false,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Profile"),
//       ),
//
//       body: FutureBuilder<DocumentSnapshot>(
//         future: FirebaseFirestore.instance
//             .collection('users')
//             .doc(user!.uid)
//             .get(),
//
//         builder: (context, snapshot) {
//
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(child: Text("User data not found"));
//           }
//
//           var userData = snapshot.data!.data() as Map<String, dynamic>;
//
//           return Padding(
//             padding: const EdgeInsets.all(20),
//
//             child: Column(
//               children: [
//
//                 const SizedBox(height: 20),
//
//                 const CircleAvatar(
//                   radius: 50,
//                   backgroundColor: Colors.blue,
//                   child: Icon(Icons.person, size: 60, color: Colors.white),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 Text(
//                   userData['name'],
//                   style: const TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//
//                 const SizedBox(height: 5),
//
//                 Text(
//                   user!.email ?? "",
//                   style: const TextStyle(
//                     color: Colors.grey,
//                     fontSize: 16,
//                   ),
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.settings),
//                     title: const Text("Settings"),
//                     trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                     onTap: () {},
//                   ),
//                 ),
//
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.help),
//                     title: const Text("Help & Support"),
//                     trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                     onTap: () {
//                       Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => ContactPage()),
//                       );
//
//                     },
//                   ),
//                 ),
//
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.logout, color: Colors.red),
//                     title: const Text("Logout"),
//                     trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                     onTap: () => logout(context),
//                   ),
//                 ),
//
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
//
// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Profile"),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//
//             // Profile Avatar
//             const CircleAvatar(
//               radius: 50,
//               backgroundColor: Colors.blue,
//               child: Icon(Icons.person, size: 60, color: Colors.white),
//             ),
//
//             const SizedBox(height: 20),
//
//             const Text(
//               "Harshitha",
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//
//             const SizedBox(height: 5),
//
//             const Text(
//               "harshitha@email.com",
//               style: TextStyle(color: Colors.grey),
//             ),
//
//             const SizedBox(height: 30),
//
//             // Options
//             Card(
//               child: ListTile(
//                 leading: const Icon(Icons.settings),
//                 title: const Text("Settings"),
//                 trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                 onTap: () {},
//               ),
//             ),
//
//             Card(
//               child: ListTile(
//                 leading: const Icon(Icons.help),
//                 title: const Text("Help & Support"),
//                 trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                 onTap: () {},
//               ),
//             ),
//
//             Card(
//               child: ListTile(
//                 leading: const Icon(Icons.logout, color: Colors.red),
//                 title: const Text("Logout"),
//                 trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                 onTap: () {},
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }