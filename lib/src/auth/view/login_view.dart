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
                Alignment.topRight,
                ColorPalette.primaryGlow,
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
                              FadeInDown(child: _buildHeader()),
                              const SizedBox(height: 48),
                              FadeInUp(
                                delay: const Duration(milliseconds: 200),
                                child: _buildInputSection(),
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: ColorPalette.black(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.bolt_rounded,
            size: 40,
            color: ColorPalette.primary,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Welcome to Hub',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: ColorPalette.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Enter your phone to access the premium gaming universe.',
          style: TextStyle(
            color: ColorPalette.textSecondary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection() {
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
          Row(
            children: [
              const Text(
                'PHONE NUMBER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: ColorPalette.textTertiary,
                ),
              ),
              const Spacer(),
              if (_detectingLocation)
                Row(
                  children: [
                    SizedBox(
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: ColorPalette.primary.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'detecting region…',
                      style: TextStyle(
                        fontSize: 9,
                        color: ColorPalette.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 11,
                      color: ColorPalette.primary.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _countryCode,
                      style: const TextStyle(
                        fontSize: 9,
                        color: ColorPalette.primary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_detectingLocation)
            IntlPhoneField(
              controller: _phoneController,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              dropdownTextStyle: const TextStyle(fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                filled: true,
                fillColor: ColorPalette.background.withValues(alpha: 0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              initialCountryCode: _countryCode,
              onChanged: (phone) => _completePhoneNumber = phone.completeNumber,
            )
          else
            _buildPhoneFieldSkeleton(),
        ],
      ),
    );
  }

  Widget _buildPhoneFieldSkeleton() {
    return Container(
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
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ColorPalette.primary.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Loading your region…',
              style: TextStyle(
                fontSize: 13,
                color: ColorPalette.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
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
                      _authBloc.add(SendOtpEvent(_completePhoneNumber));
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
                    'CONTINUE',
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
      child: Column(
        children: [
          GestureDetector(
            onTap: () => context.pushNamed(RouteNames.register),
            child: RichText(
              text: TextSpan(
                text: 'NEW TO THE HUB? ',
                style: const TextStyle(
                  color: ColorPalette.textTertiary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
                children: const [
                  TextSpan(
                    text: 'CREATE ACCOUNT',
                    style: TextStyle(
                      color: ColorPalette.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'SECURED BY CONCEPS ENCRYPTION',
            style: TextStyle(
              color: ColorPalette.textTertiary.withValues(alpha: 0.5),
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
