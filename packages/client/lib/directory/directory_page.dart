import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../certificate/certificate_actions.dart';
import '../certificate/certificate_texts.dart';
import '../company/company_model.dart';
import '../files/download.dart';
import '../revocation/revocation_list_view.dart';
import '../services.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/close_when.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'directory_texts.dart';

/// The public directory (Bildschirme.md §2.12), above the view it was opened
/// from, which keeps what was entered there.
class DirectoryPage extends WatchingWidget {
  const DirectoryPage({super.key, required this.company});

  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    final feed = createOnce(
      () => newFeed<DirectoryView>(fetch: company.directory)..start(),
      dispose: (feed) => feed.dispose(),
    );
    watch(feed);
    // Without a company there is nothing to return to but the joining screen.
    closeRouteWhen(company, (company) => !company.joined);
    void close() => Navigator.of(context).pop();
    final directory = feed.data;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: TopAlignedPage(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (feed.connectionLost) const ConnectionLost(),
            Bevel(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                children: [
                  AppButton(
                    label: DirectoryTexts.close,
                    autofocus: true,
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ],
        ),
        child: directory == null
            ? const AppWindow(
                title: DirectoryTexts.title,
                child: Text(DirectoryTexts.loading),
              )
            : _Directory(company: company, directory: directory),
      ),
    );
  }
}

class _Directory extends StatelessWidget {
  const _Directory({required this.company, required this.directory});

  final CompanyModel company;

  final DirectoryView directory;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      AppWindow(
        title: DirectoryTexts.title,
        child: _Entry(
          company: company,
          name: DirectoryTexts.root,
          certificate: directory.root,
          fileName: rootFileName,
        ),
      ),
      AppWindow(
        title: DirectoryTexts.companies,
        child: directory.companies.isEmpty
            ? const Text(DirectoryTexts.noCompanies)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  for (final entry in directory.companies)
                    _Entry(
                      key: ValueKey(entry.namespace),
                      company: company,
                      name: entry.name,
                      namespace: entry.namespace,
                      own: entry.own,
                      certificate: entry.certificate,
                      fileName: caFileName(entry.namespace),
                      revocation: directory.showsRevocationLists
                          ? _Revocation(entry.name, entry.revocationList)
                          : null,
                    ),
                ],
              ),
      ),
    ],
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    super.key,
    required this.company,
    required this.name,
    required this.certificate,
    required this.fileName,
    this.namespace,
    this.own = false,
    this.revocation,
  });

  /// What the company has published; only for companies and from round 4 on.
  final Widget? revocation;

  final CompanyModel company;
  final String name;
  final String? namespace;
  final bool own;
  final CertificateDetails certificate;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: PaperSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            CopyableArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.number),
                  if (own) const Text(DirectoryTexts.own),
                  if (namespace case final namespace?)
                    Text(namespace, style: text.data),
                  const Text(DirectoryTexts.fingerprint),
                  Text(certificate.fingerprint, style: text.data),
                ],
              ),
            ),
            CertificateActions(
              certificate: certificate,
              fileName: fileName,
              downloadLabel: DirectoryTexts.download,
              company: company,
            ),
            ?revocation,
          ],
        ),
      ),
    );
  }
}

/// The time of a company's revocation list; its numbers on demand.
class _Revocation extends StatefulWidget {
  const _Revocation(this.company, this.list);

  final String company;

  final PublishedRevocationList? list;

  @override
  State<_Revocation> createState() => _RevocationState();
}

class _RevocationState extends State<_Revocation> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final list = widget.list;
    if (list == null) {
      return const Text(
        '${DirectoryTexts.revocationList}: '
        '${DirectoryTexts.noRevocationList}',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (!_open)
          Text(
            '${DirectoryTexts.revocationList}: '
            '${DirectoryTexts.publishedAt(CertificateTexts.time(list.publishedAt))}',
          ),
        MergeSemantics(
          child: Semantics(
            expanded: _open,
            child: AppButton.secondary(
              label: _open
                  ? DirectoryTexts.hideRevocationList
                  : DirectoryTexts.revocationList,
              semanticLabel: _open
                  ? DirectoryTexts.hideRevocationListOf(widget.company)
                  : DirectoryTexts.revocationListOf(widget.company),
              icon: _open ? Icons.expand_less : Icons.expand_more,
              onPressed: () => setState(() => _open = !_open),
            ),
          ),
        ),
        if (_open) RevocationListView(list: list),
      ],
    );
  }
}
