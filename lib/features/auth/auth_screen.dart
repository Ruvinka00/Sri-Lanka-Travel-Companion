import 'package:flutter/material.dart';
import '../../data/trip_repository.dart';

const Color brandTeal = Color(0xFF087E72);
const Color deepNavy = Color(0xFF123047);

class AuthScreen extends StatefulWidget {
  final TripRepository repository; final VoidCallback onAuthenticated;
  const AuthScreen({super.key,required this.repository,required this.onAuthenticated});
  @override State<AuthScreen> createState()=>_AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  bool register=false, busy=false, obscure=true;
  final name=TextEditingController(),email=TextEditingController(),password=TextEditingController();
  final form=GlobalKey<FormState>();
  @override void dispose(){name.dispose();email.dispose();password.dispose();super.dispose();}
  Future<void> submit() async {
    if(!form.currentState!.validate())return; setState(()=>busy=true);
    try {
      if(register){await widget.repository.register(name.text,email.text,password.text);} else {
        final ok=await widget.repository.login(email.text,password.text);
        if(!ok){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Email or password is incorrect.')));setState(()=>busy=false);return;}
      }
      widget.onAuthenticated();
    } catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Unable to continue: $e')));}
    if(mounted)setState(()=>busy=false);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              brandTeal,
              deepNavy,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CircleAvatar(
                          radius: 34,
                          backgroundColor: Color(0xFFDDF1E7),
                          child: Icon(
                            Icons.travel_explore_rounded,
                            size: 38,
                            color: brandTeal,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          register
                              ? 'Create your account'
                              : 'Welcome back',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          register
                              ? 'Start planning your Sri Lankan adventures'
                              : 'Sign in to access your personal travel space',
                          textAlign: TextAlign.center,
                        ),
                        if (register) ...[
                          TextFormField(
                            controller: name,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) =>
                            v == null || v.trim().isEmpty
                                ? 'Enter your name'
                                : null,
                          ),
                        ],
                        TextFormField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) =>
                          v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null,
                        ),
                        TextFormField(
                          controller: password,
                          obscureText: obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() => obscure = !obscure);
                              },
                              icon: Icon(
                                obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          validator: (v) =>
                          v == null || v.length < 6
                              ? 'Password must be at least 6 characters'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: busy ? null : submit,
                            child: busy
                                ? const CircularProgressIndicator()
                                : Text(
                              register
                                  ? 'Create account'
                                  : 'Sign in',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() => register = !register),
                          child: Text(
                            register
                                ? 'Already have an account? Sign in'
                                : "New here? Create an account",
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Accounts can sign in through the API when online. '
                              'Local trip planning remains available when offline.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
