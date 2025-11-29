import  'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/article.dart';
import '../controllers/news_controller.dart';
import '../pages/detail_page.dart';

class NewsCard extends StatelessWidget {
  final Article article;
  final bool showFavoriteButton;
  final NewsController controller = Get.find<NewsController>();

  NewsCard({super.key, required this.article, this.showFavoriteButton = true});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final shadowColor = isDark
        ? Colors.black.withOpacity(0.3)
        : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white : Colors.black;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.to(
            () => DetailPage(article: article),
            transition: Transition.fadeIn,
            duration: const Duration(milliseconds: 300),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSection(),
                const SizedBox(width: 16),
                _buildContentSection(context, textColor, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Hero(
      tag: 'news_image_${article.url}',
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey[850],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: article.urlToImage.isNotEmpty
              ? Image.network(
                  article.urlToImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildImagePlaceholder(),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildImagePlaceholder();
                  },
                )
              : _buildImagePlaceholder(),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey[800],
      child: Icon(Icons.image_rounded, size: 32, color: Colors.grey[500]),
    );
  }

  Widget _buildContentSection(
    BuildContext context,
    Color textColor,
    bool isDark,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSourceAndTimeInfo(isDark),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (showFavoriteButton) _buildFavoriteButton(isDark),
            ],
          ),
          _buildTitle(textColor),
          const SizedBox(height: 8),
          _buildTimeAgo(isDark),
        ],
      ),
    );
  }

  Widget _buildSourceAndTimeInfo(bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? Colors.orange.withOpacity(0.15) : Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            article.source,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.orange[400],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '12 min reads',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(Color textColor) {
    return Text(
      article.title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: textColor,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildTimeAgo(bool isDark) {
    return Text(
      _formatDate(article.publishedAt),
      style: TextStyle(
        fontSize: 12,
        color: isDark ? Colors.grey[400] : Colors.grey[500],
      ),
    );
  }

  Widget _buildFavoriteButton(bool isDark) {
    return Obx(
      () => SizedBox(
        width: 24,
        height: 24,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => controller.toggleFavorite(article),
            borderRadius: BorderRadius.circular(12),
            child: Icon(
              controller.isFavorite(article)
                  ? Icons.favorite
                  : Icons.favorite_border,
              size: 18,
              color: controller.isFavorite(article)
                  ? Colors.red[400]
                  : (isDark ? Colors.grey[500] : Colors.grey[400]),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      DateTime now = DateTime.now();
      Duration difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays} day ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} min ago';
      } else {
        return '1 min ago';
      }
    } catch (e) {
      return '1 min ago';
    }
  }
}
