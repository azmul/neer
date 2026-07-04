import 'dart:async';

import 'package:daily_flutter/daily_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

/// Live video-consult screen backed by Daily.co. Fetches a room + token for the
/// appointment, joins via the native SDK, and renders remote + local video with
/// mute / camera / leave controls.
///
/// When the backend runs without a Daily API key (`live == false`) it shows an
/// informational state instead of attempting to join.
class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

enum _Phase { connecting, live, notConfigured, error }

class _CallScreenState extends ConsumerState<CallScreen> {
  CallClient? _client;
  StreamSubscription<Event>? _sub;
  final VideoViewController _remoteCtrl = VideoViewController();
  final VideoViewController _localCtrl = VideoViewController();

  _Phase _phase = _Phase.connecting;
  bool _micOn = true;
  bool _camOn = true;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _client?.leave();
    _client?.dispose();
    _remoteCtrl.dispose();
    _localCtrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final session =
          await ref.read(repositoryProvider).startCall(widget.appointmentId);
      if (!session.live) {
        if (mounted) setState(() => _phase = _Phase.notConfigured);
        return;
      }

      final client = await CallClient.create();
      _client = client;
      _sub = client.events.listen((_) {
        if (!mounted) return;
        _syncTracks(); // re-bind camera tracks on participant/state changes
        setState(() {});
      });
      await client.join(
        url: Uri.parse(session.roomUrl),
        token: session.token.isEmpty ? null : session.token,
      );
      _syncTracks();
      if (mounted) setState(() => _phase = _Phase.live);
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.error);
    }
  }

  /// Binds the remote (doctor) and local (self) camera tracks to their video
  /// controllers. `setTrack` is a no-op when the track id is unchanged.
  void _syncTracks() {
    final p = _client?.participants;
    if (p == null) return;
    final remote = p.remote.values.isNotEmpty ? p.remote.values.first : null;
    _remoteCtrl.setTrack(remote?.media?.camera.track);
    _localCtrl.setTrack(p.local.media?.camera.track);
  }

  Future<void> _toggleMic() async {
    _micOn = !_micOn;
    await _client?.setInputsEnabled(microphone: _micOn);
    if (mounted) setState(() {});
  }

  Future<void> _toggleCam() async {
    _camOn = !_camOn;
    await _client?.setInputsEnabled(camera: _camOn);
    if (mounted) setState(() {});
  }

  Future<void> _leave() async {
    await _client?.leave();
    if (mounted) context.go(Routes.chat);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.callGradient),
          child: SafeArea(
            child: switch (_phase) {
              _Phase.connecting => _centerMessage('কল সংযুক্ত হচ্ছে…', spinner: true),
              _Phase.notConfigured => _notConfigured(),
              _Phase.error => _centerMessage(
                  'কল শুরু করা যায়নি।\nআবার চেষ্টা করুন।',
                  action: ('ফিরে যান', () => context.go(Routes.chat)),
                ),
              _Phase.live => _liveCall(),
            },
          ),
        ),
      ),
    );
  }

  Widget _liveCall() {
    final participants = _client?.participants;
    final remotes = participants?.remote.values.toList() ?? const [];
    final local = participants?.local;

    return Stack(
      children: [
        // Remote (doctor) video fills the screen; placeholder while waiting.
        Positioned.fill(
          child: remotes.isNotEmpty
              ? VideoView(controller: _remoteCtrl)
              : _centerMessage('অপেক্ষা করছি — অন্য প্রান্ত যুক্ত হচ্ছে…',
                  spinner: true,),
        ),

        // Local (self) preview, small, top-right.
        if (local != null && _camOn)
          Positioned(
            top: 16,
            right: 16,
            width: 108,
            height: 150,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: VideoView(controller: _localCtrl),
            ),
          ),

        // Controls.
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 26),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CtrlButton(
                  emoji: _micOn ? '🎤' : '🔇',
                  bg: AppColors.white.withValues(alpha: 0.12),
                  onTap: _toggleMic,
                ),
                const SizedBox(width: 18),
                _CtrlButton(
                  emoji: _camOn ? '📹' : '🚫',
                  bg: AppColors.apricot,
                  onTap: _toggleCam,
                ),
                const SizedBox(width: 18),
                _CtrlButton(
                  emoji: '📞',
                  bg: AppColors.callEnd,
                  onTap: _leave,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _notConfigured() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📹', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 16),
          Text(
            'ভিডিও কল প্রস্তুত',
            style: AppTypography.display(size: 22, color: AppColors.onDark),
          ),
          const SizedBox(height: 8),
          Text(
            'সার্ভারে Daily API key যুক্ত করলে সরাসরি ভিডিও কল চালু হবে।',
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 13,
              color: AppColors.onDarkSoft,
              weight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 22),
          NeerButton.alt(
            label: 'ঠিক আছে',
            expanded: false,
            onPressed: () => context.go(Routes.chat),
          ),
        ],
      ),
    );
  }

  Widget _centerMessage(
    String text, {
    bool spinner = false,
    (String, VoidCallback)? action,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (spinner) ...[
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppColors.sage,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 14, color: AppColors.onDark),
          ),
          if (action != null) ...[
            const SizedBox(height: 18),
            NeerButton.alt(
              label: action.$1,
              expanded: false,
              onPressed: action.$2,
            ),
          ],
        ],
      ),
    );
  }
}

/// 58x58 circular call-control button with a centered emoji glyph.
class _CtrlButton extends StatelessWidget {
  const _CtrlButton({required this.emoji, required this.bg, this.onTap});

  final String emoji;
  final Color bg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Center(
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }
}
