import 'package:trustnet_shared/trustnet_shared.dart'
    show RefusalReason, RejectionReason;

import 'explanations.dart';
import 'refusal_reasons.dart';

/// The right verdict on a legitimate request.
const issueText = 'ausstellen';

/// The right verdict on a request that is an attack.
String refuseText(Iterable<RefusalReason> reasons) =>
    'ablehnen (${reasons.map(refusalReasonText).join(' oder ')})';

/// The right verdict on a flawless certificate.
const trustText = 'vertrauen';

/// The right verdict on a faulty certificate; without [reasons] if any is
/// right.
String rejectText(Iterable<RejectionReason> reasons) => reasons.isEmpty
    ? 'abweisen'
    : 'abweisen (${reasons.map(rejectionReasonText).join(' oder ')})';

/// Leads the explanation of a case nobody judged in time.
const expiredText = 'Die Frist ist abgelaufen, bevor ihr geurteilt habt.';

/// What the projection calls faulty certificates of pupils' companies.
const issuingErrorName = 'Ausstellungsfehler';

/// Why a chain ends without the trust anchor (Spielregeln §13.5).
String missingAnchorText({required bool selfSigned, required String issuer}) =>
    selfSigned
    ? 'selbst signiert'
    : 'Aussteller $issuer steht nicht im Verzeichnis';
