import 'package:flutter/material.dart';

import 'constants.dart';
import 'dashboard.dart';
import 'member_pages.dart';
import 'models.dart';
import 'services.dart';
import 'users_page.dart';
import 'widgets.dart';

class HomeShell extends StatefulWidget {
  final Profile profile;
  const HomeShell({super.key, required this.profile});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  List<Member> members = [];
  bool loading = true;

  Profile get p => widget.profile;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final m = await loadMembers();
      if (!mounted) return;
      setState(() {
        members = m;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMsg(context, 'Chargement impossible : ${errText(e)}', error: true);
    }
  }

  Future<void> addMember() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MemberFormPage(profile: p)),
    );
    if (ok == true) {
      await refresh();
      if (mounted) {
        setState(() => index = 1);
        showMsg(context, 'Le membre a été enregistré.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(
        memberCount: members.length,
        onAddMember: addMember,
        userName: p.nomComplet,
        isAdmin: p.isAdmin,
        canAdd: p.peutAjouter,
        onLogout: signOut,
        onNavigate: (i) => setState(() => index = i),
      ),
      MembersPage(
        profile: p,
        members: members,
        onAddMember: addMember,
        onRefresh: refresh,
      ),
      StatisticsPage(members: members),
      if (p.isAdmin) const UsersPage(),
    ];
    if (index >= pages.length) index = 0;

    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        backgroundColor: Colors.white,
        indicatorColor: gold.withOpacity(0.22),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: navy),
            label: 'Accueil',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: navy),
            label: 'Membres',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: navy),
            label: 'Statistiques',
          ),
          if (p.isAdmin)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings, color: navy),
              label: 'Utilisateurs',
            ),
        ],
      ),
    );
  }
}
