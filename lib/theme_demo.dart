// A page with every themed component, to check colours and styles.
// Run it with: flutter run -t lib/theme_demo.dart
import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_card.dart';
import 'core/widgets/error_dialog.dart';
import 'core/widgets/number_field.dart';
import 'core/widgets/primary_button.dart';

void main() => runApp(const ThemeDemo());

class ThemeDemo extends StatefulWidget {
  const ThemeDemo({super.key});
  @override
  State<ThemeDemo> createState() => _ThemeDemoState();
}

class _ThemeDemoState extends State<ThemeDemo> {
  int tab = 1, rest = 90, radio = 1;
  double slider = .5;
  Set<String> lang = {'Both'};
  bool bought = true, reminders = true;
  static const gap = SizedBox(height: 16);

  Widget heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );

  Widget swatches(List<(String, Color, Color)> colors) => Row(
    children: [
      for (final (name, back, front) in colors)
        Expanded(
          child: Container(
            height: 48,
            color: back,
            alignment: Alignment.center,
            child: Text(name, style: TextStyle(color: front, fontSize: 11)),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Theme demo (scroll down)'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Fridge'),
              Tab(text: 'Freezer'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.fitness_center),
              label: 'Workout',
            ),
            NavigationDestination(
              icon: Icon(Icons.lunch_dining),
              label: 'Tuppers',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'Progress',
            ),
          ],
        ),
        body: Builder(
          builder: (context) {
            final c = Theme.of(context).colorScheme;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                heading(context, '1. Colors'),
                swatches([
                  ('primary', c.primary, c.onPrimary),
                  ('secondary', c.secondary, c.onSecondary),
                  ('tertiary', c.tertiary, c.onTertiary),
                  ('error', c.error, c.onError),
                ]),
                swatches([
                  ('dark', c.primaryContainer, c.onPrimaryContainer),
                  ('dark', c.secondaryContainer, c.onSecondaryContainer),
                  ('dark', c.tertiaryContainer, c.onTertiaryContainer),
                  ('dark', c.errorContainer, c.onErrorContainer),
                ]),
                swatches([
                  ('lowest', c.surfaceContainerLowest, c.onSurface),
                  ('low', c.surfaceContainerLow, c.onSurface),
                  ('mid', c.surfaceContainer, c.onSurface),
                  ('high', c.surfaceContainerHigh, c.onSurface),
                  ('highest', c.surfaceContainerHighest, c.onSurface),
                ]),
                heading(context, '2. Selection'),
                SegmentedButton<String>(
                  segments: [
                    for (final l in ['ES', 'PL', 'Both'])
                      ButtonSegment(value: l, label: Text(l)),
                  ],
                  selected: lang,
                  onSelectionChanged: (s) => setState(() => lang = s),
                ),
                gap,
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in [60, 90, 120])
                      ChoiceChip(
                        label: Text('$s s'),
                        selected: rest == s,
                        onSelected: (_) => setState(() => rest = s),
                      ),
                  ],
                ),
                CheckboxListTile(
                  value: bought,
                  onChanged: (v) => setState(() => bought = v!),
                  title: const Text('Chicken breast'),
                ),
                SwitchListTile(
                  value: reminders,
                  onChanged: (v) => setState(() => reminders = v),
                  title: const Text('Reminders'),
                ),
                RadioGroup<int>(
                  groupValue: radio,
                  onChanged: (v) => setState(() => radio = v!),
                  child: const Column(
                    children: [
                      RadioListTile(value: 1, title: Text('Radio one')),
                      RadioListTile(value: 2, title: Text('Radio two')),
                    ],
                  ),
                ),
                Slider(
                  value: slider,
                  onChanged: (v) => setState(() => slider = v),
                ),
                heading(context, '3. Progress'),
                LinearProgressIndicator(value: slider),
                gap,
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircularProgressIndicator(value: slider),
                ),
                heading(context, '4. Cards and lists'),
                const AppCard(
                  accent: AppColors.fresh,
                  child: Text('Fresh tupper'),
                ),
                gap,
                const AppCard(
                  accent: AppColors.frozen,
                  child: Text('Frozen tupper'),
                ),
                gap,
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('List tile'),
                  subtitle: const Text('Subtitle'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  selected: true,
                  title: const Text('Selected tile'),
                  onTap: () {},
                ),
                const Divider(),
                const ExpansionTile(
                  title: Text('Expansion tile'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Content'),
                    ),
                  ],
                ),
                heading(context, '5. Fields'),
                const TextField(
                  decoration: InputDecoration(labelText: 'Text field'),
                ),
                gap,
                const DropdownMenu<int>(
                  initialSelection: 1,
                  label: Text('Dropdown'),
                  dropdownMenuEntries: [
                    DropdownMenuEntry(value: 1, label: 'One'),
                    DropdownMenuEntry(value: 2, label: 'Two'),
                  ],
                ),
                gap,
                NumberField(
                  label: 'Calories per day',
                  unit: 'kcal',
                  validator: (v) =>
                      (v ?? 0) < 1200 ? 'Enter 1200 kcal or more' : null,
                ),
                heading(context, '6. Pop-ups'),
                OutlinedButton(
                  onPressed: () => showDatePicker(
                    context: context,
                    initialDate: DateTime(2026, 12, 28),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028),
                  ),
                  child: const Text('Open date picker'),
                ),
                gap,
                OutlinedButton(
                  onPressed: () => showTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 9, minute: 30),
                  ),
                  child: const Text('Open time picker'),
                ),
                gap,
                OutlinedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      height: 200,
                      child: Center(child: Text('Bottom sheet')),
                    ),
                  ),
                  child: const Text('Open bottom sheet'),
                ),
                gap,
                OutlinedButton(
                  onPressed: () => showErrorDialog(
                    context,
                    title: 'Target impossible',
                    message: 'Lower the protein or raise the calories.',
                  ),
                  child: const Text('Open error dialog'),
                ),
                heading(context, '7. Buttons'),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.tonal(
                      onPressed: () {},
                      child: const Text('Tonal'),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Elevated'),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Text')),
                    const FilledButton(
                      onPressed: null,
                      child: Text('Disabled'),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.delete),
                    ),
                    const Badge(label: Text('3'), child: Icon(Icons.kitchen)),
                  ],
                ),
                gap,
                PrimaryButton(
                  label: 'Mark as eaten',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Tupper eaten'),
                      action: SnackBarAction(label: 'Undo', onPressed: () {}),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
