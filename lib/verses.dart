import 'package:flutter/material.dart';

import 'constants.dart';

/// Versets (Louis Segond 1910) : un verset différent chaque jour.
const List<List<String>> versets = [
  ['Car Dieu a tant aimé le monde qu’il a donné son Fils unique, afin que quiconque croit en lui ne périsse point, mais qu’il ait la vie éternelle.', 'Jean 3.16'],
  ['L’Éternel est mon berger : je ne manquerai de rien.', 'Psaume 23.1'],
  ['Je puis tout par celui qui me fortifie.', 'Philippiens 4.13'],
  ['Ne t’effraie point et ne t’épouvante point, car l’Éternel, ton Dieu, est avec toi dans tout ce que tu entreprendras.', 'Josué 1.9'],
  ['Venez à moi, vous tous qui êtes fatigués et chargés, et je vous donnerai du repos.', 'Matthieu 11.28'],
  ['Confie-toi en l’Éternel de tout ton cœur, et ne t’appuie pas sur ta sagesse.', 'Proverbes 3.5'],
  ['Ne crains rien, car je suis avec toi ; ne promène pas des regards inquiets, car je suis ton Dieu.', 'Ésaïe 41.10'],
  ['Aimez-vous les uns les autres ; comme je vous ai aimés, vous aussi, aimez-vous les uns les autres.', 'Jean 13.34'],
  ['Mon secours vient de l’Éternel, qui a fait les cieux et la terre.', 'Psaume 121.2'],
  ['Je suis le bon berger. Le bon berger donne sa vie pour ses brebis.', 'Jean 10.11'],
  ['Ne nous lassons pas de faire le bien ; car nous moissonnerons au temps convenable, si nous ne nous relâchons pas.', 'Galates 6.9'],
  ['Et voici, je suis avec vous tous les jours, jusqu’à la fin du monde.', 'Matthieu 28.20'],
];

List<String> versetDuJour() {
  final d = DateTime.now();
  final jour = DateTime(d.year, d.month, d.day).difference(DateTime(2026)).inDays;
  return versets[jour.abs() % versets.length];
}

class VerseCard extends StatelessWidget {
  const VerseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final v = versetDuJour();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF6EA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 18, color: Color(0xFF9A7A3E)),
              SizedBox(width: 8),
              Text(
                'VERSET DU JOUR',
                style: TextStyle(
                  color: Color(0xFF9A7A3E),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '« ${v[0]} »',
            style: const TextStyle(
              color: navy,
              fontSize: 14,
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '— ${v[1]}',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
