import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/search_bar.dart';
import '../../../shared/widgets/story_card.dart';
import '../../../shared/widgets/content_frame.dart';
import '../../stories/data/story_repository.dart';
import '../../stories/models/story.dart';
import '../providers/discover_provider.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, this.initialCategorySlug});

  /// Set when navigating from a Home category chip.
  final String? initialCategorySlug;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();
  DiscoverProvider? _provider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<DiscoverProvider>();
    if (_provider == provider) return;
    _provider?.removeListener(_syncQuery);
    _provider = provider;
    provider.addListener(_syncQuery);
    _syncQuery();
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategorySlug != widget.initialCategorySlug) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _provider?.load(categorySlug: widget.initialCategorySlug);
        }
      });
    }
  }

  void _syncQuery() {
    final query = _provider!.query;
    // Do not reset selection/composition on ordinary keystrokes.
    if (_searchController.text == query) return;
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<DiscoverProvider>()
          .load(categorySlug: widget.initialCategorySlug);
    });
  }

  @override
  void dispose() {
    _provider?.removeListener(_syncQuery);
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    context.read<DiscoverProvider>().searchDebounced(value);
  }

  void _showReadingFilters() {
    final provider = context.read<DiscoverProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: Consumer<DiscoverProvider>(
            builder: (context, filters, _) => SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24, 8, 24,
                        24 + MediaQuery.viewInsetsOf(context).bottom),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pumili ng babasahin',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 16),
                          const Text('Antas ng pagbasa'),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: filters.difficulty,
                            hint: const Text('Anumang antas'),
                            items: [
                              const DropdownMenuItem<String>(
                                  value: null, child: Text('Anumang antas')),
                              for (final level in {
                                ...filters.difficulties,
                                if (filters.difficulty != null)
                                  filters.difficulty!
                              })
                                DropdownMenuItem(
                                    value: level, child: Text(level)),
                            ],
                            onChanged: (value) => filters.setReadingFilters(
                                difficulty: value,
                                maxMinutes: filters.maxMinutes),
                          ),
                          const SizedBox(height: 16),
                          const Text('Haba ng pagbasa'),
                          DropdownButton<int>(
                            isExpanded: true,
                            value: filters.maxMinutes,
                            hint: const Text('Anumang haba'),
                            items: const [
                              DropdownMenuItem<int>(
                                  value: null, child: Text('Anumang haba')),
                              DropdownMenuItem(
                                  value: 5, child: Text('Hanggang 5 minuto')),
                              DropdownMenuItem(
                                  value: 10, child: Text('Hanggang 10 minuto')),
                              DropdownMenuItem(
                                  value: 15, child: Text('Hanggang 15 minuto')),
                            ],
                            onChanged: (value) => filters.setReadingFilters(
                                difficulty: filters.difficulty,
                                maxMinutes: value),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                              onPressed: () => filters.setReadingFilters(),
                              child: const Text('Alisin ang antas at haba')),
                          FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                  'Ipakita ang ${filters.resultCount} kuwento')),
                        ]),
                  ),
                )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DiscoverProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tuklasin'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Antas at haba ng pagbasa',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showReadingFilters,
          ),
          if (provider.hasFilters)
            IconButton(
              tooltip: 'Alisin ang mga filter',
              onPressed: () {
                _searchController.clear();
                context.read<DiscoverProvider>().clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off_rounded),
            ),
        ],
      ),
      body: ContentFrame(
          child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SearchBarWidget(
              controller: _searchController,
              padding: EdgeInsets.zero,
              hintText: 'Maghanap ng kuwento...',
              onChanged: _onQueryChanged,
              onSubmitted: (value) =>
                  context.read<DiscoverProvider>().search(value),
            ),
          ),
          if (provider.categories.isNotEmpty)
            SizedBox(
              height: (MediaQuery.textScalerOf(context).scale(14) * 1.5 + 24)
                  .clamp(48.0, double.infinity),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CategoryChip(
                      label: 'Lahat',
                      selected: provider.categorySlug == null,
                      onTap: () => provider.selectCategory(null),
                    ),
                  ),
                  for (final CategorySummary category in provider.categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CategoryChip(
                        label: '${category.name} (${category.storyCount})',
                        selected: provider.categorySlug == category.slug,
                        onTap: () => context
                            .read<DiscoverProvider>()
                            .selectCategory(category.slug),
                      ),
                    ),
                ],
              ),
            ),
          if (provider.isLoading && provider.results.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.refresh,
              child: _Results(provider: provider),
            ),
          ),
        ],
      )),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.provider});

  final DiscoverProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (provider.isLoading && provider.results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _MessageState(
              icon: Icons.error_outline_rounded,
              title: 'May problema',
              body: provider.errorMessage!,
              actionLabel: 'Subukan muli',
              onAction: provider.refresh,
            )
          ]);
    }

    if (provider.results.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.15),
          _MessageState(
            icon: Icons.search_off_rounded,
            title: 'Walang nahanap',
            body: provider.hasFilters
                ? 'Subukan ang ibang salita, antas, haba, o kategorya.'
                : 'Wala pang kuwento sa library.',
            actionLabel: provider.hasFilters ? 'Alisin ang filter' : null,
            onAction: provider.hasFilters ? provider.clearFilters : null,
          ),
        ],
      );
    }

    if (provider.hasFilters) {
      return _FilteredList(
        stories: provider.results,
        countLabel: '${provider.resultCount} kuwento',
      );
    }

    final recommendedIds =
        provider.recommended.map((story) => story.id).toSet();
    final remaining = provider.results
        .where((story) => !recommendedIds.contains(story.id))
        .toList();
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Mga mungkahi',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            // 140 wide cover at 3:4 plus two title lines and the category label.
            height: StoryCard.verticalRailHeight(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.recommended.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final story = provider.recommended[index];
                return StoryCard(
                  story: story,
                  variant: StoryCardVariant.vertical,
                  onTap: () => context.push('/story/${story.id}'),
                );
              },
            ),
          ),
        ),
        if (remaining.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Iba pang kuwento (${remaining.length})',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: remaining.length,
            itemBuilder: (context, index) {
              final story = remaining[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryCard(
                  story: story,
                  variant: StoryCardVariant.horizontal,
                  onTap: () => context.push('/story/${story.id}'),
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _FilteredList extends StatelessWidget {
  const _FilteredList({required this.stories, required this.countLabel});

  final List<Story> stories;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: stories.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                countLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ));
        }
        final story = stories[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: StoryCard(
            story: story,
            variant: StoryCardVariant.horizontal,
            onTap: () => context.push('/story/${story.id}'),
          ),
        );
      },
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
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
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            title,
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
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
