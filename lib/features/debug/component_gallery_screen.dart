import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/providers.dart';

class ComponentGalleryScreen extends ConsumerStatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  ConsumerState<ComponentGalleryScreen> createState() =>
      _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState
    extends ConsumerState<ComponentGalleryScreen> {
  var _dark = false;
  var _segment = 0;
  var _step = 1;
  var _failDashboard = DebugFlags.failDashboard;
  var _failLiveness = DebugFlags.failLiveness;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Components'),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(
                    AppTokens.touchTarget + AppTokens.space16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.screenPadding,
                    0,
                    AppTokens.screenPadding,
                    AppTokens.space12,
                  ),
                  child: SegmentedControl(
                    segments: const ['Light', 'Dark'],
                    index: _dark ? 1 : 0,
                    onChanged: (index) => setState(() => _dark = index == 1),
                  ),
                ),
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.all(AppTokens.screenPadding),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fail dashboard load'),
                  value: _failDashboard,
                  onChanged: (value) {
                    DebugFlags.failDashboard = value;
                    setState(() => _failDashboard = value);
                    ref.invalidate(dashboardProvider);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fail liveness check'),
                  value: _failLiveness,
                  onChanged: (value) {
                    DebugFlags.failLiveness = value;
                    setState(() => _failLiveness = value);
                  },
                ),
                const _Heading('Buttons'),
                WmButton(label: 'Primary', onPressed: () {}),
                const SizedBox(height: AppTokens.space8),
                const WmButton(label: 'Primary disabled', onPressed: null),
                const SizedBox(height: AppTokens.space8),
                WmButton(
                    label: 'Primary loading', onPressed: () {}, loading: true),
                const SizedBox(height: AppTokens.space8),
                WmButton(
                  label: 'Secondary',
                  kind: WmButtonKind.secondary,
                  onPressed: () {},
                ),
                const SizedBox(height: AppTokens.space8),
                const WmButton(
                  label: 'Secondary disabled',
                  kind: WmButtonKind.secondary,
                  onPressed: null,
                ),
                const SizedBox(height: AppTokens.space8),
                WmButton(
                  label: 'Text',
                  kind: WmButtonKind.text,
                  onPressed: () {},
                ),
                const WmButton(
                  label: 'Text disabled',
                  kind: WmButtonKind.text,
                  onPressed: null,
                ),
                const _Heading('Wallet'),
                WalletButton(brand: WalletBrand.apple, onPressed: () {}),
                const SizedBox(height: AppTokens.space8),
                const WalletButton(brand: WalletBrand.apple, onPressed: null),
                const SizedBox(height: AppTokens.space8),
                WalletButton(
                    brand: WalletBrand.google, onPressed: () {}, loading: true),
                const SizedBox(height: AppTokens.space8),
                const WalletButton(brand: WalletBrand.google, onPressed: null),
                const _Heading('Amount'),
                const AmountText(text: 'USD 1,240.50'),
                const AmountText(text: 'USD 1,240.50', masked: true),
                const _Heading('Status'),
                const Wrap(
                  spacing: AppTokens.space8,
                  runSpacing: AppTokens.space8,
                  children: [
                    StatusChip(status: WmStatus.pending),
                    StatusChip(status: WmStatus.paid),
                    StatusChip(status: WmStatus.active),
                    StatusChip(status: WmStatus.failed),
                    StatusChip(status: WmStatus.cancelled),
                  ],
                ),
                const _Heading('Card and row'),
                CardTile(
                  semanticsLabel: 'Balance card',
                  onTap: () {},
                  child: const Text('Tappable card'),
                ),
                const SizedBox(height: AppTokens.space8),
                const CardTile(child: Text('Static card')),
                ListRow(
                  title: 'Send to Chipo',
                  subtitle: 'Today',
                  trailing: const Text('USD 20.00'),
                  onTap: () {},
                ),
                const ListRow(title: 'No subtitle'),
                const _Heading('Segmented control'),
                SegmentedControl(
                  segments: const ['All', 'In', 'Out'],
                  index: _segment,
                  onChanged: (index) => setState(() => _segment = index),
                ),
                const _Heading('Code'),
                const CodeInput(),
                const _Heading('Camera frame'),
                const SizedBox(
                  height: 220,
                  child: CameraFrame(),
                ),
                const _Heading('Steps'),
                StepIndicator(
                  count: 4,
                  index: _step,
                  onSelected: (index) => setState(() => _step = index),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          top: AppTokens.space24, bottom: AppTokens.space8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
