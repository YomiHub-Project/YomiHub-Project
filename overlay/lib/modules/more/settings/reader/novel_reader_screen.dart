import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/tts_settings_tab.dart';
import 'package:mangayomi/modules/novel/widgets/novel_reader_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/yomihub/integrations/integration_settings.dart';
import 'package:mangayomi/yomihub/ui/keyboard_shortcuts_dialog.dart';

class NovelReaderScreen extends ConsumerWidget {
  const NovelReaderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ttsSupported = NovelTtsService.instance.isSupported;
    return DefaultTabController(
      length: ttsSupported ? 3 : 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${context.l10n.novel} ${context.l10n.reader}'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: context.l10n.reader),
              Tab(text: context.l10n.general),
              if (ttsSupported) Tab(text: context.l10n.tts),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: tvPageInsets,
              child: const ReaderSettingsTab(),
            ),
            SingleChildScrollView(
              padding: tvPageInsets,
              child: Column(
                children: [
                  const GeneralSettingsTab(),
                  const YomihonSettingsSection(),
                  if (Platform.isWindows)
                    const KeyboardShortcutsTile(
                      initialScope: KeyboardShortcutScope.novelReader,
                    ),
                ],
              ),
            ),
            if (ttsSupported)
              SingleChildScrollView(
                padding: tvPageInsets,
                child: const TtsSettingsTab(),
              ),
          ],
        ),
      ),
    );
  }
}
