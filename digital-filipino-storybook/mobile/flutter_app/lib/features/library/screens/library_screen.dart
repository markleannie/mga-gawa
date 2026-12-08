import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/database/app_database.dart' as db;
import '../../../shared/widgets/story_card.dart';
import '../../../shared/widgets/content_frame.dart';
import '../providers/library_provider.dart';

Future<void> _openStory(BuildContext context, int storyId) async {
  await context.push<void>('/story/$storyId');
  if (context.mounted) await context.read<LibraryProvider>().load();
}

Future<void> _saveLibraryChange(
    BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Hindi na-save ang pagbabago. Subukan muli.'),
      ));
    }
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 4, vsync: this);
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController.addListener(() {
      if (_activeTab != _tabController.index) {
        setState(() => _activeTab = _tabController.index);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<LibraryProvider>();
      if (!provider.isLoading) provider.load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aking aklatan'),
        centerTitle: true,
        bottom: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pagbasa'),
            Tab(text: 'Bookmark'),
            Tab(text: 'Koleksyon'),
            Tab(text: 'Offline'),
          ],
        ),
      ),
      body: ContentFrame(
          child: provider.isLoading && provider.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : provider.errorMessage != null
                  ? _LibraryMessage(
                      icon: Icons.error_outline_rounded,
                      title: 'May problema',
                      body: provider.errorMessage!,
                      actionLabel: 'Subukan muli',
                      onAction: provider.load,
                    )
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _ReadingTab(provider: provider),
                        _BookmarksTab(provider: provider),
                        _CollectionsTab(provider: provider),
                        _OfflineTab(provider: provider),
                      ],
                    )),
      floatingActionButton: _activeTab == 2
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateCollectionDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Bagong koleksyon'),
            )
          : null,
    );
  }

  Future<void> _showCreateCollectionDialog(BuildContext context) async {
    final provider = context.read<LibraryProvider>();
    final draft = await showDialog<_CollectionDraft>(
      context: context,
      builder: (_) => const _CreateCollectionDialog(),
    );
    if (draft == null || !context.mounted) return;
    try {
      await provider.createCollection(
          name: draft.name, description: draft.description, emoji: draft.emoji);
      if (!context.mounted) return;
      _tabController.animateTo(2);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Nagawa ang koleksyon.'),
      ));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Hindi nagawa ang koleksyon. Subukan muli.'),
      ));
    }
  }
}

class _CollectionDraft {
  const _CollectionDraft(this.name, this.description, this.emoji);
  final String name;
  final String description;
  final String emoji;
}

class _CreateCollectionDialog extends StatefulWidget {
  const _CreateCollectionDialog();
  @override
  State<_CreateCollectionDialog> createState() =>
      _CreateCollectionDialogState();
}

class _CreateCollectionDialogState extends State<_CreateCollectionDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _emoji = '📚';

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Bagong koleksyon'),
        content: SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 4, children: [
              for (final emoji in const ['📚', '⭐', '🌙', '🦜', '🌱', '🎨'])
                IconButton(
                  tooltip: 'Simbolo ng koleksyon: $emoji',
                  onPressed: () => setState(() => _emoji = emoji),
                  style: IconButton.styleFrom(
                      backgroundColor: _emoji == emoji
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null),
                  icon: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
                controller: _name,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    labelText: 'Pangalan', hintText: 'Mga Paborito Ko')),
            const SizedBox(height: 12),
            TextField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    labelText: 'Paglalarawan (opsyonal)')),
          ],
        )),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kanselahin')),
          FilledButton(
              onPressed: _name.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_CollectionDraft(
                      _name.text.trim(), _description.text.trim(), _emoji)),
              child: const Text('I-save')),
        ],
      );
}

class _ReadingTab extends StatelessWidget {
  const _ReadingTab({required this.provider});

  final LibraryProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (provider.inProgress.isEmpty && provider.finished.isEmpty) {
      return _LibraryMessage(
        icon: Icons.menu_book_rounded,
        title: 'Wala pang binabasa',
        body: 'Kapag nagbukas ka ng kuwento, lalabas dito ang iyong progress.',
        actionLabel: 'Tuklasin ang mga kuwento',
        onAction: () => context.go('/discover'),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          if (provider.inProgress.isNotEmpty) ...[
            _SectionTitle(
              title: 'Kasalukuyang binabasa',
              count: provider.inProgress.length,
            ),
            for (final entry in provider.inProgress)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryCard(
                  story: entry.story,
                  variant: StoryCardVariant.horizontal,
                  showProgress: true,
                  progress: entry.fraction,
                  onTap: () => _openStory(context, entry.story.id),
                ),
              ),
            const SizedBox(height: 8),
          ],
          if (provider.finished.isNotEmpty) ...[
            _SectionTitle(
              title: 'Tapos nang basahin',
              count: provider.finished.length,
            ),
            for (final entry in provider.finished)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_rounded, size: 20),
                    title: Text(
                      entry.story.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${entry.story.category} • ${entry.story.estimatedReadingMinutes} min',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openStory(context, entry.story.id),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({required this.provider});

  final LibraryProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.bookmarks.isEmpty) {
      return _LibraryMessage(
        icon: Icons.bookmark_border_rounded,
        title: 'Walang bookmark',
        body: 'I-tap ang bookmark sa isang kuwento para mabasa mo ito ulit.',
        actionLabel: 'Tuklasin ang mga kuwento',
        onAction: () => context.go('/discover'),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          for (final story in provider.bookmarks)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StoryCard(
                story: story,
                variant: StoryCardVariant.horizontal,
                showBookmark: true,
                onBookmark: () => _saveLibraryChange(
                    context, () => provider.toggleBookmark(story.id)),
                onTap: () => _openStory(context, story.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _OfflineTab extends StatelessWidget {
  const _OfflineTab({required this.provider});
  final LibraryProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.offlineStories.isEmpty) {
      return const _LibraryMessage(
          icon: Icons.download_done_rounded,
          title: 'Wala pang kuwento sa device',
          body: 'Lalabas dito ang mga kuwentong kasama sa app.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: provider.offlineStories.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.offline_pin_rounded,
                  color: Theme.of(context).colorScheme.primary),
              title: const Text('Handa kahit walang internet'),
              subtitle: Text(
                  '${provider.offlineStories.length} kuwento ang kasama sa app at nasa device na ito.'),
            ),
          );
        }
        final story = provider.offlineStories[index - 1];
        return StoryCard(
            story: story,
            variant: StoryCardVariant.compact,
            onTap: () => _openStory(context, story.id));
      },
    );
  }
}

class _CollectionsTab extends StatelessWidget {
  const _CollectionsTab({required this.provider});

  final LibraryProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.collections.isEmpty) {
      return _LibraryMessage(
        icon: Icons.collections_bookmark_rounded,
        title: 'Walang koleksyon',
        body: 'Gumawa ng koleksyon para pumili ng mga kuwento na gusto mo.',
        actionLabel: 'Gumawa ng koleksyon',
        onAction: () => _saveLibraryChange(
            context,
            () =>
                provider.createCollection(name: 'Mga Paborito Ko', emoji: '⭐')),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          for (final entry in provider.collections)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CollectionTile(entry: entry, provider: provider),
            ),
        ],
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.entry, required this.provider});

  final CollectionWithStories entry;
  final LibraryProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db.Collection collection = entry.collection;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Text(collection.emoji, style: const TextStyle(fontSize: 24)),
          title: Text(
            collection.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            collection.description.isEmpty
                ? '${entry.stories.length} kuwento'
                : collection.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: 'Burahin ang koleksyon',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _selectStories(context),
                  icon: const Icon(Icons.playlist_add_rounded),
                  label: const Text('Pumili ng kuwento'),
                ),
              ),
            ),
            if (entry.stories.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Wala pang kuwento sa koleksyong ito.'),
                ),
              )
            else
              for (final story in entry.stories)
                ListTile(
                  dense: true,
                  title: Text(story.title),
                  trailing: IconButton(
                    tooltip: 'Alisin',
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    onPressed: () => _saveLibraryChange(
                        context,
                        () => provider.removeFromCollection(
                              collectionId: collection.id,
                              storyId: story.id,
                            )),
                  ),
                  onTap: () => _openStory(context, story.id),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStories(BuildContext context) async {
    final selected = entry.stories.map((story) => story.id).toSet();
    final catalogue = provider.offlineStories;
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
            child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .7,
          child: Column(children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text('Pumili ng kuwento',
                    style: Theme.of(context).textTheme.titleLarge)),
            Expanded(
                child: ListView.builder(
              itemCount: catalogue.length,
              itemBuilder: (context, index) {
                final story = catalogue[index];
                return CheckboxListTile(
                  title: Text(story.title),
                  value: selected.contains(story.id),
                  onChanged: busy
                      ? null
                      : (value) async {
                          setSheetState(() => busy = true);
                          try {
                            if (value == true) {
                              await provider.addToCollection(
                                  collectionId: entry.collection.id,
                                  storyId: story.id);
                              selected.add(story.id);
                            } else {
                              await provider.removeFromCollection(
                                  collectionId: entry.collection.id,
                                  storyId: story.id);
                              selected.remove(story.id);
                            }
                          } catch (_) {
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Hindi na-save ang koleksyon. Subukan muli.')));
                            }
                          } finally {
                            if (sheetContext.mounted) {
                              setSheetState(() => busy = false);
                            }
                          }
                        },
                );
              },
            )),
          ]),
        )),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Burahin ang koleksyon?'),
        content: Text(
          'Aalisin ang "${entry.collection.name}". Hindi maaapektuhan ang '
          'mga kuwento, lamang ang koleksyon.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Kanselahin'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Burahin'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _saveLibraryChange(
          context, () => provider.deleteCollection(entry.collection.id));
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            '$count',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final FutureOr<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
