import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';
import 'desk.dart';
import 'directory.dart';
import 'side_task.dart';

part 'settlement.mapper.dart';

/// Everything in this file gives solutions away. The server sends it only
/// where the rules resolve a case: after a briefing case, in a complaint and
/// from the settlement on (Architektur §8).

/// The order issued for a round (Katalog §4).
@MappableClass()
class Briefing with BriefingMappable {
  const Briefing({
    required this.round,
    required this.topic,
    required this.principle,
    required this.sections,
  });

  final int round;
  final String topic;

  /// The rule in one sentence.
  final String principle;
  final List<BriefingSection> sections;
}

/// The company has read the briefings up to and including [round].
@MappableClass()
class ConfirmBriefingsRequest with ConfirmBriefingsRequestMappable {
  const ConfirmBriefingsRequest(this.round);

  final int round;
}

@MappableClass()
class BriefingSection with BriefingSectionMappable {
  const BriefingSection({required this.heading, required this.text});

  final String heading;
  final String text;
}

/// Where a certificate of a [ChainPicture] comes from.
@MappableEnum()
enum ChainOrigin { presented, sentAlong, directory }

/// The way from a presented certificate to the trust anchor (Spielregeln
/// §13.5).
@MappableClass()
class ChainPicture with ChainPictureMappable {
  const ChainPicture({required this.boxes, required this.missingAnchor});

  /// From the presented certificate towards the anchor. The last one is the
  /// TrustNet Root unless there is a [missingAnchor].
  final List<ChainBox> boxes;

  /// Why the chain does not end at the TrustNet Root; in German. Null if it
  /// does.
  final String? missingAnchor;
}

@MappableClass()
class ChainBox with ChainBoxMappable {
  const ChainBox({
    required this.certificate,
    required this.name,
    required this.origin,
    required this.signatureMatches,
    required this.defects,
  });

  final CertificateDetails certificate;

  /// The common name of the holder.
  final String name;
  final ChainOrigin origin;

  /// Whether the signature matches the key of the next box; null for the last.
  final bool? signatureMatches;

  /// What is wrong with this certificate; in German. Empty in all boxes of a
  /// flawless one.
  final List<String> defects;
}

/// A field of the certificate view that decides a case.
@MappableEnum()
enum CertificateField {
  subject,
  issuer,
  serialNumber,
  validity,
  subjectAltNames,
  basicConstraints,
  keyUsage,
  extendedKeyUsage,
  fingerprint,
}

/// Why a case was to be judged as it was.
@MappableClass()
class CaseResolution with CaseResolutionMappable {
  const CaseResolution({
    required this.rightVerdict,
    required this.explanation,
    this.certificate,
    this.highlighted = const {},
    this.chain,
    this.csr,
    this.revocationList,
  });

  /// With the right reasons; in German, e.g. "abweisen (Kette führt nicht zur
  /// TrustNet Root)".
  final String rightVerdict;

  /// From the server's catalog; in German.
  final List<String> explanation;

  /// The certificate in question; null if there is none.
  final CertificateDetails? certificate;

  /// The fields of [certificate], or else of [csr], that decide the case.
  final Set<CertificateField> highlighted;

  /// Only for cases at the gate and complaints.
  final ChainPicture? chain;

  /// Of a request that was to be refused.
  final CsrContent? csr;

  /// The issuer's as it was at the verdict, where it decides the case.
  final PublishedRevocationList? revocationList;
}

/// What a company made of a case.
@MappableEnum()
enum Verdict {
  issued,
  refused,
  trusted,
  rejected,

  /// Only for an urgent notice: the published list has the serial number.
  revoked,
  expired,
}

@MappableEnum()
enum Desk { counter, gate }

/// A briefing case that has been judged and is being explained (Spielregeln
/// §7).
@MappableClass()
class JudgedBriefing with JudgedBriefingMappable {
  const JudgedBriefing({
    required this.id,
    required this.subject,
    required this.verdict,
    required this.reason,
    this.refusalReason,
    required this.right,
    required this.resolution,
    required this.checklist,
  });

  final String id;

  /// As [SettledCase.subject].
  final String subject;
  final Verdict verdict;
  final RejectionReason? reason;

  /// Only for [Verdict.refused].
  final RefusalReason? refusalReason;
  final bool right;
  final CaseResolution resolution;

  /// The checklist with its result for the certificate the company has issued;
  /// empty at the gate and for a request that was to be refused.
  final List<ChecklistItem> checklist;
}

/// Closes a [JudgedBriefing]; its place is then filled again.
@MappableClass()
class CloseBriefingRequest with CloseBriefingRequestMappable {
  const CloseBriefingRequest(this.caseId);

  final String caseId;
}

@MappableClass()
class ChecklistItem with ChecklistItemMappable {
  const ChecklistItem({required this.text, required this.passed});

  /// What is checked; in German.
  final String text;
  final bool passed;
}

/// One round of a company after its end (Bildschirme §2.14).
@MappableClass()
class RoundSettlement with RoundSettlementMappable {
  const RoundSettlement({
    required this.round,
    required this.topic,
    required this.points,
    required this.total,
    required this.rank,
    required this.companyCount,
    required this.trustBefore,
    required this.trustAfter,
    required this.cases,
    required this.ownCertificates,
    this.hints,
    this.sideTask,
  });

  final int round;
  final String topic;

  /// Won or lost in this round, and the score after it.
  final int points;
  final int total;
  final int rank;

  /// How many companies [rank] is counted among.
  final int companyCount;
  final int trustBefore;
  final int trustAfter;

  /// In the order in which they were closed.
  final List<SettledCase> cases;
  final OwnCertificates ownCertificates;

  /// Null if none was bought.
  final BoughtHints? hints;

  /// Null if the company got none in this round; never open.
  final SideTaskView? sideTask;
}

@MappableClass()
class BoughtHints with BoughtHintsMappable {
  const BoughtHints({required this.count, required this.points});

  final int count;

  /// What they cost, as a negative number.
  final int points;
}

@MappableClass()
class SettledCase with SettledCaseMappable {
  const SettledCase({
    required this.id,
    required this.desk,
    required this.briefing,
    required this.complaint,
    this.notice = false,
    required this.subject,
    required this.verdict,
    required this.reason,
    this.refusalReason,
    required this.right,
    required this.points,
    required this.damage,
    required this.resolution,
  });

  final String id;
  final Desk desk;

  /// Whether it was a briefing case, which does not count.
  final bool briefing;

  /// Whether it was a complaint; [verdict] is then the replacement.
  final bool complaint;

  /// Whether it was an urgent notice. [points] and [damage] then include what
  /// the use of the stolen certificate cost; a notice still open at the end of
  /// the round is [Verdict.expired].
  final bool notice;

  /// The host name it was about.
  final String subject;
  final Verdict verdict;
  final RejectionReason? reason;

  /// Only for [Verdict.refused].
  final RefusalReason? refusalReason;

  /// Whether the verdict was right, the reason aside. False if [verdict] is
  /// [Verdict.expired].
  final bool right;
  final int points;

  /// What it took from the network's trust, rounded; 0 for none.
  final int damage;
  final CaseResolution resolution;
}

/// What the other companies made of the certificates of this one in a round.
@MappableClass()
class OwnCertificates with OwnCertificatesMappable {
  const OwnCertificates({required this.trusted, required this.rejected});

  final int trusted;
  final int rejected;
}

/// All rounds a company has behind it. A repeated round appears twice.
@MappableClass()
class SettlementsView with SettlementsViewMappable {
  const SettlementsView({required this.rounds});

  /// The oldest first.
  final List<RoundSettlement> rounds;
}

/// What has become of the network after the last round (Spielregeln §9).
@MappableEnum()
enum ClassResult { stable, damaged, critical }

@MappableClass()
class RankedCompany with RankedCompanyMappable {
  const RankedCompany({
    required this.rank,
    required this.name,
    required this.points,
    required this.previousRank,
  });

  final int rank;
  final String name;
  final int points;

  /// Null after the first round.
  final int? previousRank;
}

@MappableClass()
class FinalStandings with FinalStandingsMappable {
  const FinalStandings({
    required this.result,
    required this.trust,
    required this.ranking,
  });

  final ClassResult result;
  final int trust;
  final List<RankedCompany> ranking;
}
