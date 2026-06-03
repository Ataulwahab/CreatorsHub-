import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/clipboard_service.dart';
import '../widgets/custom_widgets.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({Key? key}) : super(key: key);

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final Map<int, bool> _copiedStates = {};

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                'Generated Posts',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Custom variations for ${appState.activeMedia?.name ?? 'your content'}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        // Posts Grid
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: appState.generatedPosts.length,
            itemBuilder: (context, index) {
              final post = appState.generatedPosts[index];
              final isCopied = _copiedStates[index] ?? false;

              switch (post.platform) {
                case 'LinkedIn':
                  return _buildLinkedInCard(post, index, isCopied);
                case 'Instagram':
                  return _buildInstagramCard(post, index, isCopied);
                case 'Reddit':
                  return _buildRedditCard(post, index, isCopied);
                case 'X (Twitter)':
                  return _buildTwitterCard(post, index, isCopied);
                default:
                  return const SizedBox();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLinkedInCard(SocialPost post, int index, bool isCopied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphicContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.linkedinBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          '💼',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LinkedIn',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Professional Post',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.linkedinBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                _buildCopyButton(post.content, index, isCopied),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppColors.mediumGray),
            const SizedBox(height: 12),
            Text(
              post.content,
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            if (post.hashtags != null && post.hashtags!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: post.hashtags!
                    .map(
                      (tag) => Text(
                        tag,
                        style: const TextStyle(
                          color: AppColors.electricPurple,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInstagramCard(SocialPost post, int index, bool isCopied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphicContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.instagramGradientStart,
                              AppColors.instagramGradientEnd,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            '📸',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Instagram',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'creator_hub',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Icon(Icons.more_vert, color: AppColors.textSecondary),
                ],
              ),
            ),
      
            // Media
            if (post.mediaUrl != null)
              SizedBox(
                width: double.infinity,
                height: 300,
                child: Container(
                  color: AppColors.mediumGray,
                  child: Image.file(
                    File(post.mediaUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
      
            // Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.favorite_outline,
                      color: AppColors.textSecondary),
                  const SizedBox(width: 16),
                  const Icon(Icons.chat_bubble_outline,
                      color: AppColors.textSecondary),
                  const SizedBox(width: 16),
                  const Icon(Icons.send, color: AppColors.textSecondary),
                  const Spacer(),
                  Icon(
                    Icons.bookmark_outline,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
      
            // Caption
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.content,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                  if (post.hashtags != null && post.hashtags!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: post.hashtags!
                          .map(
                            (tag) => Text(
                              tag,
                              style: const TextStyle(
                                color: AppColors.electricPurple,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
      
            // Copy Button
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: _buildCopyButton(post.content, index, isCopied, fullWidth: true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRedditCard(SocialPost post, int index, bool isCopied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphicContainer(
        
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subreddit Header
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.redditOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.redditOrange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Center(
                      child: Text(
                        '🤖',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    post.subreddit ?? 'r/artificial',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
      
            // Post Title
            Text(
              post.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
      
            // Post Content
            Text(
              post.content,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
      
            // Vote Buttons
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.mediumGray,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_upward,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${post.upvotes ?? 0}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_downward,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${post.downvotes ?? 0}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildCopyButton(post.content, index, isCopied, fullWidth: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwitterCard(SocialPost post, int index, bool isCopied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphicContainer(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.twitterBlack.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '𝕏',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CreatorHub',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          '@creatorhub',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Icon(Icons.more_vert, color: AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.content,
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTwitterAction(Icons.comment_outlined, '12'),
                _buildTwitterAction(Icons.repeat, '45'),
                _buildTwitterAction(Icons.favorite_outline, '234'),
                _buildTwitterAction(Icons.share_outlined, ''),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _buildCopyButton(post.content, index, isCopied, fullWidth: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwitterAction(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        if (count.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(
            count,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCopyButton(String content, int index, bool isCopied, {bool fullWidth = false}) {
    final button = GestureDetector(
      onTap: () async {
        await ClipboardService.copyToClipboard(content);
        setState(() {
          _copiedStates[index] = true;
        });
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _copiedStates[index] = false;
            });
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCopied
              ? AppColors.success
              : AppColors.electricPurple,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCopied ? Icons.check : Icons.content_copy,
              size: 14,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              isCopied ? 'Copied!' : 'Copy',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );

    return fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

extension on GlassmorphicContainer {
  GlassmorphicContainer copyWith({
    EdgeInsetsGeometry? margin,
  }) {
    return GlassmorphicContainer(
      padding: padding,
      blurStrength: blurStrength,
      opacity: opacity,
      borderRadius: borderRadius,
      child: Container(
        margin: margin,
        child: child,
      ),
    );
  }
}