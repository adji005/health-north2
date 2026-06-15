import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RdvScreen extends StatefulWidget {
  const RdvScreen({super.key});

  @override
  State<RdvScreen> createState() => _RdvScreenState();
}

class _RdvScreenState extends State<RdvScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _rdvAvenir = [];
  List<dynamic> _rdvPasses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadRdv();
  }

  Future<void> _loadRdv() async {
    try {
      final avenir = await ApiService.getRdvAvenir();
      final passes = await ApiService.getRdvPasses();
      setState(() {
        _rdvAvenir = avenir;
        _rdvPasses = passes;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _annuler(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF072935), width: 2),
        ),
        title: const Text('Annuler le RDV',
            style: TextStyle(color: Color(0xFF072935), fontWeight: FontWeight.bold)),
        content: const Text('Êtes-vous sûr de vouloir annuler ce rendez-vous ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Non', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Oui, annuler', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.annulerRdv(id);
      _loadRdv();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: const Color(0xFF082833),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            indicatorColor: const Color(0xFF2b838f),
            tabs: const [
              Tab(text: 'À venir'),
              Tab(text: 'Passés'),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF082833)))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRdvList(_rdvAvenir, avenir: true),
                    _buildRdvList(_rdvPasses, avenir: false),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildRdvList(List<dynamic> rdvs, {required bool avenir}) {
    if (rdvs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              avenir ? 'Aucun rendez-vous à venir' : 'Aucun rendez-vous passé',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF082833),
      onRefresh: _loadRdv,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rdvs.length,
        itemBuilder: (context, index) {
          final rdv = rdvs[index];
          return _RdvCard(
            rdv: rdv,
            avenir: avenir,
            onAnnuler: () => _annuler(rdv['id']),
          );
        },
      ),
    );
  }
}

class _RdvCard extends StatelessWidget {
  final Map<String, dynamic> rdv;
  final bool avenir;
  final VoidCallback onAnnuler;

  const _RdvCard({
    required this.rdv,
    required this.avenir,
    required this.onAnnuler,
  });

  @override
  Widget build(BuildContext context) {
    final medecin = rdv['medecin'];
    final statut = rdv['statut'];
    final ordonnance = rdv['ordonnance'];

    Color statutColor = statut == 'confirme'
        ? const Color(0xFF072935)
        : statut == 'termine'
            ? const Color(0xFF2b838f)
            : Colors.red;

    String statutLabel = statut == 'confirme'
        ? 'Confirmé'
        : statut == 'termine'
            ? 'Terminé'
            : 'Annulé';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF072935), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF082833),
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dr. ${medecin['nom']} ${medecin['prenom']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF072935),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statutColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statutLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.medical_services_outlined, size: 14, color: Color(0xFF2b838f)),
                const SizedBox(width: 4),
                Text(
                  medecin['specialite'] ?? '',
                  style: const TextStyle(color: Color(0xFF2b838f), fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  rdv['dateHeure'],
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            if (rdv['motif'] != null && rdv['motif'].isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.notes, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      rdv['motif'],
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
            if (avenir && rdv['canCancel'] == true) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onAnnuler,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Annuler le rendez-vous'),
                ),
              ),
            ],
            if (!avenir && ordonnance != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                  label: const Text('Voir l\'ordonnance',
                      style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2b838f),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ordonnance : ${ordonnance['fichier']}')),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}