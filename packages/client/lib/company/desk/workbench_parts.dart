import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_names.dart';
import '../../certificate/certificate_texts.dart';
import '../../certificate/certificate_view.dart';
import '../../theme/theme.dart';
import '../company_model.dart';
import 'desk_texts.dart';

/// Whether a workbench this wide reads from left to right (Bildschirme.md
/// §2.16).
bool workbenchSideBySide(BuildContext context, BoxConstraints constraints) =>
    constraints.maxWidth >=
    720 * MediaQuery.textScalerOf(context).scale(16) / 16;

/// A titled sheet of the workbench.
class WorkbenchBox extends StatelessWidget {
  const WorkbenchBox({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: CapsText(title, style: AppText.of(context).button),
          ),
          child,
        ],
      ),
    ),
  );
}

/// The content part of the certificate with its most important fields.
class ContentBox extends StatelessWidget {
  const ContentBox({
    super.key,
    required this.certificate,
    required this.company,
    this.tampered = false,
    this.contentOrigin = false,
    this.showsPublicKey = false,
    this.actions = const [],
    this.gone,
  });

  final CertificateDetails certificate;
  final CompanyModel company;

  /// "CA: Ja" in place of what the certificate says.
  final bool tampered;

  /// In two groups: taken from the request and added by the issuer.
  final bool contentOrigin;

  /// The key's identifier also where the content is not in groups.
  final bool showsPublicKey;

  /// Stand below the fields.
  final List<Widget> actions;

  /// The window with all fields also goes when this box does.
  final bool Function(CompanyModel company)? gone;

  @override
  Widget build(BuildContext context) {
    final ca = tampered || (certificate.basicConstraints?.isCa ?? false);
    final names = certificate.subjectAltNames;
    Widget field(String label, String value) => LabelledValues(label, [value]);
    Widget group(String title) => Semantics(
      header: true,
      child: CapsText(title, style: AppText.of(context).button),
    );
    final caField = field(DeskTexts.ca, ca ? DeskTexts.yes : DeskTexts.no);
    final markedCa = tampered
        ? Highlight(label: DeskTexts.changed, child: caField)
        : caField;
    final subject = field(DeskTexts.subject, commonName(certificate.subject));
    final issuer = field(DeskTexts.issuerField, commonName(certificate.issuer));
    final serial = field(DeskTexts.serialNumber, certificate.serialNumber);
    final publicKey = field(
      DeskTexts.publicKeyId,
      certificate.subjectKeyId ?? CertificateTexts.absent,
    );
    return WorkbenchBox(
      title: DeskTexts.content,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (contentOrigin) ...[
            group(DeskTexts.fromRequest),
            subject,
            publicKey,
            group(DeskTexts.fromIssuer),
            issuer,
            serial,
            LabelledValues(DeskTexts.validity, [
              CertificateTexts.from(
                CertificateTexts.time(certificate.validFrom),
              ),
              CertificateTexts.until(
                CertificateTexts.time(certificate.validUntil),
              ),
            ]),
            markedCa,
          ] else ...[
            subject,
            if (showsPublicKey) publicKey,
            issuer,
            serial,
            markedCa,
            field(
              DeskTexts.names,
              names == null || names.isEmpty
                  ? DeskTexts.none
                  : names.join(', '),
            ),
          ],
          AppButton.secondary(
            label: tampered ? DeskTexts.allGenuineFields : DeskTexts.allFields,
            onPressed: () =>
                showCertificate(context, certificate, company, gone: gone),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A button at its arrow, and what is still missing in its box.
class TriggerStep extends StatelessWidget {
  const TriggerStep({
    super.key,
    required this.label,
    required this.waiting,
    required this.icon,
    this.focusNode,
    required this.onPressed,
  });

  final FocusNode? focusNode;
  final String label;
  final String? waiting;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      AppButton.secondary(
        label: label,
        icon: icon,
        focusNode: focusNode,
        onPressed: onPressed,
      ),
      if (waiting case final waiting?) Text(waiting),
    ],
  );
}

/// Moves a result a short way from where it comes, in a few hard steps; not at
/// all with reduced motion.
class Arriving extends StatelessWidget {
  const Arriving({super.key, required this.wide, required this.child});

  final bool wide;
  final Widget child;

  static const _way = 24.0;
  static const _steps = 4;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 240),
      builder: (context, left, child) {
        final step = (left * _steps).ceil() / _steps * _way;
        return Transform.translate(
          offset: wide ? Offset(-step, 0) : Offset(0, -step),
          child: child,
        );
      },
      child: child,
    );
  }
}

const _short = 16;

String _shortened(String value) =>
    value.length <= _short ? value : '${value.substring(0, _short)}…';

/// A value on a screen field, shortened until clicked.
class ValueField extends StatefulWidget {
  const ValueField({super.key, required this.value});

  final String value;

  @override
  State<ValueField> createState() => _ValueState();
}

class _ValueState extends State<ValueField> {
  bool _whole = false;

  @override
  Widget build(BuildContext context) {
    final long = widget.value.length > _short;
    final text = _whole ? widget.value : _shortened(widget.value);
    final field = ScreenField(child: Text(text));
    if (!long) return field;
    return Tooltip(
      message: _whole ? DeskTexts.showLess : DeskTexts.showAll,
      child: Pressable(
        onPressed: () => setState(() => _whole = !_whole),
        builder: (context, {required hovered, required pressed}) => field,
      ),
    );
  }
}

/// What the key makes of the signature.
class OpenedValue extends StatelessWidget {
  const OpenedValue({super.key, required this.digest, required this.raw});

  /// Null if the key doesn't fit.
  final String? digest;

  /// Everything that came out.
  final String raw;

  @override
  Widget build(BuildContext context) => switch (digest) {
    final digest? => ValueField(value: digest),
    null => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        ScreenField(child: Text(_shortened(raw))),
        const Text(DeskTexts.unreadable),
      ],
    ),
  };
}

/// Both digests one below the other. Differing characters stand out and carry a
/// sign below, so that colour is not all that shows them.
class DigestComparison extends StatefulWidget {
  const DigestComparison({
    super.key,
    required this.content,
    required this.signature,
    required this.matches,
  });

  /// The digest of the content.
  final String content;

  /// Null if nothing readable came out of the signature.
  final String? signature;
  final bool matches;

  @override
  State<DigestComparison> createState() => _DigestComparisonState();
}

class _DigestComparisonState extends State<DigestComparison> {
  bool _whole = false;

  /// Characters that stay together when the lines wrap.
  static const _group = 4;

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final signature = widget.signature;
    final word = widget.matches ? DeskTexts.same : DeskTexts.different;
    return WorkbenchBox(
      title: DeskTexts.compare,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (signature != null) ...[
            const Text(DeskTexts.compareHint),
            _lines(content, signature),
            if (content.length > _short)
              AppButton.secondary(
                label: _whole ? DeskTexts.showLess : DeskTexts.showAll,
                onPressed: () => setState(() => _whole = !_whole),
              ),
          ],
          CapsText(word, style: AppText.of(context).number),
        ],
      ),
    );
  }

  Widget _lines(String content, String signature) {
    final length = max(content.length, signature.length);
    final shown = _whole ? length : min(length, _short);
    String at(String value, int i) => i < value.length ? value[i] : ' ';
    Widget group(int start) {
      final end = min(start + _group, shown);
      final differs = [
        for (var i = start; i < end; i++) at(content, i) != at(signature, i),
      ];
      TextSpan line(String value) => TextSpan(
        children: [
          for (var i = start; i < end; i++)
            TextSpan(
              text: at(value, i),
              style: differs[i - start]
                  ? const TextStyle(
                      color: Palette.ink,
                      backgroundColor: Palette.amber,
                    )
                  : null,
            ),
        ],
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(line(content)),
          Text.rich(line(signature)),
          Text([for (final d in differs) d ? '^' : ' '].join()),
        ],
      );
    }

    return Semantics(
      label: DeskTexts.compared(
        _whole ? content : _shortened(content),
        _whole ? signature : _shortened(signature),
      ),
      excludeSemantics: true,
      child: ScreenField(
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var start = 0; start < shown; start += _group) group(start),
            if (!_whole && length > _short) const Text('…'),
          ],
        ),
      ),
    );
  }
}
