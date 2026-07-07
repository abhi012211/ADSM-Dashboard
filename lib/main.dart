import 'package:flutter/material.dart';

void main() {
  runApp(const AdstacksApp());
}

class AdstacksApp extends StatelessWidget {
  const AdstacksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adstacks Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
        fontFamily: 'Arial',
        scaffoldBackgroundColor: AppColors.page,
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}

class MyApp extends AdstacksApp {
  const MyApp({super.key});
}

class AppColors {
  static const page = Color(0xFFF5F5F3);
  static const panel = Color(0xFF0F1E4A);
  static const panel2 = Color(0xFF132457);
  static const ink = Color(0xFF11111A);
  static const muted = Color(0xFF8B8A96);
  static const purple = Color(0xFF7A42F4);
  static const pink = Color(0xFFF06B86);
  static const softLavender = Color(0xFFE9EBFF);
  static const rightRail = Color(0xFF101E4A);
}

class DashboardState extends ChangeNotifier {
  String selectedMenu = 'Home';
  String searchQuery = '';
  bool workspacesExpanded = true;
  int selectedCalendarDay = 27;
  final Set<String> wishedEvents = <String>{};

  void selectMenu(String label) {
    selectedMenu = label;
    notifyListeners();
  }

  void updateSearch(String value) {
    searchQuery = value.trim();
    notifyListeners();
  }

  void toggleWorkspaces() {
    workspacesExpanded = !workspacesExpanded;
    notifyListeners();
  }

  void selectCalendarDay(int day) {
    selectedCalendarDay = day;
    notifyListeners();
  }

  void markWished(String title) {
    wishedEvents.add(title);
    notifyListeners();
  }
}

class DashboardScope extends InheritedNotifier<DashboardState> {
  const DashboardScope({
    super.key,
    required DashboardState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static DashboardState watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DashboardScope>();
    assert(scope != null, 'DashboardScope was not found in context.');
    return scope!.notifier!;
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardState _state = DashboardState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DashboardScope(
      notifier: _state,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          if (width < 720) {
            return const _MobileShell();
          }
          if (width < 1120) {
            return const _TabletShell();
          }
          return const _DesktopShell();
        },
      ),
    );
  }
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox(width: 292, child: Sidebar()),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: DashboardHeader(compact: false)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverList.list(
                      children: const [
                        HeroProjectCard(),
                        SizedBox(height: 14),
                        _ProjectCreatorGrid(twoColumns: true),
                        SizedBox(height: 16),
                        PerformanceCard(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 282, child: RightPanel()),
          ],
        ),
      ),
    );
  }
}

class _TabletShell extends StatelessWidget {
  const _TabletShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox(width: 238, child: Sidebar(compact: true)),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: DashboardHeader(compact: true)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    sliver: SliverList.list(
                      children: const [
                        HeroProjectCard(),
                        SizedBox(height: 14),
                        _ProjectCreatorGrid(twoColumns: false),
                        SizedBox(height: 14),
                        PerformanceCard(),
                        SizedBox(height: 14),
                        RightPanel(inline: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileShell extends StatelessWidget {
  const _MobileShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Drawer(width: 292, child: Sidebar()),
      appBar: AppBar(
        backgroundColor: AppColors.page,
        surfaceTintColor: AppColors.page,
        title: const Text('Home', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: const [
          _HeaderIcon(Icons.notifications_none_rounded, alert: true),
          SizedBox(width: 10),
          _Avatar(size: 34, emoji: '👨🏻', color: Color(0xFF24243A)),
          SizedBox(width: 14),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: DashboardHeader(compact: true, mobile: true)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
            sliver: SliverList.list(
              children: const [
                HeroProjectCard(),
                SizedBox(height: 14),
                _ProjectCreatorGrid(twoColumns: false),
                SizedBox(height: 14),
                PerformanceCard(),
                SizedBox(height: 14),
                RightPanel(inline: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(compact ? 18 : 26, 20, compact ? 18 : 26, 16),
              child: Column(
                children: [
                  const _Logo(),
                  const Divider(height: 26),
                  const _ProfileCard(),
                  const Divider(height: 30),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _NavItem(icon: Icons.home_rounded, label: 'Home', selected: dashboard.selectedMenu == 'Home', compact: compact),
                  _NavItem(icon: Icons.groups_2_outlined, label: 'Employees', selected: dashboard.selectedMenu == 'Employees', compact: compact),
                  _NavItem(icon: Icons.checklist_rounded, label: 'Attendance', selected: dashboard.selectedMenu == 'Attendance', compact: compact),
                  _NavItem(icon: Icons.calendar_month_outlined, label: 'Summary', selected: dashboard.selectedMenu == 'Summary', compact: compact),
                  _NavItem(icon: Icons.info_outline_rounded, label: 'Information', selected: dashboard.selectedMenu == 'Information', compact: compact),
                  const SizedBox(height: 10),
                  _WorkspaceHeader(compact: compact),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      children: [
                        _SubItem(label: 'Adstacks', compact: compact),
                        _SubItem(label: 'Finance', compact: compact),
                      ],
                    ),
                    crossFadeState: dashboard.workspacesExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 180),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(22, 10, 18, compact ? 18 : 28),
              child: Column(
                children: [
                  _NavItem(icon: Icons.settings_outlined, label: 'Setting', selected: dashboard.selectedMenu == 'Setting', compact: compact, bottom: true),
                  _NavItem(icon: Icons.logout_rounded, label: 'Logout', selected: dashboard.selectedMenu == 'Logout', compact: compact, bottom: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 2,
            child: CustomPaint(
              size: const Size(82, 34),
              painter: _LogoPainter(),
            ),
          ),
          const Positioned(
            bottom: 0,
            child: Text(
              'Adstacks',
              style: TextStyle(
                color: Color(0xFFD72652),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFFFFCF40), Color(0xFFE6A400)]),
          ),
          child: const _Avatar(size: 72, emoji: '👩🏻‍💼', color: Color(0xFFE9EEF7)),
        ),
        const SizedBox(height: 8),
        const Text('Pooja Mishra', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 7),
        Container(
          width: 92,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFC4C3CB), width: 1.3),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text('Admin', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.compact = false,
    this.bottom = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    final content = Row(
      children: [
        Icon(icon, size: bottom ? 27 : 22, color: selected ? Colors.black : const Color(0xFF4E4E56)),
        SizedBox(width: compact ? 18 : 22),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.ink,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              fontSize: bottom ? 20 : 18,
            ),
          ),
        ),
      ],
    );

    if (bottom) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          dashboard.selectMenu(label);
          _showMessage(context, label == 'Logout' ? 'Logout action ready.' : '$label opened.');
        },
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: content),
      );
    }

    return Material(
      color: selected ? const Color(0xFFF0F0EF) : Colors.transparent,
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
      child: InkWell(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
        onTap: () {
          dashboard.selectMenu(label);
          if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
            Navigator.of(context).pop();
          }
          _showMessage(context, '$label selected.');
        },
        child: Container(
          height: 52,
          margin: EdgeInsets.only(right: compact ? 0 : 0),
          padding: EdgeInsets.only(left: compact ? 20 : 52, right: 16),
          child: content,
        ),
      ),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    return Material(
      color: const Color(0xFFE8ECFF),
      child: InkWell(
        onTap: dashboard.toggleWorkspaces,
        child: Container(
      height: 54,
      padding: EdgeInsets.only(left: compact ? 22 : 52, right: 24),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'WORKSPACES',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, letterSpacing: 0),
            ),
          ),
          IconButton(
            tooltip: dashboard.workspacesExpanded ? 'Collapse workspaces' : 'Expand workspaces',
            onPressed: dashboard.toggleWorkspaces,
            icon: AnimatedRotation(
              turns: dashboard.workspacesExpanded ? .125 : 0,
              duration: const Duration(milliseconds: 180),
              child: const Icon(Icons.add_rounded, size: 25),
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  const _SubItem({required this.label, required this.compact});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    final selected = dashboard.selectedMenu == label;
    return InkWell(
      onTap: () {
        dashboard.selectMenu(label);
        _showMessage(context, '$label workspace selected.');
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(compact ? 48 : 104, 13, 36, 8),
        child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: selected ? FontWeight.w800 : FontWeight.w500),
            ),
          ),
          Icon(selected ? Icons.check_rounded : Icons.keyboard_arrow_down_rounded),
        ],
      ),
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.compact, this.mobile = false});

  final bool compact;
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    if (mobile) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        child: _SearchField(height: 50, onChanged: dashboard.updateSearch),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 18 : 34, 24, compact ? 18 : 22, 18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showActions = !compact && constraints.maxWidth >= 650;
          return Row(
            children: [
              const Text(
                'Home',
                style: TextStyle(
                  color: Color(0xFF9B9B9F),
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: compact ? 300 : 310),
                    child: _SearchField(height: 44, onChanged: dashboard.updateSearch),
                  ),
                ),
              ),
              if (showActions) ...[
                const SizedBox(width: 26),
                _HeaderIcon(Icons.note_alt_outlined, onPressed: () => _showMessage(context, 'Notes opened.')),
                const SizedBox(width: 20),
                _HeaderIcon(Icons.notifications_none_rounded, alert: true, onPressed: () => _showMessage(context, 'No new notifications.')),
                const SizedBox(width: 20),
                _HeaderIcon(Icons.power_settings_new_rounded, onPressed: () => _showMessage(context, 'Power menu ready.')),
                const SizedBox(width: 24),
                const _Avatar(size: 36, emoji: '👨🏻', color: Color(0xFF24243A)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.height, this.onChanged});

  final double height;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFF2B2542),
          hintText: 'Search',
          hintStyle: const TextStyle(color: Color(0xFFCCC6DB), fontWeight: FontWeight.w700),
          suffixIcon: const Icon(Icons.search_rounded, color: Color(0xFFD8D3E4), size: 27),
          contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon(this.icon, {this.alert = false, this.onPressed});

  final IconData icon;
  final bool alert;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: IconButton(
              tooltip: 'Open action',
              onPressed: onPressed,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: Icon(icon, size: 27, color: const Color(0xFF11111D)),
            ),
          ),
          if (alert)
            Positioned(
              top: 1,
              right: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(color: Color(0xFFFFC400), shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

class HeroProjectCard extends StatelessWidget {
  const HeroProjectCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: MediaQuery.sizeOf(context).width < 720 ? 1.85 : 3.2,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF5427DC), Color(0xFFE45DA5), Color(0xFFFFB19D)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _HeroObjectsPainter())),
            Positioned(
              left: 32,
              top: 24,
              bottom: 24,
              width: 250,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 250,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'ETHEREUM 2.0',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Top Rating\nProject',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.02,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Trending project and high rating\nProject Created by team.',
                        style: TextStyle(color: Color(0xFFEDEAF6), fontSize: 16, height: 1.13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 42,
                        width: 138,
                        child: FilledButton(
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Top Rating Project'),
                                content: const Text('Ethereum 2.0 is highlighted as the highest-rated trending project created by the team.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF221632),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Learn More.', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCreatorGrid extends StatelessWidget {
  const _ProjectCreatorGrid({required this.twoColumns});

  final bool twoColumns;

  @override
  Widget build(BuildContext context) {
    if (!twoColumns) {
      return const Column(
        children: [
          ProjectsPanel(),
          SizedBox(height: 14),
          TopCreatorsPanel(),
        ],
      );
    }

    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: ProjectsPanel()),
        SizedBox(width: 18),
        Expanded(child: TopCreatorsPanel()),
      ],
    );
  }
}

class ProjectsPanel extends StatelessWidget {
  const ProjectsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final query = DashboardScope.watch(context).searchQuery.toLowerCase();
    const projects = [
      ('Technology behind the Blockchain', 'Project #1', Color(0xFF172A77), true),
      ('Design system dashboard refresh', 'Project #2', Color(0xFF273A2F), false),
      ('Finance analytics automation', 'Project #3', Color(0xFFBFC3C9), false),
    ];
    final visibleProjects = projects.where((project) {
      return query.isEmpty || project.$1.toLowerCase().contains(query) || project.$2.toLowerCase().contains(query);
    }).toList();

    return _DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelTitle('All Projects'),
          const SizedBox(height: 16),
          if (visibleProjects.isEmpty)
            Container(
              height: 156,
              alignment: Alignment.center,
              child: const Text(
                'No matching projects',
                style: TextStyle(color: Color(0xFFE5E2EF), fontWeight: FontWeight.w800),
              ),
            )
          else
            ...visibleProjects.asMap().entries.map((entry) {
              final project = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: entry.key == visibleProjects.length - 1 ? 0 : 12),
                child: _ProjectTile(
                  title: project.$1,
                  projectId: project.$2,
                  imageColor: project.$3,
                  highlight: project.$4,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({
    required this.title,
    required this.projectId,
    this.highlight = false,
    required this.imageColor,
  });

  final String title;
  final String projectId;
  final bool highlight;
  final Color imageColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlight ? const Color(0xFFE92057) : const Color(0xFF17275D),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openProjectDetails(context),
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(10),
          child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: imageColor,
              borderRadius: BorderRadius.circular(9),
              gradient: LinearGradient(
                colors: [imageColor, imageColor.withValues(alpha: .55)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.blur_on_rounded, color: Color(0xFF6642FF), size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  '$projectId  •  See project details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFE5E2EF), fontSize: 10.5, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Edit project',
            onPressed: () => _showMessage(context, '$title edit action ready.'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
        ),
      ),
    );
  }

  void _openProjectDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('$projectId is active. Project details, owner activity, and rating actions are available from this card.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class TopCreatorsPanel extends StatelessWidget {
  const TopCreatorsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return _DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _PanelTitle('Top Creators'),
          SizedBox(height: 28),
          _CreatorHeader(),
          SizedBox(height: 14),
          _CreatorRow(emoji: '👩🏻', name: '@maddison_c21', artworks: '9821', value: .82),
          _CreatorRow(emoji: '👨🏾', name: '@karl.will02', artworks: '7032', value: .72),
          _CreatorRow(emoji: '👩🏻', name: '@maddison_c21', artworks: '9821', value: .80),
          _CreatorRow(emoji: '👩🏻', name: '@maddison_c21', artworks: '9821', value: .86),
        ],
      ),
    );
  }
}

class _DarkCard extends StatelessWidget {
  const _DarkCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 270),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
    );
  }
}

class _CreatorHeader extends StatelessWidget {
  const _CreatorHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(flex: 4, child: Text('Name', style: _creatorHeaderStyle)),
        Expanded(flex: 2, child: Text('Artworks', style: _creatorHeaderStyle)),
        Expanded(flex: 2, child: Text('Rating', style: _creatorHeaderStyle)),
      ],
    );
  }
}

const _creatorHeaderStyle = TextStyle(color: Color(0xFFB3B6CD), fontSize: 14, fontWeight: FontWeight.w600);

class _CreatorRow extends StatelessWidget {
  const _CreatorRow({required this.emoji, required this.name, required this.artworks, required this.value});

  final String emoji;
  final String name;
  final String artworks;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _Avatar(size: 29, emoji: emoji, color: const Color(0xFFECEEF6)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(artworks, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 48,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 7,
                    backgroundColor: const Color(0xFF293867),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.purple),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PerformanceCard extends StatelessWidget {
  const PerformanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).width < 720 ? 255 : 292,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1E1E5)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(
                child: Text(
                  'Over  All Performance\nThe Years',
                  style: TextStyle(color: AppColors.ink, fontSize: 17, height: 1.1, fontWeight: FontWeight.w900),
                ),
              ),
              _Legend(color: AppColors.pink, label: 'Pending\nDone'),
              SizedBox(width: 24),
              _Legend(color: AppColors.purple, label: 'Project\nDone'),
            ],
          ),
          const Expanded(child: CustomPaint(painter: _PerformancePainter(), child: SizedBox.expand())),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Color(0xFFC4AEB7), fontWeight: FontWeight.w800, height: 1.05)),
      ],
    );
  }
}

class RightPanel extends StatelessWidget {
  const RightPanel({super.key, this.inline = false});

  final bool inline;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        SizedBox(height: 28),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'GENERAL 10:00 AM TO 7:00 PM',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
        SizedBox(height: 22),
        CalendarCard(),
        SizedBox(height: 22),
        CelebrationCard(title: 'Today Birthday', total: 2, people: ['👩🏻', '👨🏻']),
        SizedBox(height: 22),
        CelebrationCard(title: 'Anniversary', total: 3, people: ['👩🏻', '👨🏻', '👨🏻']),
        SizedBox(height: 28),
      ],
    );

    if (inline) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.rightRail,
          borderRadius: BorderRadius.circular(22),
        ),
        child: content,
      );
    }

    return Container(
      color: AppColors.rightRail,
      child: SafeArea(
        child: SingleChildScrollView(child: content),
      ),
    );
  }
}

class CalendarCard extends StatelessWidget {
  const CalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    final weeks = [
      ['29', '30', '31', '1', '2', '3', '4'],
      ['5', '6', '7', '8', '9', '10', '11'],
      ['12', '13', '14', '15', '16', '17', '18'],
      ['19', '20', '21', '22', '23', '24', '25'],
      ['26', '27', '28', '29', '30', '1', '2'],
      ['3', '4', '5', '6', '7', '8', '9'],
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CalendarChip('OCT', selected: true),
              const SizedBox(width: 24),
              _CalendarChip('2023'),
            ],
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _DayHead('Mo'),
              _DayHead('Tu'),
              _DayHead('We'),
              _DayHead('Th'),
              _DayHead('Fri'),
              _DayHead('Sa'),
              _DayHead('Su'),
            ],
          ),
          const SizedBox(height: 4),
          ...weeks.asMap().entries.map(
                (entry) => _CalendarWeek(
                  days: entry.value,
                  muted: entry.key == 0 || entry.key == weeks.length - 1,
                  selectedDay: dashboard.selectedCalendarDay,
                  onSelected: dashboard.selectCalendarDay,
                ),
              ),
        ],
      ),
    );
  }
}

class _CalendarChip extends StatelessWidget {
  const _CalendarChip(this.text, {this.selected = false});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFEAE5FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(text, style: TextStyle(color: selected ? AppColors.purple : const Color(0xFF5F6273), fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(width: 3),
          Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: selected ? AppColors.purple : const Color(0xFF9A9BA5)),
        ],
      ),
    );
  }
}

class _DayHead extends StatelessWidget {
  const _DayHead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(text, style: const TextStyle(color: Color(0xFF36374A), fontWeight: FontWeight.w900, fontSize: 12)),
      ),
    );
  }
}

class _CalendarWeek extends StatelessWidget {
  const _CalendarWeek({
    required this.days,
    required this.muted,
    required this.selectedDay,
    required this.onSelected,
  });

  final List<String> days;
  final bool muted;
  final int selectedDay;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: days.map((day) {
          final parsedDay = int.tryParse(day);
          final selected = !muted && parsedDay == selectedDay;
          return Expanded(
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: parsedDay == null || muted ? null : () => onSelected(parsedDay),
                child: Container(
                  width: 24,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.purple : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    day,
                    style: TextStyle(
                      color: selected ? Colors.white : (muted ? const Color(0xFFC9C9D0) : const Color(0xFF424354)),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CelebrationCard extends StatelessWidget {
  const CelebrationCard({super.key, required this.title, required this.total, required this.people});

  final String title;
  final int total;
  final List<String> people;

  @override
  Widget build(BuildContext context) {
    final dashboard = DashboardScope.watch(context);
    final wished = dashboard.wishedEvents.contains(title);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF3A3048),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              const Text('✨', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: people
                .map((emoji) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _Avatar(size: 50, emoji: emoji, color: const Color(0xFF2E2B41), ring: true),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Total', style: TextStyle(color: Color(0xFFBDA9CC), fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(width: 22),
              Container(width: 1.5, height: 35, color: const Color(0xFFBDA9CC)),
              const SizedBox(width: 18),
              Text('$total', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(width: 18),
              Container(width: 1.5, height: 35, color: const Color(0xFFBDA9CC)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: FilledButton.icon(
              onPressed: () {
                dashboard.markWished(title);
                _showMessage(context, '$title wishes sent.');
              },
              icon: Icon(wished ? Icons.check_circle_outline_rounded : Icons.send_outlined, size: 19),
              label: Text(wished ? 'Wishes Sent' : '$title Wishing'.replaceFirst('Today ', ''), overflow: TextOverflow.ellipsis),
              style: FilledButton.styleFrom(
                backgroundColor: wished ? const Color(0xFF42B883) : const Color(0xFFC55CFA),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, required this.emoji, required this.color, this.ring = false});

  final double size;
  final String emoji;
  final Color color;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: ring ? const EdgeInsets.all(3) : EdgeInsets.zero,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ring ? const Color(0xFF57428A) : color,
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: Text(emoji, style: TextStyle(fontSize: size * .48)),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()
      ..color = const Color(0xFFE61E47)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final purple = Paint()
      ..color = const Color(0xFF7A42F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final a = Path()
      ..moveTo(size.width * .1, size.height * .86)
      ..lineTo(size.width * .31, size.height * .12)
      ..lineTo(size.width * .52, size.height * .86)
      ..moveTo(size.width * .19, size.height * .58)
      ..lineTo(size.width * .43, size.height * .58);
    canvas.drawPath(a, red);

    final s = Path()
      ..moveTo(size.width * .84, size.height * .18)
      ..cubicTo(size.width * .55, size.height * .05, size.width * .48, size.height * .33, size.width * .62, size.height * .45)
      ..cubicTo(size.width * .78, size.height * .58, size.width * .86, size.height * .55, size.width * .83, size.height * .76)
      ..cubicTo(size.width * .78, size.height * .98, size.width * .52, size.height * .9, size.width * .43, size.height * .78);
    canvas.drawPath(s, purple);

    final swoosh = Path()
      ..moveTo(size.width * .08, size.height * .83)
      ..cubicTo(size.width * .34, size.height * .98, size.width * .78, size.height * .96, size.width * .95, size.height * .75);
    canvas.drawPath(swoosh, red);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroObjectsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final black = Paint()..color = const Color(0xFF111216);
    final purple = Paint()..color = const Color(0xFF9A22C8);
    final cyan = Paint()..color = const Color(0xFF02E0BB);
    final blue = Paint()..shader = const LinearGradient(colors: [Color(0xFF16B1FF), Color(0xFF7E60FF)]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final white = Paint()..shader = const LinearGradient(colors: [Colors.white, Color(0xFFC8C8C8)]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.save();
    canvas.translate(size.width * .72, size.height * .08);
    canvas.rotate(-.35);
    canvas.drawOval(Rect.fromLTWH(0, 0, size.width * .15, size.height * .38), black);
    canvas.drawOval(Rect.fromLTWH(size.width * .045, size.height * .08, size.width * .065, size.height * .16), Paint()..color = const Color(0xFFFF8EAA));
    canvas.restore();

    final cube = Path()
      ..moveTo(size.width * .75, size.height * .42)
      ..lineTo(size.width * .92, size.height * .45)
      ..lineTo(size.width * .85, size.height * .82)
      ..lineTo(size.width * .67, size.height * .68)
      ..close();
    canvas.drawPath(cube, purple);

    canvas.save();
    canvas.translate(size.width * .56, size.height * .46);
    canvas.rotate(-.5);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width * .15, size.height * .15), const Radius.circular(10)), blue);
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * .88, size.height * .15);
    canvas.rotate(-.38);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width * .15, size.height * .15), const Radius.circular(11)), blue);
    canvas.drawCircle(Offset(size.width * .145, size.height * .03), 12, cyan);
    canvas.restore();

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .69, size.height * .86, size.width * .18, size.height * .2), const Radius.circular(24)),
      cyan,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .92, size.height * .58, size.width * .18, size.height * .36), const Radius.circular(26)),
      white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PerformancePainter extends CustomPainter {
  const _PerformancePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const top = 20.0;
    final chart = Rect.fromLTWH(left, top, size.width - left - 4, size.height - top - 28);
    final axis = Paint()
      ..color = const Color(0xFFE8E8EE)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(chart.left, chart.top), Offset(chart.left, chart.bottom), axis);
    canvas.drawLine(Offset(chart.left, chart.bottom), Offset(chart.right, chart.bottom), axis);

    final textStyle = const TextStyle(color: Color(0xFF777989), fontSize: 12, fontWeight: FontWeight.w600);
    for (var i = 0; i <= 5; i++) {
      _drawText(canvas, '${i * 10}', Offset(0, chart.bottom - i * chart.height / 5 - 7), textStyle);
    }
    for (var i = 0; i < 6; i++) {
      _drawText(canvas, '${2015 + i}', Offset(chart.left + i * chart.width / 5 - 15, chart.bottom + 11), textStyle);
    }

    final purplePoints = [
      Offset(chart.left, chart.bottom - chart.height * .48),
      Offset(chart.left + chart.width * .18, chart.bottom - chart.height * .50),
      Offset(chart.left + chart.width * .32, chart.bottom - chart.height * .34),
      Offset(chart.left + chart.width * .50, chart.bottom - chart.height * .86),
      Offset(chart.left + chart.width * .66, chart.bottom - chart.height * .35),
      Offset(chart.left + chart.width * .86, chart.bottom - chart.height * .78),
      Offset(chart.right, chart.bottom - chart.height * .58),
    ];
    final pinkPoints = [
      Offset(chart.left, chart.bottom - chart.height * .66),
      Offset(chart.left + chart.width * .16, chart.bottom - chart.height * .76),
      Offset(chart.left + chart.width * .33, chart.bottom - chart.height * .18),
      Offset(chart.left + chart.width * .50, chart.bottom - chart.height * .80),
      Offset(chart.left + chart.width * .68, chart.bottom - chart.height * .16),
      Offset(chart.left + chart.width * .84, chart.bottom - chart.height * .98),
      Offset(chart.right, chart.bottom - chart.height * .60),
    ];

    _drawSmoothLine(canvas, purplePoints, AppColors.purple, chart.bottom, fill: true);
    _drawSmoothLine(canvas, pinkPoints, AppColors.pink, chart.bottom);

    final bubble = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(chart.left + chart.width * .58, chart.top + 36), width: 70, height: 54),
      const Radius.circular(14),
    );
    canvas.drawRRect(bubble, Paint()..color = AppColors.purple);
    _drawText(canvas, '2023', Offset(bubble.left + 22, bubble.top + 9), const TextStyle(color: Color(0xFFD8C8FF), fontSize: 13, fontWeight: FontWeight.w700));
    _drawText(canvas, '• 55', Offset(bubble.left + 24, bubble.top + 29), const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900));
  }

  void _drawSmoothLine(Canvas canvas, List<Offset> points, Color color, double bottom, {bool fill = false}) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);

    if (fill) {
      final fillPath = Path.from(path)
        ..lineTo(points.last.dx, bottom)
        ..lineTo(points.first.dx, bottom)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            colors: [color.withValues(alpha: .22), color.withValues(alpha: 0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTRB(points.first.dx, 0, points.last.dx, bottom)),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
