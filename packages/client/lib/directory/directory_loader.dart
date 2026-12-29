import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../company/company_model.dart';
import '../company/company_texts.dart';
import '../company/desk/desk_texts.dart';
import '../server/api_client.dart';
import '../theme/theme.dart';

/// Fetches the directory as it is now, for a choice made from it.
class DirectoryLoader extends StatefulWidget {
  const DirectoryLoader({
    super.key,
    required this.company,
    required this.builder,
  });

  final CompanyModel company;
  final Widget Function(DirectoryView directory) builder;

  @override
  State<DirectoryLoader> createState() => _DirectoryLoaderState();
}

class _DirectoryLoaderState extends State<DirectoryLoader> {
  late Future<DirectoryView> _directory = widget.company.directory();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _directory,
    builder: (context, snapshot) => switch (snapshot) {
      AsyncSnapshot(connectionState: ConnectionState.waiting) => const Text(
        DeskTexts.loading,
      ),
      AsyncSnapshot(:final data?) => widget.builder(data),
      AsyncSnapshot(:final error) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          InlineMessage.error(
            CompanyTexts.failure(
              error is ApiException ? error : const NoConnectionException(),
            ),
          ),
          AppButton.secondary(
            label: DeskTexts.retry,
            onPressed: () => setState(() {
              _directory = widget.company.directory();
            }),
          ),
        ],
      ),
    },
  );
}
