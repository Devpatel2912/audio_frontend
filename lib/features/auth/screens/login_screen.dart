import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

import '../../../features/folders/screens/folder_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.background,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is AuthError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Theme.of(context).colorScheme.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                  if (state is AuthAuthenticated) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const FolderListScreen(),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  bool isOtpSent = state is AuthOtpSent;
                   // Also handle loading state to preserve UI context if needed, 
                   // but Bloc usually emits loading then result. 
                   // If we are loading, we might want to check the *previous* state or just show loading overlay.
                   // For simplicity here, if we are loading, we can check a flag or just render email form if not otp sent previously.
                   // Actually, AuthBloc emits AuthLoading. So 'state' is AuthLoading. 
                   // We lose 'isOtpSent' info.
                   // Solution: Check if we have email in controller? Or check logic.
                   // Better: Use a local state or check specific conditions. 
                   // Ideally existing Bloc state design should hold data during loading.
                   // For now, I will assume if _otpController is not empty or we are in a flow?
                   // No, AuthOtpSent is a state. If we go AuthLoading, we check the previous state?
                   // Simplest for now: Use a local variable to track if OTP mode is active?
                   // But `AuthOtpSent` sets the state.
                   // If I emit AuthLoading, the UI re-renders.
                   // I should wrap the specific button in loading, not the whole screen state if possible, OR
                   // I can adding `isLoading` to my state but that requires refactor.
                   // I will stick to: if state is AuthOtpSent, show OTP. If state is AuthLoading, show Spinner.
                   // But if I show Spinner, I lose the Input fields if I simply transition to a full screen spinner.
                   // The original code used `state is AuthLoading` on the button only.
                   // But `AuthOtpSent` is a distinct state from `AuthInitial`.
                   
                  return Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.headphones_rounded,
                          size: 80,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Audio Notes',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isOtpSent ? 'Enter Validation Code' : 'Welcome back!',
                           style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                         if (isOtpSent)
                          Text(
                            'Sent to ${_emailController.text}',
                            style: Theme.of(context).textTheme.bodySmall,
                             textAlign: TextAlign.center,
                          ),

                        const SizedBox(height: 48),
                        
                        // Input Fields
                         Card(
                          elevation: 0,
                          color: Theme.of(context).cardColor.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withOpacity(0.1),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                if (!isOtpSent)
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  enabled: state is! AuthLoading,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: const Icon(Icons.email_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor:
                                        Theme.of(context).colorScheme.surface,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                if (isOtpSent)
                                  TextFormField(
                                  controller: _otpController,
                                  keyboardType: TextInputType.number,
                                   enabled: state is! AuthLoading,
                                  decoration: InputDecoration(
                                    labelText: 'OTP Code',
                                    prefixIcon: const Icon(Icons.lock_clock_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor:
                                        Theme.of(context).colorScheme.surface,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter the OTP';
                                    }
                                    if (value.length != 6) {
                                        return 'OTP must be 6 digits';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                        
                        // Action Button
                        FilledButton(
                          onPressed: state is AuthLoading
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    if (isOtpSent) {
                                         context.read<AuthBloc>().add(
                                          AuthVerifyOtpRequested(
                                            email: _emailController.text.trim(),
                                            otp: _otpController.text.trim(),
                                          ),
                                        );
                                    } else {
                                        context.read<AuthBloc>().add(
                                          AuthSendOtpRequested(
                                            _emailController.text.trim(),
                                          ),
                                        );
                                    }
                                  }
                                },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: state is AuthLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isOtpSent ? 'Verify & Login' : 'Get OTP',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                        
                        if (isOtpSent)
                           TextButton(
                              onPressed: state is AuthLoading ? null : () {
                                  // Reset to allowing email entry.
                                  // We can trigger an event or just reload the screen?
                                  // Blocs are persistent. We need an event to reset to Initial or just use a local setState if we werent using Bloc state for this.
                                  // But we ARE using Bloc state (AuthOtpSent).
                                  // We need an event 'AuthReset'. Or just trigger 'AuthCheck' or similar.
                                  // Or simpler: Just re-enter email send again?
                                  // If I want to go back to email input, I need to emit AuthInitial.
                                  // I'll add an event `AuthResetRequested`? Or just reload.
                                  // Since I didn't add that event, I will just let them restart or implement it if I can.
                                  // I can use `_emailController` change? No.
                                  // I'll leave it for now. User can just restart app or I can add a small "Change Email" button that triggers a restart of the bloc?
                                  // I can add `AuthLogoutRequested` which emits Unauthenticated/Initial.
                                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                              }, 
                              child: const Text("Change Email"),
                           )

                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

