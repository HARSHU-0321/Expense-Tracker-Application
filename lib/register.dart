//'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''no email validation(with firestore
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ✅ Gmail validation
  bool isValidGmail(String email) {
    final gmailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');
    return gmailRegex.hasMatch(email.trim());
  }

  // ✅ Name validation (ONLY CAPITAL LETTERS)
  bool isValidName(String name) {
    final nameRegex = RegExp(r'^[A-Z ]+$'); // only capitals + space
    return nameRegex.hasMatch(name.trim());
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget buildTextField({
    required String label,
    required IconData icon,
    bool isPassword = false,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        textCapitalization: label == "Name"
            ? TextCapitalization.characters
            : TextCapitalization.none, // auto uppercase for name
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Future<void> registerUser(BuildContext context) async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // ✅ Empty check
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Name validation
    if (!isValidName(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Name must contain only CAPITAL letters"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Gmail validation
    if (!isValidGmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter a valid Gmail address"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .set({
          "name": name,
          "email": email,
          "createdAt": Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Registration successful!"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = "Registration failed";

      if (e.code == 'email-already-in-use') {
        message = "Email already registered";
      } else if (e.code == 'weak-password') {
        message = "Password must be at least 6 characters";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal, Colors.teal.shade200],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Register to start tracking expenses",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      buildTextField(
                        label: "Name",
                        icon: Icons.person,
                        controller: nameController,
                      ),
                      buildTextField(
                        label: "Email",
                        icon: Icons.email,
                        controller: emailController,
                      ),
                      buildTextField(
                        label: "Password",
                        icon: Icons.lock,
                        isPassword: true,
                        controller: passwordController,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => registerUser(context),
                          child: const Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Back to Home"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'main_page.dart';
//
// class RegisterPage extends StatefulWidget {
//   const RegisterPage({super.key});
//
//   @override
//   State<RegisterPage> createState() => _RegisterPageState();
// }
//
// class _RegisterPageState extends State<RegisterPage> {
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   // Gmail validation
//   bool isValidGmail(String email) {
//     final gmailRegex =
//     RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');
//     return gmailRegex.hasMatch(email.trim());
//   }
//
//   @override
//   void dispose() {
//     nameController.dispose();
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }
//
//   Widget buildTextField({
//     required String label,
//     required IconData icon,
//     bool isPassword = false,
//     required TextEditingController controller,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: TextField(
//         controller: controller,
//         obscureText: isPassword,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> registerUser(BuildContext context) async {
//     final name = nameController.text.trim();
//     final email = emailController.text.trim();
//     final password = passwordController.text.trim();
//
//     if (name.isEmpty || email.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (!isValidGmail(email)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Enter a valid Gmail address"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     try {
//       UserCredential userCredential =
//       await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       User? user = userCredential.user;
//
//       if (user != null) {
//         await FirebaseFirestore.instance
//             .collection("users")
//             .doc(user.uid)
//             .set({
//           "name": name,
//           "email": email,
//           "createdAt": Timestamp.now(),
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Registration successful!"),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const MainPage()),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       String message = "Registration failed";
//
//       if (e.code == 'email-already-in-use') {
//         message = "Email already registered";
//       } else if (e.code == 'weak-password') {
//         message = "Password must be at least 6 characters";
//       } else if (e.code == 'invalid-email') {
//         message = "Invalid email address";
//       }
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Something went wrong"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.teal, Colors.teal.shade200],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               const SizedBox(height: 40),
//               const Text(
//                 "Create Account",
//                 style: TextStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 "Register to start tracking expenses",
//                 style: TextStyle(color: Colors.white70),
//               ),
//               const SizedBox(height: 30),
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Column(
//                     children: [
//                       buildTextField(
//                         label: "Name",
//                         icon: Icons.person,
//                         controller: nameController,
//                       ),
//                       buildTextField(
//                         label: "Email",
//                         icon: Icons.email,
//                         controller: emailController,
//                       ),
//                       buildTextField(
//                         label: "Password",
//                         icon: Icons.lock,
//                         isPassword: true,
//                         controller: passwordController,
//                       ),
//                       const SizedBox(height: 20),
//                       SizedBox(
//                         width: double.infinity,
//                         height: 50,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.teal,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(14),
//                             ),
//                           ),
//                           onPressed: () => registerUser(context),
//                           child: const Text(
//                             "Register",
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text("Back to Home"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// //no firebase
//
//
// import 'package:flutter/material.dart';
// import 'main_page.dart';
//
// class RegisterPage extends StatelessWidget {
//   RegisterPage({super.key});
//
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   // Gmail validation
//   bool isValidGmail(String email) {
//     final gmailRegex = RegExp(r'^[a-zA-Z0-9._]+@gmail\.com$');
//     return gmailRegex.hasMatch(email.trim());
//   }
//
//   Widget buildTextField({
//     required String label,
//     required IconData icon,
//     bool isPassword = false,
//     required TextEditingController controller,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: TextField(
//         controller: controller,
//         obscureText: isPassword,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ✅ LOCAL Register Logic (NO Firebase)
//   void registerUser(BuildContext context) {
//     final name = nameController.text.trim();
//     final email = emailController.text.trim();
//     final password = passwordController.text.trim();
//
//     if (name.isEmpty || email.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (!isValidGmail(email)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Enter a valid Gmail address"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     // ✅ Navigate directly to Main Page
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (_) => const MainPage()),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.teal, Colors.teal.shade200],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               const SizedBox(height: 40),
//
//               const Text(
//                 "Create Account",
//                 style: TextStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//
//               const SizedBox(height: 6),
//
//               const Text(
//                 "Register to start tracking expenses",
//                 style: TextStyle(color: Colors.white70),
//               ),
//
//               const SizedBox(height: 30),
//
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Column(
//                     children: [
//                       buildTextField(
//                         label: "Name",
//                         icon: Icons.person,
//                         controller: nameController,
//                       ),
//                       buildTextField(
//                         label: "Email",
//                         icon: Icons.email,
//                         controller: emailController,
//                       ),
//                       buildTextField(
//                         label: "Password",
//                         icon: Icons.lock,
//                         isPassword: true,
//                         controller: passwordController,
//                       ),
//
//                       const SizedBox(height: 20),
//
//                       SizedBox(
//                         width: double.infinity,
//                         height: 50,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.teal,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(14),
//                             ),
//                           ),
//                           onPressed: () => registerUser(context),
//                           child: const Text(
//                             "Register",
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       const SizedBox(height: 20),
//
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text("Back to Home"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//  }
//


//............................................................main code idhe if error occur,if we want email verification.


// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'main_page.dart';
//
// class RegisterPage extends StatelessWidget {
//   RegisterPage({super.key});
//
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   // Gmail validation
//   bool isValidGmail(String email) {
//     final gmailRegex = RegExp(r'^[a-zA-Z0-9._]+@gmail\.com$');
//     return gmailRegex.hasMatch(email.trim());
//   }
//
//   Widget buildTextField({
//     required String label,
//     required IconData icon,
//     bool isPassword = false,
//     required TextEditingController controller,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: TextField(
//         controller: controller,
//         obscureText: isPassword,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ✅ Firebase Register Logic Added
//   Future<void> registerUser(BuildContext context) async {
//     final name = nameController.text.trim();
//     final email = emailController.text.trim();
//     final password = passwordController.text.trim();
//
//     if (name.isEmpty || email.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (!isValidGmail(email)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Enter a valid Gmail address"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     try {
//       // 🔐 Create user in Firebase Authentication
//       UserCredential userCredential =
//       await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       User? user = userCredential.user;
//
//       if (user != null) {
//         // 📩 Send verification email
//         await user.sendEmailVerification();
//
//         // 🗄 Save user data in Firestore
//         await FirebaseFirestore.instance
//             .collection("users")
//             .doc(user.uid)
//             .set({
//           "name": name,
//           "email": email,
//           "createdAt": Timestamp.now(),
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//                 "Registration successful! Please verify your email."),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         // Navigate (unchanged as requested)
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const MainPage()),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       String message = "Registration failed";
//
//       if (e.code == 'email-already-in-use') {
//         message = "Email already registered";
//       } else if (e.code == 'weak-password') {
//         message = "Password must be at least 6 characters";
//       } else if (e.code == 'invalid-email') {
//         message = "Invalid email address";
//       }
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Something went wrong"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.teal, Colors.teal.shade200],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               const SizedBox(height: 40),
//               const Text(
//                 "Create Account",
//                 style: TextStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 "Register to start tracking expenses",
//                 style: TextStyle(color: Colors.white70),
//               ),
//               const SizedBox(height: 30),
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Column(
//                     children: [
//                       buildTextField(
//                         label: "Name",
//                         icon: Icons.person,
//                         controller: nameController,
//                       ),
//                       buildTextField(
//                         label: "Email",
//                         icon: Icons.email,
//                         controller: emailController,
//                       ),
//                       buildTextField(
//                         label: "Password",
//                         icon: Icons.lock,
//                         isPassword: true,
//                         controller: passwordController,
//                       ),
//                       const SizedBox(height: 20),
//                       SizedBox(
//                         width: double.infinity,
//                         height: 50,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.teal,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(14),
//                             ),
//                           ),
//                           onPressed: () => registerUser(context),
//                           child: const Text(
//                             "Register",
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text("Back to Home"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//}