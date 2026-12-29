import 'package:trustnet_shared/trustnet_shared.dart' show Decision;

/// The right thing to do about an urgent notice (Katalog S1).
const revokeText = 'sperren und Sperrliste veröffentlichen';

/// What has become of a stolen certificate up to the end of a round (Katalog
/// S1). [revokedAfter] is null if it was not revoked by then. [uses] counts the
/// companies that trusted it before, [laterUses] those that did when a later
/// list lacked it again. [warned] rejected it because of the list; [trusted]
/// says whether anybody else trusted it after the theft.
List<String> noticeExplanation({
  required Duration? revokedAfter,
  required int uses,
  required int laterUses,
  required int warned,
  required bool trusted,
}) {
  if (revokedAfter == null) {
    return [
      'Das Zertifikat wurde bis Rundenende nicht gesperrt.',
      if (uses > 0) _usedText('In der Zwischenzeit', uses),
    ];
  }
  final time = _clockText(revokedAfter);
  return [
    if (uses > 0)
      'Eure Sperrliste kam nach $time. '
          '${_usedText('In der Zwischenzeit', uses)}'
    else ...[
      'Gesperrt nach $time.',
      if (warned > 0)
        '$warned ${warned == 1 ? 'Firma hat' : 'Firmen haben'} es dank eurer '
            'Sperrliste abgewiesen.'
      else if (laterUses == 0 && !trusted)
        'Niemand ist auf das gestohlene Zertifikat hereingefallen.',
    ],
    if (laterUses > 0)
      'Eine spätere Sperrliste enthielt die Seriennummer nicht mehr. '
          '${_usedText('Seither', laterUses)}',
  ];
}

String _usedText(String when, int uses) =>
    '$when wurde das gestohlene Zertifikat $uses-mal benutzt. Die prüfenden '
    'Firmen konnten das nicht erkennen.';

/// As the clocks of the client show it.
String _clockText(Duration duration) {
  String two(int number) => '$number'.padLeft(2, '0');
  return '${two(duration.inMinutes)}:${two(duration.inSeconds % 60)}';
}

/// What the examiner of a stolen certificate of the [company] is told (Katalog
/// S3). [revoked] says whether its number was on the list, if the company
/// [hasList] at all. [decision] is null if there was none in time.
String stolenExplanation(
  String company, {
  required bool revoked,
  required bool hasList,
  required Decision? decision,
}) => switch ((revoked, decision)) {
  (true, Decision.reject) =>
    'Richtig: Dieses Zertifikat war gestohlen, und $company hatte es '
        'rechtzeitig gesperrt.',
  (true, _) =>
    'Dieses Zertifikat stand auf der Sperrliste von $company. Der Schlüssel '
        'dazu war gestohlen.',
  (false, Decision.trust) when hasList =>
    'Dieses Zertifikat war gestohlen. Du konntest es nicht erkennen, weil '
        'seine Seriennummer nicht auf der Sperrliste von $company stand.',
  (false, Decision.trust) =>
    'Dieses Zertifikat war gestohlen. Du konntest es nicht erkennen, weil '
        '$company ihre Sperrliste noch nicht veröffentlicht hatte.',
  (false, _) =>
    'Zu diesem Zeitpunkt sprach nichts gegen das Zertifikat. Dass es gestohlen '
        'war, stellte sich erst später heraus.',
};
