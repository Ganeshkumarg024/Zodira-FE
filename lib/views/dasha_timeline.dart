import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DashaTimeline extends StatefulWidget {
  final dynamic profile;

  const DashaTimeline({super.key, this.profile});

  @override
  State<DashaTimeline> createState() => _DashaTimelineState();
}

class _DashaTimelineState extends State<DashaTimeline> {
  late Future<Map<String, dynamic>> _rasiDataFuture;

  @override
  void initState() {
    super.initState();
    _rasiDataFuture = _fetchRasiData();
  }

  Future<Map<String, dynamic>> _fetchRasiData() async {
    try {
      // final profileId = "1wXda64pXOeetueoUjBqUZwBQTH2_a80e324b-540f-424b-a58e-944caf81074c";
      final profileId = widget.profile;  // for release
      final doc = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(profileId)
          .get();

      if (!doc.exists) throw Exception('Profile not found for $profileId');

      final data = Map<String, dynamic>.from(doc.data() ?? {});
      final vimsottari = Map<String, dynamic>.from(data['vimsottari'] ?? {});

      dynamic outputData = vimsottari['output'];
      late Map<String, dynamic> output;

      if (outputData is String) {
        output = jsonDecode(outputData);
      } else if (outputData is Map) {
        output = Map<String, dynamic>.from(outputData);
      } else {
        output = {};
      }

      print("✅ Output fetched: $output");
      return output;
    } catch (e) {
      debugPrint('Error fetching Firestore data: $e');
      rethrow;
    }
  }

  /// Determine if a sub-planet period is completed/current/upcoming
  String _getStatus(DateTime start, DateTime end) {
    final now = DateTime.now();
    if (now.isBefore(start)) return 'upcoming';
    if (now.isAfter(end)) return 'completed';
    return 'current';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _rasiDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No Dasha data available.'));
          }

          final output = snapshot.data!;
          final now = DateTime.now();

          // 🔹 Find the current main planet
          String? currentMainPlanet;
          for (final mainPlanet in output.keys) {
            final subPlanets = Map<String, dynamic>.from(output[mainPlanet]);
            for (final sub in subPlanets.entries) {
              final start = DateTime.parse(sub.value['start_time']);
              final end = DateTime.parse(sub.value['end_time']);
              if (now.isAfter(start) && now.isBefore(end)) {
                currentMainPlanet = mainPlanet;
                break;
              }
            }
            if (currentMainPlanet != null) break;
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: output.keys.map((mainPlanet) {
                final subPlanets = Map<String, dynamic>.from(output[mainPlanet]!);
                final firstSub = subPlanets.entries.first.value;
                final lastSub = subPlanets.entries.last.value;
                final mahaStart = DateTime.parse(firstSub['start_time']);
                final mahaEnd = DateTime.parse(lastSub['end_time']);
                final mahaDuration = mahaEnd.year - mahaStart.year;
                final mahaPeriod =
                    "${mahaStart.year} - ${mahaEnd.year} ($mahaDuration yrs)";

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: ExpansionTile(
                    collapsedBackgroundColor: Colors.white,
                    backgroundColor: Colors.grey.shade50,
                    title: Text(
                      mainPlanet,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                    subtitle: Text(
                      mahaPeriod,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    trailing: currentMainPlanet == mainPlanet
                        ? const Text(
                      "CURRENT",
                      style: TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    )
                        : null,
                    children: subPlanets.entries.map((entry) {
                      final subName = entry.key;
                      final subData = entry.value;
                      final start = DateTime.parse(subData['start_time']);
                      final end = DateTime.parse(subData['end_time']);
                      final status = _getStatus(start, end);

                      Color statusColor;
                      IconData statusIcon;
                      switch (status) {
                        case 'completed':
                          statusColor = Colors.green;
                          statusIcon = Icons.check_circle;
                          break;
                        case 'current':
                          statusColor = Colors.blue;
                          statusIcon = Icons.radio_button_checked;
                          break;
                        default:
                          statusColor = Colors.orange;
                          statusIcon = Icons.access_time;
                      }

                      return ListTile(
                        leading: Icon(statusIcon, color: statusColor),
                        title: Text(
                          subName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          "${start.year} → ${end.year}",
                          style: const TextStyle(fontSize: 13),
                        ),
                        trailing: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 10),
      child: Container(
        decoration: BoxDecoration(gradient: AppTheme.primaryGradient),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              ),
              const Text(
                'Dasha Timeline',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ),
    );
  }
}
