import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class NameEntryView extends StatefulWidget {
  const NameEntryView({super.key});

  @override
  State<NameEntryView> createState() => _NameEntryViewState();
}

class _NameEntryViewState extends State<NameEntryView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _saving = false;

  static const String _iconName = 'assets/images/auth/icon_name.svg';

  @override
  void initState() {
    super.initState();
    _loadExistingName();
  }

  Future<void> _loadExistingName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final name = await FirestoreService().getUserName(user.uid);
    if (name != null && name.isNotEmpty && mounted) {
      _nameController.text = name;
    } else if (mounted) {
      _nameController.text = 'Gamer';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please sign in again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _saving = true);
    try {
      await FirestoreService().saveUserProfile(user.uid, {
        'name': name,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      context.pushReplacementNamed(RouteNames.authCongratulations);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save name: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FadeInDown(
                            child: Center(
                              child: SvgPicture.asset(
                                _iconName,
                                width: 100,
                                height: 100,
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
                              "You're all set to Play!",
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
                            child: _buildNameField(),
                          ),
                          const SizedBox(height: 32),
                          FadeInUp(
                            delay: const Duration(milliseconds: 250),
                            child: _buildSaveButton(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _buildNameField() {
    const inputBorder = Color(0xFFA0A0B0);
    const labelPanelBg = Color(0xFF202024);
    const hintGray = Color(0xFFBBBBBB);
    return Stack(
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
          child: TextFormField(
            controller: _nameController,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              color: ColorPalette.textPrimary,
            ),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Praveen',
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
                left: 12,
                right: 12,
                top: 12,
                bottom: 12,
              ),
              isDense: true,
              errorStyle: const TextStyle(
                color: ColorPalette.error,
                fontSize: 12,
              ),
            ),
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? 'Name is required' : null,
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
              'Enter Your Name',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: ColorPalette.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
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
        onPressed: _saving ? null : _saveName,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _saving
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Save Name',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }
}
