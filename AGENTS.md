# IronPrep: rules for coding agents

IronPrep is an offline Android app made with Flutter, Provider and Drift. Read [README.md](README.md) for the setup, the folder structure and the contributing rules. They apply to you too.

## Use the shared design

Look in `lib/core/theme/` and `lib/core/widgets/` before you write any UI. Do not create a second version of something that exists there.

- **Colours:** use `Theme.of(context).colorScheme` or `AppColors`. Never write `Color(0x…)` or `Colors.…` outside `lib/core/theme/`.
- **Text:** use `Theme.of(context).textTheme` and change only its colour with `copyWith`. Never set `fontFamily` or `fontSize`.
- **Spacing and sizes:** use `AppSizes`.
- **Material widgets:** use the normal ones (`ChoiceChip`, `Checkbox`, `showModalBottomSheet`…). The theme already styles them, so do not restyle them in a screen.
- **Meaning:** yellow is selected or the main action, green is done or fresh, blue is frozen, red is an error. Also show the state as text, never with colour alone.

| You need | Use |
|---|---|
| The main action of a screen | `PrimaryButton`, one per screen |
| A secondary action | `OutlinedButton` |
| A group of content or a tappable row | `AppCard` |
| A number from the user | `NumberField` |
| An error the user must read | `showErrorDialog` |
| The gear icon of a main tab | `SettingsButton` |

`lib/theme_demo.dart` shows every component. Run it with `flutter run -t lib/theme_demo.dart`. The sketches of the screens are in `docs/sketches/`.

If a shared colour or widget is missing, stop and ask the person you work for. Gabriel owns `lib/core/theme/`, `lib/core/widgets/` and `lib/core/navigation/`; Javier owns `lib/core/database/`. A change there goes in its own small PR.

## Before you finish

Run these commands. All must pass, and the CI runs them again.

```bash
dart run build_runner build --delete-conflicting-outputs
dart format lib test
flutter analyze
flutter test
```

`test/design_rules_test.dart` fails when a file sets its own colour or font. Fix the file. Do not change the test to make it pass.

Do not commit changes that Flutter makes by itself to `pubspec.lock` or `analysis_options.yaml`.

The CI uses Flutter 3.44. A newer local version also reports that `material.dart` is deprecated. Ignore that message and do not migrate to `material_ui`.
