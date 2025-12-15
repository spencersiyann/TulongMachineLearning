import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'severity_engine.dart';

class PreviewScreen extends StatefulWidget {
  final String imagePath;

  const PreviewScreen({super.key, required this.imagePath});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _isAnalyzing = false;
  String? _status;
  double? _confidence;
  String? _disasterType;
  double? _typeConfidence;
  String? _error;
  final SeverityEngine _severityEngine = RuleBasedSeverityEngine();

  Future<void> _analyzeImage() async {
    setState(() {
      _isAnalyzing = true;
      _error = null;
      _status = null;
      _confidence = null;
      _disasterType = null;
      _typeConfidence = null;
    });

    try {
      // Read image file as bytes
      final imageFile = File(widget.imagePath);
      final imageBytes = await imageFile.readAsBytes();

      // Use severity engine to assess the image
      final result = await _severityEngine.assess(imageBytes);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _status = result.severityStatus;
          _confidence = result.severityConfidence;
          _disasterType = result.disasterType;
          _typeConfidence = result.typeConfidence;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          // Clean error message - remove HTML tags and long stack traces
          String errorMsg = e.toString();
          
          // Remove common prefixes
          if (errorMsg.startsWith('Exception: ')) {
            errorMsg = errorMsg.substring(11);
          }
          
          // Remove HTML content if present
          if (errorMsg.contains('<html>') || errorMsg.contains('<!DOCTYPE')) {
            errorMsg = 'Server error. Please check your internet connection and try again.';
          }
          
          // Limit error message length
          if (errorMsg.length > 200) {
            errorMsg = errorMsg.substring(0, 200) + '...';
          }
          
          _error = errorMsg;
        });
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'HIGH':
        return Colors.red;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.green;
      case 'NONE':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getDisasterIcon(String disasterType) {
    switch (disasterType.toLowerCase()) {
      case 'wildfire':
        return Icons.local_fire_department;
      case 'flood':
        return Icons.water_drop;
      case 'earthquake':
        return Icons.landscape;
      case 'cyclone':
        return Icons.storm;
      default:
        return Icons.warning;
    }
  }

  String _getDisasterDisplayName(String disasterType) {
    switch (disasterType.toLowerCase()) {
      case 'wildfire':
        return 'Wildfire';
      case 'flood':
        return 'Flood';
      case 'earthquake':
        return 'Earthquake';
      case 'cyclone':
        return 'Cyclone';
      default:
        return disasterType;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Preview'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Preview
            Container(
              height: 300,
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Analyze Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : _analyzeImage,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.analytics, size: 24),
                  label: Text(
                    _isAnalyzing ? 'Analyzing...' : 'Analyze Image',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Loading Indicator
            if (_isAnalyzing)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    SpinKitFadingCircle(
                      color: Theme.of(context).colorScheme.primary,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Analyzing image...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Detecting incidents and assessing severity',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),

            // Error Display
            if (_error != null && !_isAnalyzing)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade700,
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Error',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.red.shade700,
                            ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _analyzeImage,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Results Display - Only Disaster Type and Status
            if (_status != null && !_isAnalyzing)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Show "No Disaster Detected" for NONE status
                    if (_status == 'NONE')
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.blue,
                            width: 3,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: Colors.blue,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No Disaster Detected',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'This appears to be a normal photo.\nNo disaster indicators found.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.blue.shade700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Show disaster type and severity for actual disasters
                    if (_status != 'NONE') ...[
                      // Disaster Type Badge
                      if (_disasterType != null && _disasterType != 'unknown' && _disasterType != 'none')
                        Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getDisasterIcon(_disasterType!),
                              color: Theme.of(context).colorScheme.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Disaster Type',
                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                    Text(
                                      _getDisasterDisplayName(_disasterType!),
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_disasterType != null && _disasterType != 'unknown' && _disasterType != 'none')
                        const SizedBox(height: 24),
                      
                      // Severity Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(_status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(_status),
                            width: 3,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Severity Status',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _status!,
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusColor(_status),
                                    letterSpacing: 1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),

                    // Analyze Again Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _analyzeImage,
                        icon: const Icon(Icons.refresh, size: 20),
                        label: const Text(
                          'Analyze Again',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
