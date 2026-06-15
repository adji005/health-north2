import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MedecinsScreen extends StatefulWidget {
  const MedecinsScreen({super.key});

  @override
  State<MedecinsScreen> createState() => _MedecinsScreenState();
}

class _MedecinsScreenState extends State<MedecinsScreen> {
  List<dynamic> _medecins = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMedecins();
  }

  Future<void> _loadMedecins() async {
    try {
      final medecins = await ApiService.getMedecins();
      print('MEDECINS: $medecins');
      setState(() {
        _medecins = medecins;
        _loading = false;
      });
    } catch (e, stackTrace) {
      print('ERREUR MEDECINS: $e');
      print('STACK: $stackTrace');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF082833)))
        : RefreshIndicator(
            color: const Color(0xFF082833),
            onRefresh: _loadMedecins,
            child: _medecins.isEmpty
                ? const Center(child: Text('Aucun médecin disponible'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _medecins.length,
                    itemBuilder: (context, index) {
                      return _MedecinCard(
                        medecin: _medecins[index],
                        onRdvPris: _loadMedecins,
                      );
                    },
                  ),
          );
  }
}

class _MedecinCard extends StatelessWidget {
  final Map<String, dynamic> medecin;
  final VoidCallback onRdvPris;

  const _MedecinCard({required this.medecin, required this.onRdvPris});

  @override
  Widget build(BuildContext context) {
    final dispos = medecin['disponibilites'] as List<dynamic>;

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
              children: [
                const Icon(Icons.person, color: Color(0xFF072935), size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. ${medecin['nom']} ${medecin['prenom']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF072935),
                        ),
                      ),
                      Text(
                        medecin['specialite'] ?? '',
                        style: const TextStyle(
                          color: Color(0xFF2b838f),
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${medecin['ville']} • Secteur ${medecin['secteur']}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Créneaux disponibles :',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF072935),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dispos.map((dispo) {
                return GestureDetector(
                  onTap: () => _confirmerRdv(context, dispo),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF082833),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${dispo['date']} ${dispo['heureDebut']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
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

  Future<void> _confirmerRdv(BuildContext context, Map<String, dynamic> dispo) async {
    final motifController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF072935), width: 2),
        ),
        title: const Text(
          'Confirmer le RDV',
          style: TextStyle(
            color: Color(0xFF072935),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dr. ${medecin['nom']} ${medecin['prenom']}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${dispo['date']} à ${dispo['heureDebut']}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text('Motif (optionnel) :',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: motifController,
              decoration: InputDecoration(
                hintText: 'Ex: Consultation générale...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF072935)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF072935)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF082833),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final dateHeure = '${dispo['date']} ${dispo['heureDebut']}:00';
        await ApiService.prendreRdv(
          medecinId: medecin['id'],
          dateHeure: dateHeure,
          motif: motifController.text.isEmpty ? null : motifController.text,
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Rendez-vous confirmé !'),
              backgroundColor: Color(0xFF082833),
            ),
          );
          onRdvPris();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur lors de la prise de RDV'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}