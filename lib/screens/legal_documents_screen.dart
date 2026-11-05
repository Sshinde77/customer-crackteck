import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

class LegalDocumentsScreen extends StatefulWidget {
  const LegalDocumentsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<LegalDocumentsScreen> createState() => _LegalDocumentsScreenState();
}

class _LegalDocumentsScreenState extends State<LegalDocumentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final Future<String> _documentFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _documentFuture = rootBundle.loadString('docs/privacy_policy_and_terms.md');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context).clamp(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.2,
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          title: const Text('Legal information'),
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.black54,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Privacy policy'),
              Tab(text: 'Terms & conditions'),
            ],
          ),
        ),
        body: FutureBuilder<String>(
          future: _documentFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return _ErrorState(onRetry: () => setState(() {}));
            }

            final document = snapshot.data!;
            return TabBarView(
              controller: _tabController,
              children: [
                _LegalDocument(
                  data: _section(document, '# Privacy Policy', '# Terms & Conditions'),
                  theme: theme,
                ),
                _LegalDocument(
                  data: _section(document, '# Terms & Conditions', null),
                  theme: theme,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _section(String document, String start, String? next) {
    final startIndex = document.indexOf(start);
    if (startIndex < 0) return document;
    final content = document.substring(startIndex);
    if (next == null) return content;
    final nextIndex = content.indexOf(next, start.length);
    return nextIndex < 0 ? content : content.substring(0, nextIndex);
  }
}

class _LegalDocument extends StatelessWidget {
  const _LegalDocument({required this.data, required this.theme});

  final String data;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[];
    for (final rawLine in data.split('\n')) {
      final line = rawLine.trimRight();
      if (line.trim().isEmpty) {
        sections.add(const SizedBox(height: 8));
      } else if (line == '---') {
        sections.add(Divider(color: Colors.grey.shade300, height: 24));
      } else if (line.startsWith('## ')) {
        sections.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Text(
            line.substring(3),
            style: theme.textTheme.titleLarge?.copyWith(
              color: const Color(0xFF14213D),
              fontWeight: FontWeight.w700,
            ),
          ),
        ));
      } else if (line.startsWith('# ')) {
        sections.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            line.substring(2),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ));
      } else if (line.startsWith('> ')) {
        sections.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            border: Border(left: BorderSide(color: AppColors.primary, width: 3)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            line.substring(2),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF455064),
              height: 1.5,
            ),
          ),
        ));
      } else if (line.startsWith('- ')) {
        sections.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 7, right: 8),
              child: Icon(Icons.circle, size: 6, color: AppColors.primary),
            ),
            Expanded(
              child: SelectableText(
                line.substring(2),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF455064),
                  height: 1.55,
                ),
              ),
            ),
          ],
        ));
      } else {
        sections.add(SelectableText(
          line,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF455064),
            height: 1.55,
          ),
        ));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: sections,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.description_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Legal information is unavailable right now.'),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
