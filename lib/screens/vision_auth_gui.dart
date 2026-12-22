import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

enum AuthPage { login, signup, forgotPassword, emailVerification }

class VisionAuthGUI extends StatefulWidget {
  const VisionAuthGUI({
    super.key,
    this.initialPage = AuthPage.login,
    this.emailController,
    this.passwordController,
    this.nameController,
    this.confirmController,
    this.onLogin,
    this.onGoogleLogin,
    this.onSignup,
    this.onResetPassword,
    this.onVerifyEmail,
    this.onResendEmail,
    this.onTermsTap,
    this.onPrivacyTap,
  });

  final AuthPage initialPage;
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final TextEditingController? nameController;
  final TextEditingController? confirmController;

  final VoidCallback? onLogin;
  final VoidCallback? onGoogleLogin;
  final ValueChanged<int>? onSignup;
  final VoidCallback? onResetPassword;
  final VoidCallback? onVerifyEmail;
  final VoidCallback? onResendEmail;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;

  @override
  State<VisionAuthGUI> createState() => _VisionAuthGUIState();
}

class _VisionAuthGUIState extends State<VisionAuthGUI> {
  late AuthPage page;

  bool showPassword = false;
  bool showConfirmPassword = false;
  bool acceptTerms = false;

  String selectedRole = 'Student';
  int? selectedClass;

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmController;

  bool _internalEmail = false;
  bool _internalPassword = false;
  bool _internalName = false;
  bool _internalConfirm = false;

  static const navy = Color(0xFF00264D);
  static const blue = Color(0xFF0074C8);
  static const gold = Color(0xFFFFCA08);
  static const red = Color(0xFFE60000);

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  bool get isLogin => page == AuthPage.login;
  bool get isSignup => page == AuthPage.signup;
  bool get isForgot => page == AuthPage.forgotPassword;
  bool get isVerify => page == AuthPage.emailVerification;

  Color get background =>
      isDark ? const Color(0xFF071B30) : const Color(0xFFE8EFF8);

  Color get glass => isDark ? const Color(0xFF142F48) : const Color(0xFFF8FBFF);

  Color get inputColor =>
      isDark ? const Color(0xFF10283E) : const Color(0xFFE8EFF8);

  Color get textColor => isDark ? const Color(0xFFF1F7FF) : navy;

  Color get muted => isDark ? const Color(0xFFA7C3DF) : const Color(0xFF647D99);

  Color get borderColor => isDark ? const Color(0xFF34536F) : Colors.white;

  Color get buttonColor => isDark ? const Color(0xFF245A89) : navy;

  Color get linkColor => isDark ? const Color(0xFF8EC5FF) : blue;

  @override
  void initState() {
    super.initState();
    page = widget.initialPage;

    if (widget.emailController != null) {
      emailController = widget.emailController!;
    } else {
      emailController = TextEditingController();
      _internalEmail = true;
    }

    if (widget.passwordController != null) {
      passwordController = widget.passwordController!;
    } else {
      passwordController = TextEditingController();
      _internalPassword = true;
    }

    if (widget.nameController != null) {
      nameController = widget.nameController!;
    } else {
      nameController = TextEditingController();
      _internalName = true;
    }

    if (widget.confirmController != null) {
      confirmController = widget.confirmController!;
    } else {
      confirmController = TextEditingController();
      _internalConfirm = true;
    }
  }

  @override
  void dispose() {
    if (_internalName) nameController.dispose();
    if (_internalEmail) emailController.dispose();
    if (_internalPassword) passwordController.dispose();
    if (_internalConfirm) confirmController.dispose();
    super.dispose();
  }

  void changePage(AuthPage newPage) {
    FocusScope.of(context).unfocus();

    setState(() {
      page = newPage;
      showPassword = false;
      showConfirmPassword = false;

      passwordController.clear();
      confirmController.clear();
    });
  }

  // ==========================================================
  // MAIN GUI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: true,

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    Color(0xFF071B30),
                    Color(0xFF102A43),
                    Color(0xFF071B30),
                  ]
                : const [
                    Color(0xFFE8EFF8),
                    Color(0xFFDDE9F7),
                    Color(0xFFF1F6FC),
                  ],
          ),
        ),

        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),

              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,

                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    buildHeader(),

                    const SizedBox(height: 10),

                    SizedBox(
                      height: 35,
                      child: CustomPaint(
                        painter: AuthWavePainter(isDark: isDark),
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (isLogin || isSignup) ...[
                      buildTabs(),
                      const SizedBox(height: 24),
                    ],

                    buildHeading(),

                    const SizedBox(height: 20),

                    if (isLogin) ...[
                      buildRoleSelector(),
                      const SizedBox(height: 16),
                    ],

                    buildGlassPanel(child: buildCurrentPage()),

                    const SizedBox(height: 20),

                    buildBottomLink(),

                    const SizedBox(height: 24),

                    buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCurrentPage() {
    switch (page) {
      case AuthPage.login:
        return buildLoginForm();

      case AuthPage.signup:
        return buildSignupForm();

      case AuthPage.forgotPassword:
        return buildForgotPasswordForm();

      case AuthPage.emailVerification:
        return buildEmailVerification();
    }
  }

  // ==========================================================
  // HEADER + ORIGINAL LOGO
  // ==========================================================

  Widget buildHeader() {
    return Row(
      children: [
        if (isForgot || isVerify) ...[
          IconButton(
            tooltip: 'Back',
            onPressed: () => changePage(AuthPage.login),
            icon: Icon(Icons.arrow_back_rounded, color: textColor),
          ),
          const SizedBox(width: 4),
        ],

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'VISION ',
                      style: TextStyle(color: textColor),
                    ),

                    TextSpan(
                      text: 'CLASS',
                      style: TextStyle(color: isDark ? gold : red),
                    ),
                  ],
                ),

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Learn • Grow • Succeed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  color: muted,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        Image.asset(
          'lib/logo.png',
          width: 65,
          height: 65,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.school_outlined, size: 50, color: textColor),
        ),
      ],
    );
  }

  // ==========================================================
  // LOGIN / SIGNUP TABS
  // ==========================================================

  Widget buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),

      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10283E) : const Color(0xFFD8E5F3),

        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          buildTab('Login', AuthPage.login),

          buildTab('Sign Up', AuthPage.signup),
        ],
      ),
    );
  }

  Widget buildTab(String label, AuthPage targetPage) {
    final selected = page == targetPage;

    return Expanded(
      child: GestureDetector(
        onTap: () => changePage(targetPage),

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 44,
          alignment: Alignment.center,

          decoration: BoxDecoration(
            color: selected ? glass : Colors.transparent,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: selected ? borderColor : Colors.transparent,
            ),
          ),

          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,

              color: selected ? textColor : muted,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // PAGE HEADING
  // ==========================================================

  Widget buildHeading() {
    String title;
    String subtitle;

    switch (page) {
      case AuthPage.login:
        title = 'Welcome back';
        subtitle = 'Login to continue your learning.';
        break;

      case AuthPage.signup:
        title = 'Create your account';
        subtitle = 'Start your academic journey with Vision Class.';
        break;

      case AuthPage.forgotPassword:
        title = 'Reset password';
        subtitle = 'Enter your registered email address.';
        break;

      case AuthPage.emailVerification:
        title = 'Verify your email';
        subtitle = 'Check your inbox for the verification link.';
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: textColor,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          subtitle,
          style: TextStyle(fontSize: 13, height: 1.5, color: muted),
        ),
      ],
    );
  }

  // ==========================================================
  // ROLE SELECTOR
  // ==========================================================

  Widget buildRoleSelector() {
    return Row(
      children: [
        buildRoleCard('Student', Icons.school_outlined),

        const SizedBox(width: 10),

        buildRoleCard('Teacher', Icons.co_present_outlined),
      ],
    );
  }

  Widget buildRoleCard(String role, IconData icon) {
    final selected = selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = role;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          constraints: const BoxConstraints(minHeight: 58),

          padding: const EdgeInsets.all(12),

          decoration: BoxDecoration(
            color: glass,
            borderRadius: BorderRadius.circular(15),

            border: Border.all(
              color: selected ? blue : borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),

          child: Row(
            children: [
              Icon(icon, size: 21, color: selected ? blue : muted),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  role,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,

                size: 17,
                color: selected ? blue : muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // LOGIN GUI
  // ==========================================================

  Widget buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        buildInput(
          label: 'Email Address',
          hint: 'Enter your email',
          icon: Icons.mail_outline_rounded,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 16),

        buildPasswordInput(),

        Align(
          alignment: Alignment.centerRight,

          child: TextButton(
            onPressed: () {
              changePage(AuthPage.forgotPassword);
            },

            child: Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: linkColor,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        buildPrimaryButton('Login', widget.onLogin),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(child: Divider(color: muted.withValues(alpha: 0.45))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('OR', style: TextStyle(color: muted, fontSize: 11)),
            ),
            Expanded(child: Divider(color: muted.withValues(alpha: 0.45))),
          ],
        ),

        const SizedBox(height: 14),

        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: widget.onGoogleLogin,
            icon: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDADCE0)),
              ),
              child: const Text(
                'G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            label: const Text('Continue with Google'),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // SIGNUP + REGISTRATION GUI
  // ==========================================================

  Widget buildSignupForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        buildInput(
          label: 'Full Name',
          hint: 'Enter your full name',
          icon: Icons.person_outline_rounded,
          controller: nameController,
          keyboardType: TextInputType.name,
          capitalization: TextCapitalization.words,
        ),

        const SizedBox(height: 15),

        buildInput(
          label: 'Email Address',
          hint: 'Enter your email',
          icon: Icons.mail_outline_rounded,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 15),

        buildPasswordInput(),

        const SizedBox(height: 15),

        buildInput(
          label: 'Confirm Password',
          hint: 'Confirm password',
          icon: Icons.verified_user_outlined,
          controller: confirmController,
          obscureText: !showConfirmPassword,
          isPassword: true,

          suffix: IconButton(
            tooltip: showConfirmPassword ? 'Hide password' : 'Show password',

            onPressed: () {
              setState(() {
                showConfirmPassword = !showConfirmPassword;
              });
            },

            icon: Icon(
              showConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,

              color: muted,
              size: 20,
            ),
          ),
        ),

        const SizedBox(height: 20),

        buildClassSelector(),

        const SizedBox(height: 17),

        buildBoardField(),

        const SizedBox(height: 12),

        buildTermsCheckbox(),

        const SizedBox(height: 12),

        buildPrimaryButton('Create Account', () {
          if (selectedClass == null) {
            showVisionMessage(
              context,
              const SnackBar(content: Text('Select Class 8, 9, or 10.')),
            );
            return;
          }
          if (!acceptTerms) {
            showVisionMessage(
              context,
              const SnackBar(
                content: Text('Accept the Terms and Privacy Policy.'),
              ),
            );
            return;
          }
          if (widget.onSignup != null) {
            widget.onSignup!(selectedClass!);
          } else {
            changePage(AuthPage.emailVerification);
          }
        }),
      ],
    );
  }

  // ==========================================================
  // FORGOT PASSWORD GUI
  // ==========================================================

  Widget buildForgotPasswordForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Center(child: buildGlassIcon(Icons.lock_reset_rounded)),

        const SizedBox(height: 20),

        Text(
          'Forgot your password?',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Enter your registered email address to '
          'request a password reset link.',

          textAlign: TextAlign.center,

          style: TextStyle(fontSize: 13, height: 1.6, color: muted),
        ),

        const SizedBox(height: 24),

        buildInput(
          label: 'Email Address',
          hint: 'Enter your registered email',
          icon: Icons.mail_outline_rounded,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 22),

        buildPrimaryButton('Send Reset Link', widget.onResetPassword),
      ],
    );
  }

  // ==========================================================
  // EMAIL VERIFICATION GUI
  // ==========================================================

  Widget buildEmailVerification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Center(child: buildGlassIcon(Icons.mark_email_read_outlined)),

        const SizedBox(height: 22),

        Text(
          'Verify your account',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Open the verification link in your email '
          'to activate your Vision Class account.',

          textAlign: TextAlign.center,

          style: TextStyle(fontSize: 13, height: 1.6, color: muted),
        ),

        if (emailController.text.isNotEmpty) ...[
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: inputColor,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              children: [
                Icon(Icons.mail_outline_rounded, color: muted, size: 20),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    emailController.text,

                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        buildPrimaryButton("I've Verified My Email", widget.onVerifyEmail),

        const SizedBox(height: 18),

        Text(
          "Didn't receive the email?",
          textAlign: TextAlign.center,

          style: TextStyle(fontSize: 12, color: muted),
        ),

        TextButton(
          onPressed: widget.onResendEmail,

          child: Text(
            'Resend Verification Email',

            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: linkColor,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // REUSABLE INPUT FIELD
  // ==========================================================

  Widget buildInput({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,

    TextInputType keyboardType = TextInputType.text,

    TextCapitalization capitalization = TextCapitalization.none,

    bool obscureText = false,
    bool isPassword = false,

    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        const SizedBox(height: 7),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: capitalization,
          obscureText: obscureText,
          autocorrect: !isPassword,
          enableSuggestions: !isPassword,

          style: TextStyle(fontSize: 14, color: textColor),

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: TextStyle(fontSize: 13, color: muted),

            filled: true,
            fillColor: inputColor,

            prefixIcon: Icon(icon, size: 21, color: muted),

            suffixIcon: suffix,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 17,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),

              borderSide: BorderSide(
                color: isDark ? borderColor : Colors.transparent,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),

              borderSide: const BorderSide(color: blue, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PASSWORD INPUT
  // ==========================================================

  Widget buildPasswordInput() {
    return buildInput(
      label: 'Password',
      hint: 'Enter password',
      icon: Icons.lock_outline_rounded,
      controller: passwordController,
      obscureText: !showPassword,
      isPassword: true,

      suffix: IconButton(
        tooltip: showPassword ? 'Hide password' : 'Show password',

        onPressed: () {
          setState(() {
            showPassword = !showPassword;
          });
        },

        icon: Icon(
          showPassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,

          color: muted,
          size: 20,
        ),
      ),
    );
  }

  // ==========================================================
  // CLASS SELECTOR
  // ==========================================================

  Widget buildClassSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          'Select your class',

          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            buildClassCard(8),
            const SizedBox(width: 9),
            buildClassCard(9),
            const SizedBox(width: 9),
            buildClassCard(10),
          ],
        ),
      ],
    );
  }

  Widget buildClassCard(int classNumber) {
    final selected = selectedClass == classNumber;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedClass = classNumber;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          padding: const EdgeInsets.symmetric(vertical: 13),

          decoration: BoxDecoration(
            color: selected ? buttonColor : inputColor,

            borderRadius: BorderRadius.circular(15),

            border: Border.all(color: selected ? blue : borderColor),
          ),

          child: Column(
            children: [
              Text(
                'CLASS',

                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,

                  color: selected ? const Color(0xFFD5E7F9) : muted,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '$classNumber',

                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,

                  color: selected ? Colors.white : textColor,
                ),
              ),

              const SizedBox(height: 5),

              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,

                size: 15,
                color: selected ? gold : muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // FIXED EDUCATION BOARD
  // ==========================================================

  Widget buildBoardField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          'Education Board',

          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        const SizedBox(height: 7),

        Container(
          height: 52,

          padding: const EdgeInsets.symmetric(horizontal: 14),

          decoration: BoxDecoration(
            color: inputColor,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Row(
            children: [
              Icon(Icons.school_outlined, size: 21, color: muted),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Bihar Board',

                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),

              Icon(Icons.lock_outline_rounded, size: 16, color: muted),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // TERMS & PRIVACY CHECKBOX
  // ==========================================================

  Widget buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Checkbox(
          value: acceptTerms,
          activeColor: blue,

          visualDensity: VisualDensity.compact,

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),

          onChanged: (value) {
            setState(() {
              acceptTerms = value ?? false;
            });
          },
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),

            child: Wrap(
              spacing: 4,
              runSpacing: 3,

              children: [
                Text(
                  'I agree to the',

                  style: TextStyle(fontSize: 12, color: muted),
                ),

                GestureDetector(
                  onTap: widget.onTermsTap,

                  child: Text(
                    'Terms',

                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: linkColor,
                    ),
                  ),
                ),

                Text('&', style: TextStyle(fontSize: 12, color: muted)),

                GestureDetector(
                  onTap: widget.onPrivacyTap,

                  child: Text(
                    'Privacy Policy.',

                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: linkColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PRIMARY BUTTON
  // ==========================================================

  Widget buildPrimaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 54,

      child: ElevatedButton(
        onPressed: onPressed,

        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: buttonColor.withValues(alpha: 0.65),
          disabledForegroundColor: Colors.white70,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(width: 10),

            const Icon(Icons.arrow_forward_rounded, size: 21, color: gold),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // GLASS ICON TILE
  // ==========================================================

  Widget buildGlassIcon(IconData icon) {
    return Container(
      width: 84,
      height: 84,

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: isDark
              ? const [Color(0xFF345D82), Color(0xFF1B3853)]
              : const [Color(0xFFFFFFFF), Color(0xFFB9D3F0)],
        ),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: borderColor),

        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Icon(icon, size: 40, color: textColor),
    );
  }

  // ==========================================================
  // CRYSTAL LIQUID GLASS PANEL
  // ==========================================================

  Widget buildGlassPanel({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.12)
                : const Color(0xFF7899BE).withValues(alpha: 0.10),

            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),

          child: Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: isDark
                    ? [
                        const Color(0xFF1C3953).withValues(alpha: 0.90),

                        const Color(0xFF142F48).withValues(alpha: 0.85),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.95),

                        const Color(0xFFF0F6FF).withValues(alpha: 0.88),
                      ],
              ),

              borderRadius: BorderRadius.circular(24),

              border: Border.all(color: borderColor),
            ),

            child: child,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // BOTTOM NAVIGATION LINKS
  // ==========================================================

  Widget buildBottomLink() {
    if (isForgot || isVerify) {
      return Center(
        child: TextButton.icon(
          onPressed: () => changePage(AuthPage.login),

          icon: Icon(Icons.arrow_back_rounded, size: 18, color: linkColor),

          label: Text(
            'Back to Login',

            style: TextStyle(fontWeight: FontWeight.w600, color: linkColor),
          ),
        ),
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,

      children: [
        Text(
          isLogin ? 'New to Vision Class?' : 'Already registered?',

          style: TextStyle(fontSize: 13, color: muted),
        ),

        TextButton(
          onPressed: () {
            changePage(isLogin ? AuthPage.signup : AuthPage.login);
          },

          child: Text(
            isLogin ? 'Sign Up' : 'Login',

            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: linkColor,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // FOOTER
  // ==========================================================

  Widget buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.verified_user_outlined, size: 15, color: muted),

            const SizedBox(width: 6),

            Text(
              'Secure Authentication',

              style: TextStyle(fontSize: 11, color: muted),
            ),
          ],
        ),

        const SizedBox(height: 7),

        Text(
          'Vision Class • Bihar Board',

          style: TextStyle(fontSize: 11, color: muted),
        ),
      ],
    );
  }
}

// ============================================================
// LIQUID GLASS WAVE PAINTER
// ============================================================

class AuthWavePainter extends CustomPainter {
  final bool isDark;

  AuthWavePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,

        colors: isDark
            ? const [Color(0xFF245A89), Color(0xFF142F48)]
            : const [Color(0xFFB5D4F0), Color(0xFFF8FBFF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final wave = Path()
      ..moveTo(0, h * 0.65)
      ..quadraticBezierTo(w * 0.25, -h * 0.35, w * 0.5, h * 0.55)
      ..quadraticBezierTo(w * 0.75, h * 1.1, w, h * 0.3)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(wave, paint);

    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final line = Path()
      ..moveTo(0, h * 0.8)
      ..quadraticBezierTo(w * 0.3, 0, w * 0.55, h * 0.7)
      ..quadraticBezierTo(w * 0.8, h, w, h * 0.5);

    canvas.drawPath(line, highlight);
  }

  @override
  bool shouldRepaint(covariant AuthWavePainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
