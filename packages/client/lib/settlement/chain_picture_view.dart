import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_texts.dart';
import '../theme/theme.dart';
import 'settlement_texts.dart';

/// The way from a certificate to the trust anchor (Bildschirme.md §2.17): a box
/// per certificate and an arrow per signature, side by side where there is room.
class ChainPictureView extends StatelessWidget {
  const ChainPictureView({
    super.key,
    required this.picture,
    this.onInspect,
    this.large = false,
  });

  final ChainPicture picture;

  /// Opens the certificate of a box; without it there is nothing to operate.
  final void Function(CertificateDetails certificate)? onInspect;

  /// For the projection.
  final bool large;

  /// The least a box needs for its button and words without breaking them, so
  /// that three still fit side by side in the company view.
  static const _boxWidth = 145.0;
  static const _arrowWidth = 80.0;

  /// Room for the words of an arrow at the projection.
  static const _largeArrowWidth = 130.0;

  bool get _flawless =>
      picture.missingAnchor == null &&
      picture.boxes.every(
        (box) => box.defects.isEmpty && (box.signatureMatches ?? true),
      );

  @override
  Widget build(BuildContext context) {
    final boxes = picture.boxes;
    final missing = picture.missingAnchor;
    final columns = <Widget>[
      for (final (index, box) in boxes.indexed)
        _Box(
          box: box,
          isAnchor: missing == null && index == boxes.length - 1,
          onInspect: onInspect,
          // At the projection they go below, where they have more width.
          withDefects: !large,
          narrow: large && boxes.length > 3,
        ),
      if (missing != null) _NoAnchor(missing, large: large),
    ];
    Widget arrow(int index, {required bool vertical}) => _Link(
      box: boxes[index],
      next: index + 1 < boxes.length ? boxes[index + 1] : null,
      vertical: vertical,
    );
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    // The projection is never narrow.
    final needed = large
        ? 0.0
        : scale *
              (columns.length * _boxWidth + (columns.length - 1) * _arrowWidth);
    final arrowWidth = large ? _largeArrowWidth : _arrowWidth * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= needed
              ? _sideBySide(
                  constraints.maxWidth,
                  columns: columns,
                  arrow: arrow,
                  arrowWidth: arrowWidth,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (final (index, column) in columns.indexed) ...[
                      column,
                      if (index + 1 < columns.length)
                        arrow(index, vertical: true),
                    ],
                  ],
                ),
        ),
        if (_flawless)
          const Row(
            spacing: 4,
            children: [
              Icon(Icons.check),
              Flexible(child: Text(SettlementTexts.flawless)),
            ],
          ),
      ],
    );
  }

  Widget _sideBySide(
    double width, {
    required List<Widget> columns,
    required Widget Function(int index, {required bool vertical}) arrow,
    required double arrowWidth,
  }) {
    const gap = 8.0;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        for (final (index, column) in columns.indexed) ...[
          Expanded(child: column),
          if (index + 1 < columns.length)
            SizedBox(width: arrowWidth, child: arrow(index, vertical: false)),
        ],
      ],
    );
    if (!large) return row;
    // From one box to the next.
    final step =
        (width - (columns.length - 1) * (arrowWidth + 2 * gap)) /
            columns.length +
        arrowWidth +
        2 * gap;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        row,
        // Each starts below its box and takes the rest of the width.
        for (final (index, box) in picture.boxes.indexed)
          for (final defect in box.defects)
            Padding(
              padding: EdgeInsets.only(left: index * step),
              child: _Defect(defect),
            ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.box,
    required this.isAnchor,
    required this.onInspect,
    required this.withDefects,
    required this.narrow,
  });

  final bool withDefects;

  /// Whether the word for the anchor doesn't fit into one line.
  final bool narrow;
  final ChainBox box;
  final bool isAnchor;
  final void Function(CertificateDetails certificate)? onInspect;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Bevel(
          color: Palette.paper,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              // A host name may wrap after a dot.
              Text(
                box.name.replaceAll('.', '.\u200B'),
                semanticsLabel: box.name,
                style: AppText.of(context).data,
              ),
              Text(
                SettlementTexts.isCa(
                  box.certificate.basicConstraints?.isCa ?? false,
                ),
              ),
              Text(SettlementTexts.origin(box.origin)),
              if (isAnchor)
                Text(
                  narrow
                      ? SettlementTexts.anchorHyphenated
                      : SettlementTexts.anchor,
                  semanticsLabel: SettlementTexts.anchor,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              if (onInspect case final onInspect?)
                AppButton.secondary(
                  label: CertificateTexts.show,
                  onPressed: () => onInspect(box.certificate),
                ),
            ],
          ),
        ),
        if (withDefects)
          for (final defect in box.defects) _Defect(defect),
      ],
    ),
  );
}

class _Defect extends StatelessWidget {
  const _Defect(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      const Icon(Icons.close),
      Expanded(child: Text(SettlementTexts.defect(text))),
    ],
  );
}

/// The box that stands where the trust anchor should be.
class _NoAnchor extends StatelessWidget {
  const _NoAnchor(this.reason, {required this.large});

  final String reason;
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: SettlementTexts.end(reason),
    excludeSemantics: true,
    child: Highlight(
      label: SettlementTexts.noAnchor,
      compact: large,
      child: Text(reason),
    ),
  );
}

/// One arrow with what it stands for, read aloud as one sentence.
class _Link extends StatelessWidget {
  const _Link({required this.box, required this.next, required this.vertical});

  final ChainBox box;

  /// Null before the box without a trust anchor.
  final ChainBox? next;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final matches = next == null ? null : box.signatureMatches;
    final broken = matches == false;
    final words = matches == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(broken ? Icons.close : Icons.check),
              Text(
                broken ? SettlementTexts.matchesNot : SettlementTexts.matches,
                textAlign: TextAlign.center,
              ),
            ],
          );
    final drawn = ChainArrow(vertical: vertical, broken: broken);
    final children = [?words, drawn];
    final content = vertical
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              drawn,
              if (words != null) Flexible(child: words),
            ],
          )
        : Column(mainAxisSize: MainAxisSize.min, children: children);
    if (matches == null) return content;
    return Semantics(
      container: true,
      label: SettlementTexts.link(box.name, next!.name, matches: matches),
      excludeSemantics: true,
      child: content,
    );
  }
}
