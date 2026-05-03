import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/monitoring_provider.dart';
import '../widgets/section_header.dart';
import '../models/detection_model.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);
    final detections = provider.detections;

    final Map<String, int> cityStats = _calculateCityStats(detections);
    final Map<String, int> transparencyScores = _calculateTransparency(detections);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          _buildLiveTicker(context, detections),
          const SizedBox(height: 24),

          if (detections.isNotEmpty) ...[
            _buildQuickCertifyCard(context, provider),
            const SizedBox(height: 24),
          ],

          const AppSectionHeader(title: "Tendances Nationales"),
          const SizedBox(height: 16),
          _buildTrendMap(context, provider),
          const SizedBox(height: 32),
          
          const AppSectionHeader(title: "Top Villes (Diffusions Réelles)"),
          const SizedBox(height: 12),
          
          if (cityStats.isEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                "Aucune donnée de diffusion pour le moment.",
                style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            ),
          ] else ...[
            ...cityStats.entries.map((e) => _buildTrendTile(
              context, 
              e.key, 
              e.value, 
              const Color(0xFF006B3F),
            )),
          ],

          const SizedBox(height: 32),
          const AppSectionHeader(
            title: "Indice de Transparence Médias",
            subtitle: "Basé sur la régularité des détections système",
          ),
          const SizedBox(height: 12),
          
          if (transparencyScores.isEmpty) ...[
            _buildTransparencyCard(context, "En attente de données", 0, false),
          ] else ...[
            ...transparencyScores.entries.map((e) => _buildTransparencyCard(
              context, 
              e.key, 
              e.value, 
              e.value > 70,
            )),
          ],
        ],
      ),
    );
  }

  Map<String, int> _calculateTransparency(List<DetectionModel> detections) {
    if (detections.isEmpty) return {};
    Map<String, int> mediaCounts = {};
    for (var d in detections) {
      mediaCounts[d.mediaName] = (mediaCounts[d.mediaName] ?? 0) + 1;
    }
    if (mediaCounts.isEmpty) return {};
    int maxDetections = mediaCounts.values.reduce((a, b) => a > b ? a : b);
    return mediaCounts.map((name, count) {
      int score = ((count / maxDetections) * 98).round();
      return MapEntry(name, score < 40 ? 40 : score);
    });
  }

  Map<String, int> _calculateCityStats(List<DetectionModel> detections) {
    if (detections.isEmpty) return {};
    Map<String, int> counts = {};
    for (var d in detections) {
      String city = "Autres";
      final name = d.mediaName.toLowerCase();
      if (name.contains("lomé") || name.contains("victoire") || name.contains("zephyr")) {
        city = "Lomé";
      } else if (name.contains("kara")) {
        city = "Kara";
      } else if (name.contains("sokodé")) {
        city = "Sokodé";
      } else if (name.contains("atakpamé")) {
        city = "Atakpamé";
      } else if (name.contains("dapaong")) {
        city = "Dapaong";
      }
      counts[city] = (counts[city] ?? 0) + 1;
    }
    int total = detections.length;
    return counts.map((key, value) => MapEntry(key, ((value / total) * 100).round()))
      ..removeWhere((key, value) => value == 0);
  }

  Widget _buildQuickCertifyCard(BuildContext context, MonitoringProvider provider) {
    final latest = provider.detections.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Theme.of(context).colorScheme.primary, const Color(0xFF004D26)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(Icons.verified, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("DERNIÈRE DÉTECTION", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                Text(latest.songTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis),
                Text("sur ${latest.mediaName}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => provider.setTabIndex(3),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Theme.of(context).colorScheme.primary),
            child: const Text("CERTIFIER", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);
    final int count = provider.selectedMediaCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.live_tv, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Monitoring Actif", style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  count > 0 
                    ? "$count média${count > 1 ? "s" : ""} en cours d'écoute..." 
                    : "Aucun média sélectionné", 
                  style: const TextStyle(fontSize: 12)
                ),
              ],
            ),
          ),
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        ],
      ),
    );
  }

  Widget _buildLiveTicker(BuildContext context, List<DetectionModel> detections) {
    return Container(
      height: 36,
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1)),
      ),
      child: _ScrollingTicker(detections: detections),
    );
  }

  Widget _buildTrendMap(BuildContext context, MonitoringProvider provider) {
    final bool hasActivityLome = provider.detections.any((d) => d.mediaName.contains("Lomé") || d.mediaName.contains("Victoire"));
    final bool hasActivityKara = provider.detections.any((d) => d.mediaName.contains("Kara"));

    return InkWell(
      onTap: () => provider.setTabIndex(1),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            Center(
              child: Opacity(
                opacity: 0.3,
                child: Icon(Icons.map, size: 120, color: Colors.grey.withValues(alpha: 0.5)),
              ),
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(child: _PulsingDot(color: hasActivityLome ? Colors.green : Colors.grey, label: "Lomé")),
            ),
            const Positioned(
              bottom: 100,
              left: 40,
              child: _PulsingDot(color: Colors.orange, label: "Atakpamé"),
            ),
            const Positioned(
              top: 80,
              right: 60,
              child: _PulsingDot(color: Colors.orange, label: "Sokodé"),
            ),
            Positioned(
              top: 50,
              left: 80,
              child: _PulsingDot(color: hasActivityKara ? Colors.green : Colors.orange, label: "Kara"),
            ),
            const Positioned(
              top: 20,
              left: 0,
              right: 20,
              child: Center(child: _PulsingDot(color: Colors.blue, label: "Dapaong")),
            ),
            const Positioned(
              bottom: 10,
              right: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("LIVE : Détections 24h", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue)),
                  Text("(Cliquez pour auditer par région)", style: TextStyle(fontSize: 8, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendTile(BuildContext context, String city, int percentage, Color color) {
    final provider = Provider.of<MonitoringProvider>(context, listen: false);
    return InkWell(
      onTap: () {
        provider.selectMediasByRegion(city);
        provider.setTabIndex(1);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(city, style: const TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Text("$percentage%", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage / 100,
                color: color,
                backgroundColor: color.withValues(alpha: 0.1),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransparencyCard(BuildContext context, String name, int score, bool isGood) {
    final provider = Provider.of<MonitoringProvider>(context, listen: false);
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: () {
          try {
            final media = provider.medias.firstWhere((m) => m.name == name);
            if (!media.isSelected) {
              provider.toggleMediaSelection(media);
            }
          } catch (_) {}
          provider.setTabIndex(1);
        },
        leading: Icon(
          isGood ? Icons.verified_user : Icons.gpp_maybe,
          color: isGood ? Colors.green : Colors.orange,
        ),
        title: Text(
          name, 
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: const Text("Indice de conformité BUTODRA", style: TextStyle(fontSize: 11)),
        trailing: Text(
          "$score%",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isGood ? Colors.green : Colors.orange,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _ScrollingTicker extends StatefulWidget {
  final List<DetectionModel> detections;
  const _ScrollingTicker({required this.detections});

  @override
  State<_ScrollingTicker> createState() => _ScrollingTickerState();
}

class _ScrollingTickerState extends State<_ScrollingTicker> {
  late PageController _pageController;
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && widget.detections.isNotEmpty) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.detections.length;
        });
        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _getTimeAgo(String dateTimeStr) {
    try {
      final dt = DateTime.parse(dateTimeStr);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) {
        return "Il y a ${diff.inMinutes} min";
      }
      if (diff.inHours < 24) {
        return "Il y a ${diff.inHours} h";
      }
      return DateFormat("dd/MM").format(dt);
    } catch (_) {
      return "En direct";
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.detections.isEmpty 
      ? ["Système M-228 actif : 84 stations surveillées"] 
      : widget.detections;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary, 
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(7))
          ),
          child: const Text("LIVE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final String text = item is DetectionModel 
                ? "${_getTimeAgo(item.dateTime)} : '${item.songTitle}' sur ${item.mediaName}"
                : item as String;

              return Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Text(
                  text, 
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500), 
                  overflow: TextOverflow.ellipsis
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  final String label;
  const _PulsingDot({required this.color, required this.label});
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Container(
            width: 16, height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(alpha: 1 - _controller.value),
              border: Border.all(color: widget.color.withValues(alpha: _controller.value), width: 4 * _controller.value),
            ),
            child: Center(child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color))),
          ),
        ),
        const SizedBox(height: 2),
        Text(widget.label, style: const TextStyle(fontSize: 7, fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
    );
  }
}
