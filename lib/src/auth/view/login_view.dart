import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/auth/bloc/auth_bloc.dart';
import 'package:conceps/src/auth/bloc/auth_event.dart';
import 'package:conceps/src/auth/bloc/auth_state.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final AuthBloc _authBloc;
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _completePhoneNumber = '';
  bool _ageCertified = false;
  String? _phoneError;

  static const String _iconPhone = 'assets/images/auth/icon_phone.svg';

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(repository: AuthRepo());
    _phoneController.addListener(_updateCompletePhoneNumber);
  }

  void _updateCompletePhoneNumber() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    setState(() {
      _completePhoneNumber = digits.length == 10 ? '+91$digits' : '';
      _phoneError = null;
    });
  }

  String? _validatePhone(String? value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.isEmpty) return 'Enter your mobile number';
    if (digits.length != 10) return 'Mobile number must be 10 digits';
    if (!['6', '7', '8', '9'].contains(digits[0])) {
      return 'Enter a valid Indian mobile number';
    }
    return null;
  }

  @override
  void dispose() {
    _phoneController.removeListener(_updateCompletePhoneNumber);
    _authBloc.close();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.message,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                backgroundColor: ColorPalette.error,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            );
          } else if (state is OtpSentState) {
            context
                .pushNamed(
                  RouteNames.otp,
                  extra: {
                    'phone': state.phoneNumber,
                    'verificationId': state.verificationId,
                  },
                )
                .then((_) {
                  if (context.mounted) {
                    _authBloc.add(const AuthResetEvent());
                  }
                });
          } else if (state is AuthSuccess) {
            context.goNamed(RouteNames.dashboard);
          }
        },
        child: Scaffold(
          backgroundColor: ColorPalette.background,
          body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                              FadeInDown(
                                child: Center(
                                  child: SvgPicture.asset(
                                    _iconPhone,
                                    width: 110,
                                    height: 110,
                                    colorFilter: const ColorFilter.mode(
                                      ColorPalette.primary,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              FadeInUp(
                                delay: const Duration(milliseconds: 100),
                                child: Text(
                                  'Just Verify & Play',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: ColorPalette.textPrimary,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FadeInUp(
                                delay: const Duration(milliseconds: 150),
                                child: const Text(
                                  "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ColorPalette.textSecondary,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              FadeInUp(
                                delay: const Duration(milliseconds: 200),
                                child: _buildInputSection(),
                              ),
                              const SizedBox(height: 12),
                              FadeInUp(
                                delay: const Duration(milliseconds: 220),
                                child: const Text(
                                  'You will receive an OTP for Verification',
                                  style: TextStyle(
                                    color: ColorPalette.textTertiary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              FadeInUp(
                                delay: const Duration(milliseconds: 250),
                                child: _buildAgeCheckbox(),
                              ),
                              const SizedBox(height: 32),
                              FadeInUp(
                                delay: const Duration(milliseconds: 300),
                                child: _buildActionButton(),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildAgeCheckbox() {
    return InkWell(
      onTap: () => setState(() => _ageCertified = !_ageCertified),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _ageCertified,
                onChanged: (v) => setState(() => _ageCertified = v ?? false),
                activeColor: ColorPalette.primary,
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return ColorPalette.primary;
                  }
                  return Colors.transparent;
                }),
                side: BorderSide(
                  color: _ageCertified
                      ? ColorPalette.primary
                      : ColorPalette.textTertiary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'I certify that I am 18 years old',
                style: TextStyle(
                  color: ColorPalette.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    const inputBorder = Color(0xFFA0A0B0);
    const labelPanelBg = Color(0xFF202024);
    const hintGray = Color(0xFFBBBBBB);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
          height: 54,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: inputBorder, width: 1.5),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              textSelectionTheme: TextSelectionThemeData(
                cursorColor: ColorPalette.primary,
                selectionColor: ColorPalette.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 44,
                  child: Center(
                    child: const Text(
                      '+91 ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: ColorPalette.textPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: ColorPalette.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: '9874563210',
                      hintStyle: const TextStyle(
                        color: hintGray,
                        fontWeight: FontWeight.w400,
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(
                        left: 8,
                        right: 8,
                        top: 12,
                        bottom: 12,
                      ),
                      isDense: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 24,
          top: -10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: labelPanelBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Mobile Number',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: ColorPalette.textPrimary,
              ),
            ),
          ),
        ),
      ],
        ),
        if (_phoneError != null) ...[
          const SizedBox(height: 8),
          Text(
            _phoneError!,
            style: const TextStyle(
              color: ColorPalette.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: ColorPalette.accentGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorPalette.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    if (!_ageCertified) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please certify that you are 18 years old',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    final value = _phoneController.text;
                    final error = _validatePhone(value);
                    if (error != null) {
                      setState(() => _phoneError = error);
                      return;
                    }
                    setState(() => _phoneError = null);
                    if (_completePhoneNumber.isNotEmpty) {
                      _authBloc.add(SendOtpEvent(_completePhoneNumber));
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Register',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
          ),
        );
      },
    );
  }

}
