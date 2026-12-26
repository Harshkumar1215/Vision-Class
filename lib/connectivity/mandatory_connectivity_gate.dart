import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'internet_connectivity_manager.dart';
import 'no_internet_dialog.dart';

class MandatoryConnectivityGate extends StatefulWidget {
  const MandatoryConnectivityGate({
    super.key,
    required this.child,
    this.manager,
  });

  final Widget child;
  final InternetConnectivityManager? manager;

  @override
  State<MandatoryConnectivityGate> createState() =>
      _MandatoryConnectivityGateState();
}

class _MandatoryConnectivityGateState extends State<MandatoryConnectivityGate>
    with WidgetsBindingObserver {
  late final manager = widget.manager ?? InternetConnectivityManager.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    manager.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    manager.pause();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      manager.resume();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      manager.pause();
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<InternetStatus>(
    valueListenable: manager,
    builder: (context, status, _) {
      final blocked = status == InternetStatus.disconnected;
      return PopScope(
        canPop: !blocked,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AbsorbPointer(absorbing: blocked, child: widget.child),
            if (blocked) ...[
              const ModalBarrier(dismissible: false, color: Color(0x6607162A)),
              NoInternetDialog(
                isChecking: manager.isChecking,
                onRetry: () =>
                    unawaited(manager.checkNow(forceCheckingState: true)),
              ),
            ],
          ],
        ),
      );
    },
  );
}
