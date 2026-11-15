import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../launcher/desktop_window_controller.dart';
import 'dictation_controller.dart';
import 'dictation_state.dart';

class DictationPage extends ConsumerStatefulWidget {
  const DictationPage({super.key});

  @override
  ConsumerState<DictationPage> createState() => _DictationPageState();
}

class _DictationPageState extends ConsumerState<DictationPage> {
  final _transcriptController = TextEditingController();

  bool get _isDesktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  @override
  void dispose() {
    _transcriptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dictationProvider);
    final controller = ref.read(dictationProvider.notifier);
    if (_transcriptController.text != state.transcript) {
      _transcriptController.value = TextEditingValue(
        text: state.transcript,
        selection: TextSelection.collapsed(offset: state.transcript.length),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context),
                    const SizedBox(height: 22),
                    _privacyBanner(state.engineStatus),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: state.status == RecordingStatus.recording
                            ? null
                            : () async {
                                final selection =
                                    await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: const ['bin'],
                                );
                                final path = selection?.files.single.path;
                                if (path == null || !context.mounted) return;
                                final loaded = controller.loadLocalModel(path);
                                if (!loaded) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not load a local Whisper model. Check that the native engine is installed.',
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.folder_open_rounded, size: 18),
                        label: const Text('Choose local Whisper model'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _recordingCard(state),
                    const SizedBox(height: 18),
                    Text('Transcript · edit anytime',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _transcriptController,
                      onChanged: controller.setTranscript,
                      minLines: 5,
                      maxLines: 9,
                      decoration: const InputDecoration(
                        hintText: 'Your private transcript will appear here…',
                        filled: true,
                        fillColor: Color(0xFFF7FAF9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          borderSide: BorderSide(color: Color(0xFFDCE7E3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          borderSide: BorderSide(color: Color(0xFFDCE7E3)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _controls(state, controller),
                    if (state.error != null) ...[
                      const SizedBox(height: 12),
                      Text(state.error!,
                          style: const TextStyle(color: Colors.red)),
                    ],
                    if (state.status == RecordingStatus.complete) ...[
                      const SizedBox(height: 22),
                      _results(state, controller),
                    ],
                    const SizedBox(height: 10),
                    const Text(
                      'Sessions are temporary. Copy anything you want to keep before closing.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  colors: [Color(0xFF2FE0A0), Color(0xFF158B72)]),
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text('iDictation',
                  style: Theme.of(context).textTheme.headlineSmall)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F7EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_outline, color: Color(0xFF158B72), size: 15),
                SizedBox(width: 5),
                Text('Offline local',
                    style: TextStyle(fontSize: 12, color: Color(0xFF176D58))),
              ],
            ),
          ),
          if (_isDesktop) ...[
            IconButton(
              tooltip: 'Minimize to badge',
              onPressed: DesktopWindowController.minimizeToBadge,
              icon: const Icon(Icons.remove_rounded),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: DesktopWindowController.close,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ],
      );

  Widget _privacyBanner(String engineStatus) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F7F4),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, color: AppTheme.green, size: 19),
            const SizedBox(width: 9),
            Expanded(
                child:
                    Text(engineStatus, style: const TextStyle(fontSize: 12))),
          ],
        ),
      );

  Widget _recordingCard(DictationState state) {
    final active = state.status == RecordingStatus.recording;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EFEB)),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 48 + state.amplitude * 8,
            height: 48 + state.amplitude * 8,
            decoration: BoxDecoration(
              color: active ? AppTheme.green : const Color(0xFFD9E7E1),
              shape: BoxShape.circle,
              boxShadow: active
                  ? [
                      // ignore: deprecated_member_use
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: AppTheme.green.withOpacity(0.25),
                        blurRadius: 18,
                      ),
                    ]
                  : null,
            ),
            child: Icon(Icons.mic_rounded,
                color: active ? Colors.white : AppTheme.muted),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              active
                  ? 'Listening on this device'
                  : state.status == RecordingStatus.paused
                      ? 'Paused · resume to append'
                      : 'Ready when you are',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (active) const _Waveform(),
        ],
      ),
    );
  }

  Widget _controls(DictationState state, DictationController controller) {
    final idle = state.status == RecordingStatus.idle;
    final active = state.status == RecordingStatus.recording;
    final complete = state.status == RecordingStatus.complete;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: complete
              ? null
              : active
                  ? controller.pause
                  : state.status == RecordingStatus.paused
                      ? controller.resume
                      : controller.start,
          icon: Icon(active ? Icons.pause_rounded : Icons.mic_rounded),
          label: Text(active
              ? 'Pause'
              : idle
                  ? 'Record'
                  : 'Resume'),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          ),
        ),
        OutlinedButton.icon(
          onPressed: idle || complete ? null : controller.finish,
          icon: const Icon(Icons.check_rounded),
          label: const Text('Done'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          ),
        ),
        if (complete)
          TextButton.icon(
            onPressed: () async {
              await controller.reset();
              if (mounted) _transcriptController.clear();
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('New session'),
          ),
      ],
    );
  }

  Widget _results(DictationState state, DictationController controller) {
    final outputs = <OutputFormat, String>{
      OutputFormat.original: 'Original (Corrected)',
      OutputFormat.professional: 'AI Beautified',
      OutputFormat.bullets: 'Concise / Bullets',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Wrap(
          spacing: 6,
          children: outputs.entries
              .map(
                (entry) => ChoiceChip(
                  label: Text(entry.value),
                  selected: state.activeOutput == entry.key,
                  onSelected: (_) => controller.selectOutput(entry.key),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAF9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: SelectableText(controller.formattedOutput.isEmpty
              ? 'No transcript yet. Make sure a compatible local speech engine and model are installed.'
              : controller.formattedOutput),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: controller.formattedOutput.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(
                        ClipboardData(text: controller.formattedOutput));
                    await HapticFeedback.selectionClick();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied!')),
                    );
                  },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy'),
          ),
        ),
      ],
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform();

  @override
  Widget build(BuildContext context) => Row(
        children: List.generate(
          5,
          (index) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 3,
            height: 8 + (index % 3) * 5,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: AppTheme.green.withOpacity(0.6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
}
