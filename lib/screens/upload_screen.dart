import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/media_service.dart';
import '../widgets/custom_widgets.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key);

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final MediaService mediaService = MediaService();
  bool isDragging = false;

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
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.electricPurple,
                      AppColors.lightPurple,
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    '✨',
                    style: TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'CreatorHub',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload your creative content',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        // Main content
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              // Upload Zone
              GestureDetector(
                onTap: () => _showUploadOptions(context),
                child: MouseRegion(
                  onEnter: (_) => setState(() => isDragging = true),
                  onExit: (_) => setState(() => isDragging = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: isDragging
                          ? AppColors.electricPurple.withOpacity(0.1)
                          : AppColors.darkGray,
                      border: Border.all(
                        color: isDragging
                            ? AppColors.electricPurple
                            : AppColors.mediumGray,
                        width: 2,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 48,
                          color: isDragging
                              ? AppColors.electricPurple
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Drag and drop your media',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'or tap to browse',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Supports: JPG, PNG, MP4, MOV',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Quick Actions
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickImage(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.darkGray,
                          border: Border.all(color: AppColors.mediumGray),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.image, color: AppColors.electricPurple),
                            SizedBox(height: 8),
                            Text(
                              'Image',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickVideo(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.darkGray,
                          border: Border.all(color: AppColors.mediumGray),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.videocam,
                                color: AppColors.electricPurple),
                            SizedBox(height: 8),
                            Text(
                              'Video',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Recent Files
              if (appState.recentFiles.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Recent Files',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                ...appState.recentFiles.take(5).map((file) {
                  return RecentFileItem(
                    name: file.name,
                    size: file.displaySize,
                    isImage: file.type == MediaType.image,
                    onTap: () => appState.loadRecentFile(file),
                  );
                }).toList(),
              ],

              const SizedBox(height: 24),

              // Cloud Storage Status
              GlassmorphicContainer(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_done,
                      color: AppColors.electricPurple,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cloud Storage',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '2.4 GB of 15 GB used',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: const LinearProgressIndicator(
                              value: 0.16,
                              minHeight: 4,
                              backgroundColor: AppColors.mediumGray,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.electricPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }

  void _showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkGray,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image, color: AppColors.electricPurple),
              title: const Text('Pick Image'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.videocam, color: AppColors.electricPurple),
              title: const Text('Pick Video'),
              onTap: () {
                Navigator.pop(context);
                _pickVideo();
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.folder, color: AppColors.electricPurple),
              title: const Text('Pick Any File'),
              onTap: () {
                Navigator.pop(context);
                _pickAnyFile();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final media = await mediaService.pickImage();
    if (media != null && mounted) {
      Provider.of<AppState>(context, listen: false).setActiveMedia(media);
      Provider.of<AppState>(context, listen: false)
          .navigateToScreen(AppScreen.select);
    }
  }

  Future<void> _pickVideo() async {
    final media = await mediaService.pickVideo();
    if (media != null && mounted) {
      Provider.of<AppState>(context, listen: false).setActiveMedia(media);
      Provider.of<AppState>(context, listen: false)
          .navigateToScreen(AppScreen.select);
    }
  }

  Future<void> _pickAnyFile() async {
    final media = await mediaService.pickAnyFile();
    if (media != null && mounted) {
      Provider.of<AppState>(context, listen: false).setActiveMedia(media);
      Provider.of<AppState>(context, listen: false)
          .navigateToScreen(AppScreen.select);
    }
  }
}