import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/debug/component_gallery_screen.dart';
import 'package:wiremit_app/providers.dart';

class DebugMenuButton extends StatelessWidget {
  const DebugMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Debug',
      icon: const Icon(Icons.bug_report_outlined),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => const DebugMenuSheet(),
        );
      },
    );
  }
}

class DebugMenuSheet extends ConsumerStatefulWidget {
  const DebugMenuSheet({super.key});

  @override
  ConsumerState<DebugMenuSheet> createState() => _DebugMenuSheetState();
}

class _DebugMenuSheetState extends ConsumerState<DebugMenuSheet> {
  var _failLoad = DebugFlags.failDashboard;
  var _failRefresh = DebugFlags.failRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.screenPadding,
        0,
        AppTokens.screenPadding,
        AppTokens.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fail dashboard load'),
            value: _failLoad,
            onChanged: (value) {
              DebugFlags.failDashboard = value;
              setState(() => _failLoad = value);
              ref.invalidate(dashboardProvider);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fail dashboard refresh'),
            value: _failRefresh,
            onChanged: (value) {
              DebugFlags.failRefresh = value;
              setState(() => _failRefresh = value);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Component gallery'),
            onTap: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => const ComponentGalleryScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
