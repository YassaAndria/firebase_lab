import 'package:firebase_project/data/services/auth_services.dart';
import 'package:firebase_project/screens/home_page.dart';
import 'package:firebase_project/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  AuthService authService = AuthService();

  String? token;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          /// Name
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'email',
                  decoration: const InputDecoration(labelText: 'email'),
                  validator: FormBuilderValidators.required(),
                ),

                const SizedBox(height: 10),

                FormBuilderTextField(
                  name: 'password',
                  decoration: const InputDecoration(labelText: 'password'),
                  validator: FormBuilderValidators.required(),
                  obscureText: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// Button
          MaterialButton(
            color: Theme.of(context).colorScheme.secondary,
            onPressed: () async {
              if (_formKey.currentState?.saveAndValidate() ?? false) {
                final email = _formKey.currentState?.value['email'];
                final password = _formKey.currentState?.value['password'];

                try {
                  await authService.signIn(email, password);
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Login'),
          ),

          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.login, color: Colors.red),
            label: const Text('Sign in with Google'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () async {
              try {
                final userCredential = await authService.signInWithGoogle();
                if (userCredential != null && mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomePage()),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Google Sign-In Failed: $e')),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 20),
          
          const Text("Don't have an account ? "),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (BuildContext context) =>
                      const RegisterPage(title: 'RegisterPage'),
                ),
              );
            },
            child: const Text("Register Now", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
