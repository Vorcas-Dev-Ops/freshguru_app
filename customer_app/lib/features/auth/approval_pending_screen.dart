import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/registration_stepper.dart';
import '../../providers/registration_provider.dart';
import '../../providers/auth_provider.dart';

class ApprovalPendingScreen extends ConsumerStatefulWidget {
  const ApprovalPendingScreen({super.key});

  @override
  ConsumerState<ApprovalPendingScreen> createState() => _ApprovalPendingScreenState();
}

class _ApprovalPendingScreenState extends ConsumerState<ApprovalPendingScreen> with WidgetsBindingObserver {
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Submit registration data when reaching this screen
    Future.microtask(() => ref.read(registrationProvider.notifier).submitRegistration());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatus();
    }
  }

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);
    await ref.read(authProvider.notifier).checkAuth();
    if (mounted) {
      setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final registrationState = ref.watch(registrationProvider);

    // If approval happens in the background/polling, navigate to home automatically
    ref.listen(authProvider, (previous, next) {
      if (next.customer?.isApproved == true) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: RegistrationStepper(currentStep: 4),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _checkStatus,
                color: const Color(0xFF158026),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      SizedBox(
                        height: 300,
                        width: double.infinity,
                        child: Image.asset(
                          'assets/images/approval_pending.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.hourglass_empty, size: 120, color: Color(0xFF158026)),
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (registrationState.isSubmitting || _isChecking)
                        Column(
                          children: [
                            const CircularProgressIndicator(color: Color(0xFF158026)),
                            const SizedBox(height: 16),
                            Text(_isChecking ? 'Checking status...' : 'Finalizing registration...', style: const TextStyle(color: Colors.black54)),
                          ],
                        )
                      else ...[
                        const Text(
                          'Approval Pending',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Once approved, you'll receive a notification and can start using your account.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (registrationState.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Error: ${registrationState.error}',
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: (registrationState.isSubmitting || _isChecking) ? null : () {
                        _checkStatus();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF158026),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Check Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Verification usually takes a few hours.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black38,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
