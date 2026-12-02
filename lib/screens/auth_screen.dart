import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/auth_controller.dart';
import '../models/auth_models.dart';
import '../services/auth_service.dart';
import '../services/media_service.dart';
import '../theme.dart';
import '../widgets/shared.dart';
import '../widgets/verification_document_picker.dart';
import 'email_verification_screen.dart';
import 'marketplace_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.login = false,
    this.authService = const UnconnectedAuthService(),
    this.mediaService,
  });
  final bool login;
  final AuthService authService;
  final MediaService? mediaService;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _controller = AuthController(service: widget.authService);
  XFile? _document;
  String? _documentError;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _form.currentState!.validate();
    if (!widget.login && _document == null) {
      setState(() => _documentError = 'Add your UST ID or RegForm image.');
      if (valid) return;
    }
    if (!valid) return;
    FocusScope.of(context).unfocus();
    await _controller.submit(
      registration: !widget.login,
      email: _email.text.trim(),
      password: _password.text,
      username: _username.text,
      verificationPath: _document?.path ?? '',
    );
    _password.clear();
    if (mounted && _controller.authenticated) {
      final currentUser = FirebaseAuth.instance.currentUser;
      final isVerifiedEmail = currentUser?.emailVerified ?? false;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => isVerifiedEmail
              ? const MarketplaceScreen()
              : EmailVerificationScreen(
                  email: _email.text.trim().toLowerCase(),
                ),
        ),
        (_) => false,
      );
    }
  }

  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        authService: widget.authService,
        initialEmail: _email.text.trim(),
      ),
    );
    if (!mounted || email == null) return;
    showNotice(
      context,
      'If an account exists for $email, a password reset link was sent. Check your UST Gmail inbox and spam folder.',
    );
  }

  void _switch() {
    _password.clear();
    if (widget.login) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AuthScreen(
            login: true,
            authService: widget.authService,
            mediaService: widget.mediaService,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: PageBody(
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Brand(),
                  const SizedBox(height: 28),
                  const Text(
                    'PASS IT ON. KEEP IT THOMASIAN.',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.login
                        ? 'Welcome back.\nYour circle awaits.'
                        : 'Your next fit.\nOur campus circle.',
                    style: const TextStyle(
                      fontSize: 32,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.login
                        ? 'Find your next fit and pick up where you left off.'
                        : 'Buy, sell, and give your PATHFIT uniform\na second semester.',
                    style: const TextStyle(color: muted, fontSize: 14),
                  ),
                  const SizedBox(height: 26),
                  if (!widget.login)
                    Field(
                      'Username',
                      child: TextFormField(
                        key: const Key('username'),
                        controller: _username,
                        validator: AuthValidators.username,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newUsername],
                        decoration: const InputDecoration(
                          hintText: 'Choose your username',
                        ),
                      ),
                    ),
                  Field(
                    'UST Email',
                    child: TextFormField(
                      key: const Key('email'),
                      controller: _email,
                      validator: AuthValidators.email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        hintText: 'firstname.lastname.college@ust.edu.ph',
                      ),
                    ),
                  ),
                  Field(
                    'Password',
                    child: TextFormField(
                      key: const Key('password'),
                      controller: _password,
                      obscureText: !_controller.passwordVisible,
                      enableSuggestions: false,
                      autocorrect: false,
                      validator: (v) => AuthValidators.password(
                        v,
                        registration: !widget.login,
                      ),
                      autofillHints: [
                        widget.login
                            ? AutofillHints.password
                            : AutofillHints.newPassword,
                      ],
                      onFieldSubmitted: (_) =>
                          _controller.loading ? null : _submit(),
                      decoration: InputDecoration(
                        hintText: widget.login
                            ? 'Enter your password'
                            : 'Create a password',
                        helperText: widget.login
                            ? null
                            : 'At least 8 characters',
                        suffixIcon: IconButton(
                          tooltip: _controller.passwordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: _controller.togglePassword,
                          icon: _controller.passwordVisible
                              ? const Icon(
                                  Icons.visibility_off_outlined,
                                  size: 20,
                                  color: muted,
                                )
                              : const DesignIcon('5eefc.svg', size: 20),
                        ),
                      ),
                    ),
                  ),
                  if (widget.login)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const Key('forgot-password'),
                        onPressed: _controller.loading ? null : _forgotPassword,
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  if (!widget.login) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Verify your Thomasian connection',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add a clear photo of your UST ID or RegForm.',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 16),
                    VerificationDocumentPicker(
                      document: _document,
                      mediaService: widget.mediaService,
                      error: _documentError,
                      enabled: !_controller.loading,
                      onChanged: (document) => setState(() {
                        _document = document;
                        _documentError = null;
                      }),
                    ),
                    const SizedBox(height: 22),
                  ],
                  if (_controller.error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _controller.error!,
                        key: const Key('auth-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  PrimaryButton(
                    widget.login ? 'Log in' : 'Create my account',
                    trailing: widget.login
                        ? null
                        : const DesignIcon('65392.svg', size: 20),
                    loading: _controller.loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _controller.loading ? null : _switch,
                      child: Text(
                        widget.login
                            ? 'Don’t have an account? Sign up'
                            : 'Already in the circle? Log in',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      key: const Key('explore-preview'),
                      onPressed: _controller.loading
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MarketplaceScreen(),
                              ),
                            ),
                      child: const Text(
                        'Explore marketplace preview',
                        style: TextStyle(fontSize: 12, color: muted),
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

/// Asks for the UST email and sends Firebase's password-reset link.
/// Pops with the email on success.
class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.authService,
    required this.initialEmail,
  });

  final AuthService authService;
  final String initialEmail;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final _email = TextEditingController(text: widget.initialEmail);
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final email = _email.text.trim().toLowerCase();
    final invalid = AuthValidators.email(email);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.authService.sendPasswordReset(email);
      if (mounted) Navigator.of(context).pop(email);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on AuthUnavailable catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not send the reset link. Try again.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reset your password'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter your UST email and we will send you a link to set a new password.',
          style: TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('reset-email'),
          controller: _email,
          enabled: !_sending,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            labelText: 'UST email',
            errorText: _error,
            errorMaxLines: 3,
          ),
          onSubmitted: (_) => _send(),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: _sending ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      TextButton(
        key: const Key('send-reset-link'),
        onPressed: _sending ? null : _send,
        child: Text(_sending ? 'Sending…' : 'Send link'),
      ),
    ],
  );
}
