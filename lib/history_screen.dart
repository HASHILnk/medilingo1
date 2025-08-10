import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'results_screen.dart';
import 'package:intl/intl.dart';
import '../user_provider.dart'; // Import the UserProvider
import 'package:provider/provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Dio _dio = Dio();
  Future<List<dynamic>>? _historyFuture;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _historyFuture = _fetchHistory();
      setState(() {});
    });
  }

  Future<List<dynamic>> _fetchHistory() async {
    // Get the auth token from the provider
    final token = Provider.of<UserProvider>(context, listen: false).token;
    if (token == null) {
      throw Exception('User is not logged in.');
    }

    try {
      final response = await _dio.get(
        'http://192.168.1.2:8000/api/history/', // Use your computer's IP
        // Send the token in the request headers for authentication
        options: Options(
          headers: {
            'Authorization': 'Token $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      // Handle potential 401 Unauthorized error
      if (e.response?.statusCode == 401) {
        print("Authentication error. Please log in again.");
      }
      print("Error fetching history: $e");
      throw Exception('Failed to load history');
    }
  }

  Future<void> _refreshHistory() async {
    // This function will be called by the RefreshIndicator
    setState(() {
      _historyFuture = _fetchHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Failed to load history.\nError: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No history found.'));
          }

          final reports = snapshot.data!;
          // --- WRAP ListView.builder with RefreshIndicator ---
          return RefreshIndicator(
            onRefresh: _refreshHistory,
            child: ListView.builder(
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                final analysisData = report['analysis_data'];
                final date = DateTime.parse(report['analysis_date']);
                final formattedDate = DateFormat('MMMM dd, yyyy - hh:mm a').format(date);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text("Report from: $formattedDate"),
                    subtitle: Text(
                      analysisData['overallSummary'] ?? 'No summary.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResultsScreen(data: analysisData),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}