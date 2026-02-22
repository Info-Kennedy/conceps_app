import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/auth/bloc/auth_bloc.dart';
import 'package:conceps/src/auth/bloc/auth_event.dart';
import 'package:conceps/src/auth/bloc/auth_state.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(repository: AuthRepo());
    for (var node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_focusNodes[0]);
    });
  }

  @override
  void dispose() {
    _authBloc.close();
    for (final c in _controllers) c.dispose();
    for (final n in _focusNodes) n.dispose();
    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (value.length > 1) {
        // Handle case where multiple characters might be entered (e.g. paste)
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
      // value is empty (backspace)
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
    for (final c in _controllers) c.clear();
    for (int i = 0; i < 6; i++) {
      setState(() => _filled[i] = false);
    }
    _focusNodes[0].requestFocus();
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
                    const SizedBox(width: 10),
                    const Text(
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
            context.goNamed(RouteNames.dashboard);
          }
        },
        child: Scaffold(
          backgroundColor: ColorPalette.background,
          body: Stack(
            children: [
              ColorPalette.buildLuxGlow(
                Alignment.bottomLeft,
                ColorPalette.primaryGlow,
                size: 500,
              ),
              ColorPalette.buildLuxGlow(
                Alignment.topRight,
                ColorPalette.accentGlow,
                size: 300,
              ),
              SafeArea(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FadeInDown(child: _buildHeader()),
                            const SizedBox(height: 56),
                            FadeInUp(
                              delay: const Duration(milliseconds: 150),
                              child: _buildOtpGrid(),
                            ),
                            const SizedBox(height: 24),
                            FadeInUp(
                              delay: const Duration(milliseconds: 200),
                              child: _buildPhoneDisplay(),
                            ),
                            const SizedBox(height: 48),
                            FadeInUp(
                              delay: const Duration(milliseconds: 300),
                              child: _buildVerifyButton(),
                            ),
                            const SizedBox(height: 32),
                            FadeIn(
                              delay: const Duration(milliseconds: 450),
                              child: _buildFooter(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: ColorPalette.accentGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: ColorPalette.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.verified_user_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VERIFY',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: ColorPalette.primary,
                    fontSize: 11,
                    letterSpacing: 3,
                  ),
                ),
                const Text(
                  'Access Code',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: ColorPalette.textPrimary,
                    fontSize: 28,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'We\'ve sent a 6-digit code to verify your identity. It expires in 5 minutes.',
          style: TextStyle(
            color: ColorPalette.textSecondary,
            fontSize: 15,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildOtpGrid() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceEvenly, // Changed for fixed spacing
          children: List.generate(6, (index) => _buildOtpBox(index, isLoading)),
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
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFocused
              ? ColorPalette.primary
              : isFilled
              ? ColorPalette.primary.withValues(alpha: 0.4)
              : ColorPalette.black(0.08),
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
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: isFocused || isFilled
                ? ColorPalette.primary
                : ColorPalette.textPrimary,
          ),
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          onChanged: (value) => _onOtpChanged(value, index),
        ),
      ),
    );
  }

  Widget _buildPhoneDisplay() {
    String phone = widget.phoneNumber;
    String maskedPhone = phone;

    try {
      if (phone.length >= 10) {
        // Handle cases with country codes (e.g. +919876543210)
        final last4 = phone.substring(phone.length - 4);
        final firstPart = phone.substring(0, phone.length - 10); // e.g. +91
        final middleStart = phone.substring(
          phone.length - 10,
          phone.length - 8,
        ); // first 2 of 10-digit number
        maskedPhone = '$firstPart $middleStart******$last4';
      }
    } catch (_) {
      // Fallback
      maskedPhone = phone;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ColorPalette.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.phone_android_rounded,
            size: 16,
            color: ColorPalette.primary,
          ),
          const SizedBox(width: 8),
          Text(
            maskedPhone,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: ColorPalette.primary,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return GestureDetector(
          onTap: isLoading ? null : _tryVerify,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 64,
            decoration: BoxDecoration(
              gradient: ColorPalette.accentGradient,
              borderRadius: BorderRadius.circular(20),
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
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_open_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'VERIFY ACCESS',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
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
          const SizedBox(height: 24),
          Text(
            'BY CONCEPS MEDIA WORKS',
            style: TextStyle(
              color: ColorPalette.textTertiary.withValues(alpha: 0.4),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
