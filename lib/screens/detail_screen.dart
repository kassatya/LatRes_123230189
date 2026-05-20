import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article_model.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  final int id;
  final String type;

  const DetailScreen({super.key, required this.id, required this.type});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<ArticleModel> _future;

  String get _appBarTitle {
    switch (widget.type) {
      case 'News':
        return 'News Detail';
      case 'Blog':
        return 'Blog Detail';
      case 'Report':
        return 'Report Detail';
      default:
        return 'Detail';
    }
  }

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchDetail(widget.type, widget.id);
  }

  String _formatDate(String rawDate) {
    try {
      final dt = DateTime.parse(rawDate);
      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return rawDate;
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_appBarTitle)),
      body: FutureBuilder<ArticleModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red)),
                ],
              ),
            );
          }

          final item = snapshot.data!;

          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Image
                    if (item.imageUrl.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 240,
                          color: Colors.grey[200],
                          child:
                              const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 160,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported,
                              size: 48, color: Colors.grey),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Meta info
                          if (item.newsSite.isNotEmpty)
                            Row(
                              children: [
                                const Icon(Icons.source,
                                    size: 14, color: Colors.blueGrey),
                                const SizedBox(width: 6),
                                Text(
                                  item.newsSite,
                                  style: const TextStyle(
                                    color: Colors.blueGrey,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                _formatDate(item.publishedAt),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),

                          const Divider(height: 32),

                          // Summary
                          if (item.summary.isNotEmpty)
                            Text(
                              item.summary,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.7,
                              ),
                            ),

                          const SizedBox(height: 80), // Space for FAB
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Floating Action Button
              if (item.url.isNotEmpty)
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: FloatingActionButton.extended(
                    onPressed: () => _openUrl(item.url),
                    backgroundColor: const Color(0xFF1A1A2E),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('See more...'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
