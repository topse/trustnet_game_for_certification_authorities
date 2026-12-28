import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/copyable_area.dart';

/// Every basic element once, to judge the look in the browser.
class ElementsSection extends StatelessWidget {
  const ElementsSection({super.key});

  static void _nothing() {}

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      TitleLettering(),
      AppWindow(
        title: 'Grundelemente',
        child: CopyableArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Heading('Schaltflächen'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppButton(label: 'Ausstellen', onPressed: _nothing),
                  AppButton.secondary(label: 'Ablehnen', onPressed: _nothing),
                  AppButton(label: 'Gesperrt', onPressed: null),
                ],
              ),
              Heading('Eingabe'),
              AppTextField(label: 'Name deiner Firma'),
              AppTextField(
                label: 'Beitrittscode',
                errorText: 'Der Code hat sechs Stellen.',
                data: true,
              ),
              Heading('Papier und Bildschirm'),
              PaperSheet(
                child: Text(
                  'Ein Bogen Papier für Anträge, Akten und Dienstanweisungen.',
                ),
              ),
              ScreenField(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('3A:7F:09:C2:5E:B1:84:D6:0F:AA:13:6B'),
                    Counter(Duration(minutes: 12, seconds: 30), large: true),
                  ],
                ),
              ),
              Heading('Balken und Zähler'),
              SegmentBar(label: 'Netzvertrauen', value: 85),
              SegmentBar(label: 'Netzvertrauen', value: 40),
              SegmentBar(label: 'Netzvertrauen', value: 15),
              SegmentBar(label: 'Tutorial', value: 3, max: 8),
              Counter(Duration(seconds: 59)),
              Heading('Meldungen'),
              InlineMessage.error('Diesen Firmennamen gibt es schon.'),
              InlineMessage.notice('Nächster Vorgang kommt gleich.'),
            ],
          ),
        ),
      ),
    ],
  );
}
