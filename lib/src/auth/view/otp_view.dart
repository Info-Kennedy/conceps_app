import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/auth/bloc/auth_bloc.dart';
import 'package:conceps/src/auth/bloc/auth_event.dart';
import 'package:conceps/src/auth/bloc/auth_state.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class OtpView extends StatefulWidget {
  final String phoneNumber;
  final String verificationId;
  final String? name;

  const OtpView({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    this.name,
  });

  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  late final AuthBloc _authBloc;
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final List<bool> _filled = List.generate(6, (_) => false);
  bool _ageCertified = true;

  static const String _iconOtp = 'assets/images/auth/icon_otp.svg';
  static const Color _inputBorder = Color(0xFFA0A0B0);

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(repository: AuthRepo());
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) {
          setState(() {});
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_focusNodes[0]);
    });
  }

  @override
  void dispose() {
    _authBloc.close();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (value.length > 1) {
        _controllers[index].text = value.substring(0, 1);
      }
      setState(() => _filled[index] = true);
      HapticFeedback.lightImpact();

      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        _tryVerify();
      }
    } else {
      setState(() => _filled[index] = false);
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  void _tryVerify() {
    final otp = _controllers.map((e) => e.text).join();
    if (otp.length == 6) {
      String vid = widget.verificationId;
      if (_authBloc.state is OtpSentState) {
        vid = (_authBloc.state as OtpSentState).verificationId;
      }
      _authBloc.add(VerifyOtpEvent(vid, otp, name: widget.name));
    }
  }

  void _clearBoxes() {
    for (final c in _controllers) {
      c.clear();
    }
    for (int i = 0; i < 6; i++) {
      setState(() => _filled[i] = false);
    }
    _focusNodes[0].requestFocus();
  }

  Future<void> _onAuthSuccess(User user) async {
    final name = await FirestoreService().getUserName(user.uid);
    final hasName = name != null && name.isNotEmpty && name != 'Gamer';
    if (!mounted) return;
    if (hasName) {
      context.goNamed(RouteNames.dashboard);
    } else {
      context.pushNamed(RouteNames.authName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            _clearBoxes();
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Code resent successfully',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                backgroundColor: ColorPalette.primary,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            );
          } else if (state is AuthSuccess) {
            _onAuthSuccess(state.user);
          }
        },
        child: Scaffold(
          backgroundColor: ColorPalette.background,
          body: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FadeInDown(
                              child: Center(
                                child: SvgPicture.asset(
                                  _iconOtp,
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
                                'Enter your OTP',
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
                            const SizedBox(height: 28),
                            FadeInUp(
                              delay: const Duration(milliseconds: 200),
                              child: _buildOtpSection(),
                            ),
                            const SizedBox(height: 12),
                            FadeInUp(
                              delay: const Duration(milliseconds: 220),
                              child: const Text(
                                'Enter the 6 digit OTP you received in your phone',
                                textAlign: TextAlign.center,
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
                              child: _buildSubmitButton(),
                            ),
                            const SizedBox(height: 24),
                            FadeIn(
                              delay: const Duration(milliseconds: 350),
                              child: _buildResendFooter(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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

  Widget _buildOtpSection() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            6,
            (index) => _buildOtpBox(index, isLoading),
          ),
        );
      },
    );
  }

  Widget _buildOtpBox(int index, bool isLoading) {
    final isFilled = _filled[index];
    final isFocused = _focusNodes[index].hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused
              ? ColorPalette.primary
              : isFilled
                  ? ColorPalette.primary.withValues(alpha: 0.5)
                  : _inputBorder,
          width: isFocused ? 2.5 : 1.5,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          enabled: !isLoading,
          showCursor: false,
          cursorHeight: 0,
          cursorWidth: 0,
          enableInteractiveSelection: false,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isFocused || isFilled
                ? ColorPalette.primary
                : ColorPalette.textPrimary,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          decoration: const InputDecoration(
            counterText: '',
            filled: true,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          onChanged: (value) => _onOtpChanged(value, index),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return GestureDetector(
          onTap: isLoading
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
                  _tryVerify();
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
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
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Submit',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResendFooter() {
    return Center(
      child: Column(
        children: [
          TextButton.icon(
            onPressed: () {
              _clearBoxes();
              _authBloc.add(SendOtpEvent(widget.phoneNumber));
            },
            icon: const Icon(
              Icons.refresh_rounded,
              size: 16,
              color: ColorPalette.primary,
            ),
            label: const Text(
              'RESEND CODE',
              style: TextStyle(
                color: ColorPalette.primary,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
