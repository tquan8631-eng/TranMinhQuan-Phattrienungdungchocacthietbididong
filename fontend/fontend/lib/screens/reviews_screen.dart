import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  bool _withPhoto = false;

  final List<_UiReview> _reviews = [];

  @override
  void initState() {
    super.initState();

    _reviews.addAll(
      AppData.reviews.map(
        (r) => _UiReview(
          userName: r.userName,
          rating: r.rating,
          date: r.date,
          comment: r.comment,
          photoPaths: const [],
        ),
      ),
    );
  }

  Future<void> _openWriteReview() async {
    final result = await Navigator.push<_UiReview>(
      context,
      MaterialPageRoute(
        builder: (_) => const WriteReviewScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        _reviews.insert(0, result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleReviews = _withPhoto
        ? _reviews.where((r) => r.photoPaths.isNotEmpty).toList()
        : _reviews;

    return Scaffold(
      backgroundColor: AppTheme.grey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _withPhoto ? 'Rating and reviews' : '',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_withPhoto) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Rating&Reviews',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 80,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '4.3',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.black,
                              ),
                            ),
                            Text(
                              '23 ratings',
                              style: TextStyle(
                                color: AppTheme.greyText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            _ratingBar(5, 12, 23),
                            _ratingBar(4, 5, 23),
                            _ratingBar(3, 4, 23),
                            _ratingBar(2, 2, 23),
                            _ratingBar(1, 0, 23),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${visibleReviews.length} reviews',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.black,
                      ),
                    ),
                    Row(
                      children: [
                        Checkbox(
                          value: _withPhoto,
                          onChanged: (v) {
                            setState(() {
                              _withPhoto = v ?? false;
                            });
                          },
                          activeColor: AppTheme.black,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        const Text(
                          'With photo',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...visibleReviews.map((review) => _reviewCard(review)),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 24,
            child: FloatingActionButton.extended(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              onPressed: _openWriteReview,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text(
                'Write a review',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingBar(int stars, int count, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: List.generate(
                stars,
                (_) => const Icon(
                  Icons.star,
                  size: 13,
                  color: AppTheme.starColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total > 0 ? count / total : 0,
                minHeight: 6,
                backgroundColor: Colors.transparent,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 18,
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.greyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewCard(_UiReview review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 16, top: 10),
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.userName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.black,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StarRating(rating: review.rating, reviewCount: 0),
                    const Spacer(),
                    Text(
                      review.date,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.greyText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  review.comment,
                  style: const TextStyle(
                    color: AppTheme.black,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                if (review.photoPaths.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: review.photoPaths.map((path) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(
                            File(path),
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Helpful',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.greyText,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.thumb_up_alt_outlined,
                        size: 13,
                        color: AppTheme.greyText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              child: Text(
                review.userName.isNotEmpty
                    ? review.userName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({super.key});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  double _rating = 0;
  final _reviewCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String? _photoPath;

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _photoPath = image.path;
      });
    }
  }

  void _submitReview() {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn số sao.')),
      );
      return;
    }

    if (_reviewCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập bình luận.')),
      );
      return;
    }

    final newReview = _UiReview(
      userName: 'You',
      rating: _rating,
      date: 'Today',
      comment: _reviewCtrl.text.trim(),
      photoPaths: _photoPath == null ? [] : [_photoPath!],
    );

    Navigator.pop(context, newReview);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.grey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Rating and reviews'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'What is you rate?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.black,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _rating = i + 1;
                      });
                    },
                    child: Icon(
                      i < _rating ? Icons.star : Icons.star_border,
                      size: 38,
                      color: AppTheme.starColor,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
              const Text(
                'Please share your opinion\nabout the product',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _reviewCtrl,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Your review',
                  filled: true,
                  fillColor: AppTheme.grey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              if (_photoPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_photoPath!),
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
              ],

              GestureDetector(
                onTap: _takePhoto,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),

              const SizedBox(height: 8),
              const Text(
                'Add your photo',
                style: TextStyle(
                  color: AppTheme.greyText,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 20),
              RedButton(
                text: 'SEND REVIEW',
                onPressed: _submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UiReview {
  final String userName;
  final double rating;
  final String date;
  final String comment;
  final List<String> photoPaths;

  const _UiReview({
    required this.userName,
    required this.rating,
    required this.date,
    required this.comment,
    required this.photoPaths,
  });
}