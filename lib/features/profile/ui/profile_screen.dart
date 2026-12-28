import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_dialog.dart';
import '../../../core/widgets/number_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/profile_limits.dart';
import '../domain/tupper_targets.dart';
import '../domain/user_profile.dart';
import '../state/profile_notifier.dart';
import 'profile_strings.dart';

/// Form for the daily targets. It also welcomes a user without a profile.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({this.onSaved, super.key});

  /// Runs after a save, for example to close the screen.
  final VoidCallback? onSaved;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final bool _isFirstRun;
  late final Map<ProfileLimits, TextEditingController> _controllers;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileNotifier>().profile;
    _isFirstRun = profile == null;
    _controllers = {
      for (final (field, value) in [
        (ProfileLimits.dailyKcal, profile?.dailyKcal),
        (ProfileLimits.dailyProtein, profile?.dailyProtein),
        (ProfileLimits.tuppersPerDay, profile?.tuppersPerDay),
        (ProfileLimits.tupperSharePct, profile?.tupperSharePct),
      ])
        field: TextEditingController(text: value?.round().toString()),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The typed profile, or null while a field is empty or out of range.
  UserProfile? get _typedProfile {
    double? read(ProfileLimits field) {
      final value = NumberField.parse(_controllers[field]!.text);
      return field.accepts(value) ? value : null;
    }

    final kcal = read(ProfileLimits.dailyKcal);
    final protein = read(ProfileLimits.dailyProtein);
    final tuppers = read(ProfileLimits.tuppersPerDay);
    final share = read(ProfileLimits.tupperSharePct);
    if (kcal == null || protein == null || tuppers == null || share == null) {
      return null;
    }
    return UserProfile(
      dailyKcal: kcal,
      dailyProtein: protein,
      tuppersPerDay: tuppers.toInt(),
      tupperSharePct: share,
    );
  }

  Future<void> _save() async {
    _form.currentState!.validate();
    final profile = _typedProfile;
    if (profile == null) return;

    setState(() => _isSaving = true);
    try {
      await context.read<ProfileNotifier>().save(profile);
      if (mounted) widget.onSaved?.call();
    } on Exception {
      if (!mounted) return;
      await showErrorDialog(
        context,
        title: ProfileStrings.saveFailed,
        message: ProfileStrings.saveFailedHelp,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _field(ProfileLimits field, String label, [String? unit]) {
    return NumberField(
      label: label,
      unit: unit,
      controller: _controllers[field],
      textInputAction: field == ProfileLimits.values.last
          ? TextInputAction.done
          : TextInputAction.next,
      validator: (value) =>
          field.accepts(value) ? null : ProfileStrings.outOfRange(field),
      // Rebuild to update the targets of each tupper.
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(ProfileStrings.title)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              // Not a ListView: it can drop fields that are off the screen,
              // and then the form does not validate them.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.gap),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSizes.gap,
                    children: [
                      if (_isFirstRun) const Text(ProfileStrings.welcome),
                      _field(
                        ProfileLimits.dailyKcal,
                        ProfileStrings.kcal,
                        ProfileStrings.kcalUnit,
                      ),
                      _field(
                        ProfileLimits.dailyProtein,
                        ProfileStrings.protein,
                        ProfileStrings.proteinUnit,
                      ),
                      _field(
                        ProfileLimits.tuppersPerDay,
                        ProfileStrings.tuppers,
                      ),
                      _field(
                        ProfileLimits.tupperSharePct,
                        ProfileStrings.share,
                        ProfileStrings.shareUnit,
                      ),
                      _TargetsCard(profile: _typedProfile),
                      const _Muted(ProfileStrings.notice),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.gap),
              child: PrimaryButton(
                label: ProfileStrings.save,
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows what each tupper gets while the user types.
class _TargetsCard extends StatelessWidget {
  const _TargetsCard({required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Muted(ProfileStrings.eachTupper),
          switch (profile) {
            final profile? => Text(
              ProfileStrings.targets(TupperTargets.fromProfile(profile)),
              style: textTheme.titleLarge,
            ),
            null => Text(ProfileStrings.noTargets, style: textTheme.bodyLarge),
          },
        ],
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
