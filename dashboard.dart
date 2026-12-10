import 'package:flutter/material.dart';

import 'constants.dart';
import 'models.dart';
import 'verses.dart';

class DashboardPage extends StatelessWidget {
  final int memberCount;
  final VoidCallback onAddMember;
  final String userName;
  final bool isAdmin;
  final bool canAdd;
  final VoidCallback onLogout;
  final void Function(int) onNavigate;

  const DashboardPage({
    super.key,
    required this.memberCount,
    required this.onAddMember,
    required this.userName,
    required this.isAdmin,
    required this.canAdd,
    required this.onLogout,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8E9EC)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      'assets/images/Logos Eurd.jpg',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.church,
                        color: navy,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MEMBRES EURD PK18',
                        style: TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'ESPACE DE GESTION',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: IconButton(
                    onPressed: onLogout,
                    tooltip: 'Se déconnecter',
                    icon: const Icon(Icons.logout, color: navy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            const Text(
              'TABLEAU DE BORD',
              style: TextStyle(
                color: Color(0xFF9A7A3E),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Bienvenue $userName',
              style: TextStyle(
                color: textDark,
                fontSize: 29,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Gestion des membres – Église Universelle PK18',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            const VerseCard(),
            const SizedBox(height: 25),

            // Action principale
            if (canAdd)
            Material(
              color: navy,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                onTap: onAddMember,
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: gold.withOpacity(0.65),
                      width: 1,
                    ),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1C2B43), Color(0xFF101C32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: gold,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.person_add_alt_1,
                              color: navy,
                              size: 26,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.arrow_outward,
                            color: gold,
                            size: 23,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'ENREGISTREMENT',
                        style: TextStyle(
                          color: gold,
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ajouter un nouveau membre',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Enregistrer les informations d’un nouveau fidèle.',
                        style: TextStyle(
                          color: Color(0xFFD1D6DF),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: gold,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Ajouter un membre',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(
                              Icons.arrow_forward,
                              color: navy,
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (canAdd) const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vue d’ensemble',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'EURD PK18',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Total des membres',
                    value: '$memberCount',
                    icon: Icons.groups_2_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Secteurs',
                    value: '${secteurs.length}',
                    icon: Icons.location_on_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),

            const Text(
              'Accès rapides',
              style: TextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 13),
            _QuickAction(
              icon: Icons.people_alt_outlined,
              title: 'Liste des membres',
              subtitle: 'Consulter les fidèles enregistrés',
              onTap: () => onNavigate(1),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.analytics_outlined,
              title: 'Statistiques',
              subtitle: 'Suivre les effectifs de l’église',
              onTap: () => onNavigate(2),
            ),
            if (isAdmin) ...[
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Gestion des utilisateurs',
              subtitle: 'Gérer les accès et les responsabilités',
              onTap: () => onNavigate(3),
            ),
            ],
            const SizedBox(height: 25),

            const Text(
              'Nos secteurs',
              style: TextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: secteurs.map((secteur) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE7E9ED)),
                  ),
                  child: Text(
                    secteur,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EBEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFB18C4B), size: 23),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0E5),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: navy, size: 22),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}


class StatisticsPage extends StatelessWidget {
  final List<Member> members;

  const StatisticsPage({super.key, required this.members});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('STATISTIQUES')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _StatCard(
            title: 'Total des membres visibles',
            value: '${members.length}',
            icon: Icons.groups_outlined,
          ),
          const SizedBox(height: 20),
          const Text(
            'Effectifs par secteur',
            style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...secteurs.map((sector) {
            final count = members.where((m) => m.secteur == sector).length;
            return Card(
              color: Colors.white,
              child: ListTile(
                title: Text(
                  sector,
                  style: const TextStyle(color: navy, fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  '$count',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
