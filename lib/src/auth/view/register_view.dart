import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/auth/bloc/auth_bloc.dart';
import 'package:conceps/src/auth/bloc/auth_event.dart';
import 'package:conceps/src/auth/bloc/auth_state.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:animate_do/animate_do.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  late final AuthBloc _authBloc;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _completePhoneNumber = '';
  String _countryCode = 'IN';
  bool _detectingLocation = true;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(repository: AuthRepo());
    _detectCountryCode();
  }

  @override
  void dispose() {
    _authBloc.close();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _detectCountryCode() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        final locale = WidgetsBinding.instance.platformDispatcher.locale;
        if (mounted) {
          setState(() {
            _countryCode = locale.countryCode ?? 'IN';
            _detectingLocation = false;
          });
        }
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty && mounted) {
        setState(() {
          _countryCode = placemarks.first.isoCountryCode ?? 'IN';
          _detectingLocation = false;
        });
      }
    } catch (_) {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      if (mounted) {
        setState(() {
          _countryCode = locale.countryCode ?? 'IN';
          _detectingLocation = false;
        });
      }
    }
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
                    'name': _nameController.text.trim(),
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
          body: Stack(
            children: [
              ColorPalette.buildLuxGlow(
                Alignment.topLeft,
                ColorPalette.secondaryGlow,
                size: 500,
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
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FadeInLeft(child: _buildHeader()),
                              const SizedBox(height: 48),
                              FadeInUp(
                                delay: const Duration(milliseconds: 200),
                                child: _buildFormSection(),
                              ),
                              const SizedBox(height: 40),
                              FadeInUp(
                                delay: const Duration(milliseconds: 300),
                                child: _buildActionButton(),
                              ),
                              const SizedBox(height: 32),
                              FadeIn(
                                delay: const Duration(milliseconds: 500),
                                child: _buildFooter(),
                              ),
                            ],
                          ),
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
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Create Account',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: ColorPalette.textPrimary,
            fontSize: 32,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Join the elite of global gaming legends.',
          style: TextStyle(color: ColorPalette.textSecondary, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ColorPalette.black(0.04),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputLabel('FULL NAME'),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nameController,
            style: const TextStyle(fontWeight: FontWeight.w700),
            textCapitalization: TextCapitalization.words,
            decoration: _buildInputDecoration(
              'Gamer Name',
              Icons.person_outline_rounded,
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Name is required'
                : null,
          ),
          const SizedBox(height: 24),
          _buildInputLabel('PHONE NUMBER'),
          const SizedBox(height: 12),
          if (!_detectingLocation)
            IntlPhoneField(
              controller: _phoneController,
              style: const TextStyle(fontWeight: FontWeight.w700),
              dropdownTextStyle: const TextStyle(fontWeight: FontWeight.w700),
              decoration: _buildInputDecoration('0000 0000', null),
              initialCountryCode: _countryCode,
              onChanged: (phone) => _completePhoneNumber = phone.completeNumber,
            )
          else
            Container(
              height: 58,
              decoration: BoxDecoration(
                color: ColorPalette.background.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorPalette.primary.withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Detecting region…',
                      style: TextStyle(
                        fontSize: 13,
                        color: ColorPalette.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        color: ColorPalette.textTertiary,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData? icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon != null
          ? Icon(icon, size: 20, color: ColorPalette.primary)
          : null,
      filled: true,
      fillColor: ColorPalette.background.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }

  Widget _buildActionButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Container(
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
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    if (_formKey.currentState!.validate() &&
                        _completePhoneNumber.isNotEmpty) {
                      _authBloc.add(
                        SignUpEvent(
                          _nameController.text.trim(),
                          _completePhoneNumber,
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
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
                    'REGISTER NOW',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return Center(
      child: GestureDetector(
        onTap: () => context.pop(),
        child: RichText(
          text: const TextSpan(
            text: 'ALREADY A MEMBER? ',
            style: TextStyle(
              color: ColorPalette.textTertiary,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1,
            ),
            children: [
              TextSpan(
                text: 'LOGIN',
                style: TextStyle(
                  color: ColorPalette.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
