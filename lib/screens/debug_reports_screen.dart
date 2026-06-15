import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';

class DebugReportsScreen extends StatefulWidget {
  const DebugReportsScreen({super.key});

  @override
  State<DebugReportsScreen> createState() => _DebugReportsScreenState();
}

class _DebugReportsScreenState extends State<DebugReportsScreen> {
  List<Map<String, dynamic>> _rawReports = [];
  bool _isLoading = true;
  String? _studentId;

  @override
  void initState() {
    super.initState();
    _loadRawReports();
  }

  Future<void> _loadRawReports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = AuthService.currentUser;
      if (currentUser == null) {
        throw 'User not logged in';
      }

      // Get user data to fetch studentId
      final userData = await FirebaseService.getUserData(currentUser.uid);
      _studentId = userData?['studentId'] ?? '';

      print('🔍 Debug: Loading raw reports for student: $_studentId');

      // Fetch raw data directly from Firestore
      final snapshot = await FirebaseFirestore.instance
          .collection('all_reports')
          .where('studentId', isEqualTo: _studentId)
          .orderBy('createdAt', descending: true)
          .get();

      final reports = snapshot.docs.map((doc) {
        final data = doc.data();
        data['documentId'] = doc.id; // Add document ID
        return data;
      }).toList();

      print('🔍 Debug: Found ${reports.length} raw reports');

      for (var report in reports) {
        print('─────────────────────────────────');
        print('📄 Report ID: ${report['id']}');
        print('👤 Staff: ${report['staffMemberName']}');
        print('📋 Title: ${report['title']}');
        print('🏷️ Status: ${report['status']}');
        print('⚡ Priority: ${report['priority']}');
        print('─────────────────────────────────');
      }

      setState(() {
        _rawReports = reports;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Debug Error: $e');
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Reports Data'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRawReports,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading raw data from Firebase...'),
                ],
              ),
            )
          : _rawReports.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bug_report,
                          size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'No reports found',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('Student ID: $_studentId'),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Header
                    Card(
                      color: Colors.purple.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Debug Information',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple.shade900,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text('Student ID: $_studentId'),
                            Text('Total Reports: ${_rawReports.length}'),
                            const SizedBox(height: 8),
                            const Text(
                              'This shows RAW data directly from Firebase',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Reports
                    ..._rawReports.map((report) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        child: ExpansionTile(
                          title: Text(
                            report['title'] ?? 'No title',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Staff: ${report['staffMemberName']}'),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                              report['status'] ?? 'unknown')
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getStatusColor(
                                            report['status'] ?? 'unknown'),
                                      ),
                                    ),
                                    child: Text(
                                      'Status: ${report['status'] ?? 'null'}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _getStatusColor(
                                            report['status'] ?? 'unknown'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Priority: ${report['priority'] ?? 'null'}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              color: Colors.grey.shade50,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'RAW FIREBASE DATA:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                  const Divider(),
                                  ..._buildFieldRows(report),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
    );
  }

  List<Widget> _buildFieldRows(Map<String, dynamic> report) {
    final fields = <Widget>[];

    report.forEach((key, value) {
      fields.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 150,
                child: Text(
                  '$key:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value?.toString() ?? 'null',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: key == 'status' ? Colors.red : Colors.black,
                    fontWeight:
                        key == 'status' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });

    return fields;
  }
}
