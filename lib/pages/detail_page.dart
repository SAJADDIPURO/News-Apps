import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../controllers/news_controller.dart';

class DetailPage extends StatefulWidget {
  final Article article;
  DetailPage({required this.article});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final NewsController controller = Get.find<NewsController>();
  Offset fabPosition = Offset(20, 80); // posisi awal tombol bulat

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Detail Berita'),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isFavorite(widget.article)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: controller.isFavorite(widget.article)
                    ? Colors.red
                    : null,
              ),
              onPressed: () => controller.toggleFavorite(widget.article),
            ),
          ),
          IconButton(icon: Icon(Icons.share), onPressed: () => _shareArticle()),
        ],
      ),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF14532d), Color(0xFF064e3b)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Konten utama
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.article.urlToImage.isNotEmpty)
                  Hero(
                    tag: widget.article.url,
                    child: Container(
                      width: double.infinity,
                      height: 250,
                      child: Image.network(
                        widget.article.urlToImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported,
                                size: 64,
                                color: Colors.grey[600],
                              ),
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[300],
                            child: Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.article.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.source, size: 16, color: Colors.white70),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.article.source,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          Text(
                            _formatDate(widget.article.publishedAt),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      if (widget.article.author.isNotEmpty &&
                          widget.article.author != 'Unknown Author')
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person,
                                size: 16,
                                color: Colors.white70,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Oleh: ${widget.article.author}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 16),
                      Divider(color: Colors.white24),
                      SizedBox(height: 16),
                      Text(
                        widget.article.description,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16),
                      if (widget.article.content.isNotEmpty &&
                          widget.article.content != widget.article.description)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Konten:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              widget.article.content,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 16),
                          ],
                        ),
                      Container(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchURL(widget.article.url),
                          icon: Icon(Icons.open_in_browser),
                          label: Text('Baca Selengkapnya'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.green[900],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tombol bulat kecil yang bisa di-drag
          Positioned(
            left: fabPosition.dx,
            top: fabPosition.dy,
            child: DraggableFloatingActionButton(
              initialOffset: fabPosition,
              onPositionChanged: (offset) {
                setState(() {
                  fabPosition = offset;
                });
              },
              onTap: () {
                Get.offAllNamed('/'); // Kembali ke home page
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _launchURL(String url) async {
    if (url.isNotEmpty) {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'Error',
          'Tidak dapat membuka link',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void _shareArticle() {
    Get.snackbar(
      'Berbagi',
      'Fitur berbagi akan segera tersedia',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

// Widget tombol bulat kecil yang bisa di-drag
class DraggableFloatingActionButton extends StatefulWidget {
  final Offset initialOffset;
  final void Function(Offset) onPositionChanged;
  final VoidCallback onTap;

  const DraggableFloatingActionButton({
    required this.initialOffset,
    required this.onPositionChanged,
    required this.onTap,
  });

  @override
  State<DraggableFloatingActionButton> createState() =>
      _DraggableFloatingActionButtonState();
}

class _DraggableFloatingActionButtonState
    extends State<DraggableFloatingActionButton> {
  late Offset position;

  @override
  void initState() {
    super.initState();
    position = widget.initialOffset;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        final size = MediaQuery.of(context).size;
        setState(() {
          position += details.delta;
          // Batas drag agar tidak keluar layar
          position = Offset(
            position.dx.clamp(10, size.width - 58),
            position.dy.clamp(40, size.height - 58),
          );
        });
        widget.onPositionChanged(position);
      },
      onTap: widget.onTap,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white, // Warna putih
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(Icons.arrow_back, color: Colors.green[900]), // Ikon hijau
        ),
      ),
    );
  }
}
