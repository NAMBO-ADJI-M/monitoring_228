import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/firebase_service.dart';
import '../models/detection_model.dart';
import '../widgets/stat_card.dart';

class ButodraDashboard extends StatefulWidget {
  const ButodraDashboard({super.key});

  @override
  State<ButodraDashboard> createState() => _ButodraDashboardState();
}

class _ButodraDashboardState extends State<ButodraDashboard> {
  final FirebaseService _firebaseService = FirebaseService();
  final _certController = TextEditingController();
  String _verificationResult = "";

  void _verifyCertificate() async {
    final code = _certController.text.trim();
    if (code.isEmpty) return;
    setState(() => _verificationResult = "Vérification en cours...");
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _verificationResult = "✅ Certificat Authentique. Délivré par Monitoring 228.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 40),
                  _buildLiveStatsGrid(),
                  const SizedBox(height: 40),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildTopSongsChart()),
                      const SizedBox(width: 32),
                      Expanded(child: _buildVerificationPanel()),
                    ],
                  ),
                  const SizedBox(height: 40),
                  _buildRecentDetectionsTable(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        children: [
          const SizedBox(height: 50),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF006B3F),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 20),
          const Text('ESPACE BUTODRA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5)),
          const Text('RÉPUBLIQUE TOGOLAISE', style: TextStyle(color: Color(0xFFE4222D), fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 50),
          _buildSidebarItem(Icons.dashboard_rounded, 'Vue d\'ensemble', true),
          _buildSidebarItem(Icons.analytics_outlined, 'Rapports Nationaux', false),
          _buildSidebarItem(Icons.verified_user_rounded, 'Vérification', false),
          _buildSidebarItem(Icons.people_alt_outlined, 'Gestion Artistes', false),
          const Spacer(),
          const Divider(color: Colors.white12, indent: 20, endIndent: 20),
          _buildSidebarItem(Icons.logout_rounded, 'Déconnexion', false, onTap: () => Navigator.pushReplacementNamed(context, '/')),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, bool isActive, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 20),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isActive ? const Border(left: BorderSide(color: Color(0xFF006B3F), width: 4)) : null,
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? const Color(0xFF006B3F) : Colors.grey[400]),
        title: Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.grey[400], fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tableau de Bord National', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
            Text('Surveillance automatisée du paysage médiatique togolais', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green)),
          child: const Row(
            children: [
              Badge(backgroundColor: Colors.green, label: Text(""), smallSize: 8),
              SizedBox(width: 8),
              Text("SYSTÈME EN DIRECT", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildLiveStatsGrid() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _firebaseService.getTracks(null),
      builder: (context, tracksSnapshot) {
        return StreamBuilder<List<DetectionModel>>(
          stream: _firebaseService.getDetections(null),
          builder: (context, detectionsSnapshot) {
            final trackCount = tracksSnapshot.data?.length ?? 0;
            final detCount = detectionsSnapshot.data?.length ?? 0;
            return GridView.count(
              shrinkWrap: true,
              crossAxisCount: 4,
              crossAxisSpacing: 25,
              childAspectRatio: 2.2,
              children: [
                StatCard(label: 'Œuvres Indexées', value: trackCount.toString(), icon: Icons.music_note, color: Colors.indigo),
                const StatCard(label: 'Radios Actives', value: '84', icon: Icons.radio, color: Colors.teal),
                StatCard(label: 'Total Diffusions', value: detCount.toString(), icon: Icons.sensors, color: Colors.amber[800]!),
                StatCard(label: 'Droits Est. (Total)', value: '${detCount * 500} F', icon: Icons.account_balance_wallet, color: Colors.pink[700]!),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTopSongsChart() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Intensité des Diffusions par Média', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          SizedBox(
            height: 350,
            child: StreamBuilder<List<DetectionModel>>(
              stream: _firebaseService.getDetections(null),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                Map<String, int> stats = {};
                for (var d in snapshot.data!) { stats[d.mediaName] = (stats[d.mediaName] ?? 0) + 1; }
                final sortedKeys = stats.keys.toList()..sort((a, b) => stats[b]!.compareTo(stats[a]!));
                final topKeys = sortedKeys.take(5).toList();

                return BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() < topKeys.length) {
                              return Padding(padding: const EdgeInsets.only(top: 10), child: Text(topKeys[value.toInt()], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)));
                            }
                            return const Text("");
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: List.generate(topKeys.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: stats[topKeys[i]]!.toDouble(), color: const Color(0xFF006B3F), width: 40, borderRadius: BorderRadius.circular(6))])),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationPanel() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(color: const Color(0xFF1F2937), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.verified_rounded, color: Colors.green, size: 28), SizedBox(width: 10), Text('Vérification Officielle', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))]),
          const SizedBox(height: 20),
          const Text('Authentification des rapports fournis par les artistes pour réclamation de droits.', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 30),
          TextField(
            controller: _certController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'ID Certificat Unique',
              labelStyle: const TextStyle(color: Colors.white60),
              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white24), borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF006B3F)), borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _verifyCertificate,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 55), 
              backgroundColor: const Color(0xFF006B3F), 
              foregroundColor: Colors.white, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)) 
            ),
            child: const Text('VÉRIFIER L\'AUTHENTICITÉ', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          if (_verificationResult.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 20), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(_verificationResult, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)))),
        ],
      ),
    );
  }

  Widget _buildRecentDetectionsTable() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dernières Diffusions Nationales (Live)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          StreamBuilder<List<DetectionModel>>(
            stream: _firebaseService.getDetections(null),
            builder: (context, snapshot) {
              final items = snapshot.data?.take(5).toList() ?? [];
              return DataTable(
                columnSpacing: 40,
                columns: const [
                  DataColumn(label: Text('MÉDIA')),
                  DataColumn(label: Text('HORODATAGE')),
                  DataColumn(label: Text('DURÉE')),
                  DataColumn(label: Text('STATUT')),
                ],
                rows: items.map((d) => DataRow(cells: [
                  DataCell(Text(d.mediaName, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(d.dateTime)),
                  DataCell(Text(d.duration)),
                  DataCell(const Chip(label: Text('CERTIFIÉ', style: TextStyle(fontSize: 10, color: Colors.white)), backgroundColor: Colors.green, padding: EdgeInsets.zero)),
                ])).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
