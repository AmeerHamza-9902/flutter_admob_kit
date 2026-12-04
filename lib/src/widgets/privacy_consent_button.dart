import 'package:flutter/widgets.dart';

import '../consent_manager.dart';

/// Settings entry point, visible only when Google UMP requires privacy options.
class PrivacyConsentButton extends StatefulWidget {
  const PrivacyConsentButton({
    super.key,
    this.child = const Text('Privacy choices'),
    this.onCompleted,
  });

  /// Supply a localized label when needed.
  final Widget child;
  final ValueChanged<bool>? onCompleted;

  @override
  State<PrivacyConsentButton> createState() => _PrivacyConsentButtonState();
}

class _PrivacyConsentButtonState extends State<PrivacyConsentButton> {
  bool _showing = false;

  Future<void> _show() async {
    if (_showing) return;
    _showing = true;
    final shown = await ConsentManager.instance.showPrivacyOptionsForm();
    _showing = false;
    if (mounted) widget.onCompleted?.call(shown);
  }

  @override
  Widget build(BuildContext context) {
    final consent = ConsentManager.instance;
    return ListenableBuilder(
      listenable: consent,
      builder: (context, _) {
        if (!consent.isPrivacyOptionsRequired) return const SizedBox.shrink();
        final enabled = !consent.isBusy;
        // Widgets-only button so the package does not depend on Material.
        return Semantics(
          button: true,
          enabled: enabled,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _show : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Opacity(
                opacity: enabled ? 1.0 : 0.38,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Center(widthFactor: 1, child: widget.child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
