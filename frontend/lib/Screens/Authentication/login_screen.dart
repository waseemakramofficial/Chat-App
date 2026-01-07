import 'package:chat_app/Functions/validators.dart';
import 'package:chat_app/Screens/Authentication/signup_screen.dart';
import 'package:chat_app/Screens/Main%20Screens/Main_Screen.dart';
import 'package:flutter/material.dart';

import '../../Services/ApiService.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  bool passIcon = false;
  ApiService apiSer = ApiService();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(

        child: Form(
          key: formKey,
          child: SizedBox(
            height: MediaQuery
                .of(context)
                .size
                .height,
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
                        'Login to your Account',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 30),
                      Container(
          
                        decoration: BoxDecoration(
          
                          borderRadius: const BorderRadius.all(
                              Radius.circular(10)),
                          border: Border.all(color: Colors.black
                              , width: 1),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            cursorColor: Colors.black,
                            style: TextStyle(color: Colors.black),
          
                            controller: emailController,
                            validator: validateEmail,
                            decoration: const InputDecoration(
          
                                fillColor: Colors.black,
                                icon: Padding(
                                  padding: EdgeInsets.only(left: 10.0),
                                  child: Icon(
                                    Icons.email_outlined,
                                    color: Color(0xFF1E40AF),
                                  ),
                                ),
                                border: InputBorder.none,
                                hintText: "Email",
                                hintStyle: TextStyle(color: Colors.grey)
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20,),
                      Container(
          
                        decoration: BoxDecoration(
          
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            validator: validatePass,
                            controller: passwordController,
                            obscureText: passIcon,
                            cursorColor: Colors.black,
                            decoration: InputDecoration(
                                fillColor: Colors.black,
                                icon: Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Icon(
                                    Icons.key_outlined,
                                    color: Color(0xFF1E40AF),
                                  ),
                                ),
                                suffixIcon: GestureDetector(onTap: () {
                                  setState(() {
                                    passIcon = !passIcon;
                                  });
                                },
                                    child: passIcon ? Icon(
                                      Icons.visibility_outlined,
                                      color: Color(0xFF1E40AF),)
                                        : Icon(Icons.visibility_off_outlined,
                                      color: Color(0xFF1E40AF),)),
                                border: InputBorder.none,
                                hintText: "Password",
                                hintStyle: TextStyle(color: Colors.grey)),
                          ),
                        ),
                      ),
          
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            loginUser( email: emailController.text.trim(),
                                password: passwordController.text);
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
                        ):  Text('Sign in',
                          style: TextStyle(fontSize: 16, color: Colors.white),),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (
                            context) => const SignUpScreen()));
                      },
                      child: const Text.rich(
                        TextSpan(
                          text: "Don’t have an account? ",
                          children: [
                            TextSpan(
                              text: 'Sign up',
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
    );
  }

  Future<void> loginUser( {
    required String email,
    required String password,
  }) async {
    setState(() {
      loading = true;
    });
    print('Attempting login...');
    print('Email: $email');

    final result = await apiSer.loginUser(
      email: email,
      password: password,
    );

    if (result['success']) {
      print('Login successful for ${result['data']['email']}');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const MainScreen(),
        ),
      );
    } else {

      print('Login failed: ${result['message']}');


      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(
            'Error',
            style: TextStyle(color: Color(0xFF1E40AF)),
          ),
          content: Text(result['message']),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      setState(() {
        loading = false;
      });
    }
  }

}