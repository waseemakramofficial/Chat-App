import 'package:flutter/material.dart';
import '../../Functions/validators.dart';
import '../../Services/ApiService.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool loading = false;

  ApiService apiSer = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 30),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Create your Account',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 30),

                        // Name field
                        _buildInputField(
                          controller: nameController,
                          hintText: "Name",
                          icon: Icons.person,
                          validator: validateName,
                        ),

                        const SizedBox(height: 20),

                        // Email field
                        _buildInputField(
                          controller: emailController,
                          hintText: "Email",
                          icon: Icons.email_outlined,
                          validator: validateEmail,
                        ),

                        const SizedBox(height: 20),

                        // Password field
                        _buildInputField(
                          controller: passwordController,
                          hintText: "Password",
                          icon: Icons.key_outlined,
                          obscureText: true,
                          validator: validatePass,
                        ),

                        const SizedBox(height: 20),

                        // Confirm Password field
                        _buildInputField(
                          controller: confirmPasswordController,
                          hintText: "Confirm Password",
                          icon: Icons.key_outlined,
                          obscureText: true,
                          validator: (value) =>
                              validateConfirmPass(passwordController.text, value),
                        ),

                        const SizedBox(height: 30),

                        ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              await submitUser(
                                context,
                                fullName: nameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF1E40AF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: loading? Center(
                            child: SizedBox(
                                height: 30,
                                width: 30,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeAlign:
                                  CircularProgressIndicator
                                      .strokeAlignCenter,
                                )),
                          ): Text(
                            'Sign up',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Text.rich(
                          TextSpan(
                            text: "Already have an account? ",
                            children: [
                              TextSpan(
                                text: 'Sign In',
                                style: TextStyle(
                                  color: Color(0xFF1E40AF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Reusable input field widget
  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscureText = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          cursorColor: Colors.black,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            icon: Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Icon(icon, color: const Color(0xFF1E40AF)),
            ),
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  // Submit function with dialog
  Future<void> submitUser(

      BuildContext context, {
        required String fullName,
        required String email,
        required String password,
      }) async {
    setState(() {
      loading = true;
    });
    print('Submitting user...');
    print('Name: $fullName');
    print('Email: $email');

    final result = await apiSer.signupUser(
      fullName: fullName,
      email: email,
      password: password,
    );

    if (result['success']) {
      print('Signup successful for ${result['data']['email']}');
    } else {
      print('Signup failed: ${result['message']}');
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(result['success'] ? 'Account Created' : 'Error',style: TextStyle(color: Color(0xFF1E40AF)),),
          content: Text(result['success']
              ? 'Account Created for ${result['data']['email']}'
              : result['message']),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK',style: TextStyle(color: Color(0xFF1E40AF)),),
            ),
          ],
        );
      },
    );
    setState(() {
      loading = false;
    });
  }
}
