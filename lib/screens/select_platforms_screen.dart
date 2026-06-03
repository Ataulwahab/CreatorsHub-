import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'dart:io';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/custom_widgets.dart';

class SelectPlatformsScreen extends StatefulWidget {
  const SelectPlatformsScreen({Key? key}) : super(key: key);

  @override
  State<SelectPlatformsScreen> createState() => _SelectPlatformsScreenState();
}

class _SelectPlatformsScreenState extends State<SelectPlatformsScreen> {
  final TextEditingController _promptController = TextEditingController();
  ToneOfVoice _selectedTone = ToneOfVoice.professional;
  bool _includeHashtags = true;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _promptController.text = appState.settings.customPrompt;
    _selectedTone = appState.settings.toneOfVoice;
    _includeHashtags = appState.settings.includeHashtags;
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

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
                'Select Platforms',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose where to post your content',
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
              // Media Preview
              if (appState.activeMedia != null) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Preview',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.darkGray,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.mediumGray),
                  ),
                  child: _buildMediaPreview(appState.activeMedia!),
                ),
                const SizedBox(height: 24),
              ],

              // Platform Selection
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Social Platforms',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  PlatformCard(
                    name: 'LinkedIn',
                    icon: '💼',
                    isSelected:
                        appState.isPlatformSelected(Platform.linkedin),
                    onTap: () =>
                        appState.togglePlatform(Platform.linkedin),
                    primaryColor: AppColors.linkedinBlue,
                  ),
                  PlatformCard(
                    name: 'Instagram',
                    icon: '📸',
                    isSelected:
                        appState.isPlatformSelected(Platform.instagram),
                    onTap: () =>
                        appState.togglePlatform(Platform.instagram),
                    primaryColor: AppColors.instagramGradientEnd,
                  ),
                  PlatformCard(
                    name: 'Reddit',
                    icon: '🤖',
                    isSelected: appState.isPlatformSelected(Platform.reddit),
                    onTap: () => appState.togglePlatform(Platform.reddit),
                    primaryColor: AppColors.redditOrange,
                  ),
                  PlatformCard(
                    name: 'X (Twitter)',
                    icon: '𝕏',
                    isSelected: appState.isPlatformSelected(Platform.twitter),
                    onTap: () => appState.togglePlatform(Platform.twitter),
                    primaryColor: AppColors.twitterBlack,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Settings Grid
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Customization',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              // Custom Prompt
              TextField(
                controller: _promptController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText:
                      'Add a custom prompt to personalize your posts...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.darkGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.mediumGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.mediumGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.electricPurple,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (value) {
                  appState.updateCustomPrompt(value);
                },
              ),

              const SizedBox(height: 16),

              // Tone of Voice
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tone of Voice',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildToneButton(
                          'Professional',
                          ToneOfVoice.professional,
                          appState,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildToneButton(
                          'Hype',
                          ToneOfVoice.hype,
                          appState,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildToneButton(
                          'Informative',
                          ToneOfVoice.informative,
                          appState,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Hashtags Toggle
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.darkGray,
                  border: Border.all(color: AppColors.mediumGray),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Include Hashtags',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Add relevant hashtags to your posts',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _includeHashtags,
                      onChanged: (value) {
                        setState(() => _includeHashtags = value);
                        appState.toggleHashtags(value);
                      },
                      activeColor: AppColors.electricPurple,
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

  Widget _buildMediaPreview(MediaFile media) {
    if (media.type == MediaType.image) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          media.file,
          fit: BoxFit.cover,
        ),
      );
    } else if (media.type == MediaType.video) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: AppColors.mediumGray,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.videocam,
                color: AppColors.electricPurple,
                size: 48,
              ),
              const SizedBox(height: 8),
              Text(
                media.name,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return Container();
  }

  Widget _buildToneButton(
    String label,
    ToneOfVoice tone,
    AppState appState,
  ) {
    final isSelected = _selectedTone == tone;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTone = tone);
        appState.updateToneOfVoice(tone);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.electricPurple : AppColors.darkGray,
          border: Border.all(
            color: isSelected
                ? AppColors.electricPurple
                : AppColors.mediumGray,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}