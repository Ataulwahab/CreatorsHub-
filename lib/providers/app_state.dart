import 'package:flutter/foundation.dart';
import '../models/models.dart';

enum AppScreen { upload, select, generating, results }

class AppState extends ChangeNotifier {
  // Current screen state
  AppScreen currentScreen = AppScreen.upload;
  
  // Media state
  MediaFile? activeMedia;
  List<MediaFile> recentFiles = [];
  
  // Settings state
  AppSettings settings = AppSettings();
  
  // Generated content
  List<SocialPost> generatedPosts = [];
  
  // Loading state
  bool isGenerating = false;
  String generationStatus = '';

  // Navigation Methods
  void navigateToScreen(AppScreen screen) {
    currentScreen = screen;
    notifyListeners();
  }

  void nextScreen() {
    switch (currentScreen) {
      case AppScreen.upload:
        navigateToScreen(AppScreen.select);
        break;
      case AppScreen.select:
        navigateToScreen(AppScreen.generating);
        generatePosts();
        break;
      case AppScreen.generating:
        // Auto-transitions to results
        break;
      case AppScreen.results:
        // Stay on results
        break;
    }
  }

  void previousScreen() {
    switch (currentScreen) {
      case AppScreen.upload:
        // Can't go back from upload
        break;
      case AppScreen.select:
        navigateToScreen(AppScreen.upload);
        break;
      case AppScreen.generating:
        navigateToScreen(AppScreen.select);
        break;
      case AppScreen.results:
        navigateToScreen(AppScreen.select);
        break;
    }
  }

  // Media Management
  void setActiveMedia(MediaFile media) {
    activeMedia = media;
    addToRecentFiles(media);
    notifyListeners();
  }

  void addToRecentFiles(MediaFile media) {
    // Remove if already exists
    recentFiles.removeWhere((f) => f.id == media.id);
    // Add to beginning
    recentFiles.insert(0, media);
    // Keep only last 10
    if (recentFiles.length > 10) {
      recentFiles = recentFiles.sublist(0, 10);
    }
    notifyListeners();
  }

  void loadRecentFile(MediaFile media) {
    setActiveMedia(media);
    navigateToScreen(AppScreen.select);
  }

  // Settings Management
  void updateCustomPrompt(String prompt) {
    settings = settings.copyWith(customPrompt: prompt);
    notifyListeners();
  }

  void updateToneOfVoice(ToneOfVoice tone) {
    settings = settings.copyWith(toneOfVoice: tone);
    notifyListeners();
  }

  void toggleHashtags(bool value) {
    settings = settings.copyWith(includeHashtags: value);
    notifyListeners();
  }

  void togglePlatform(Platform platform) {
    final updated = Set<Platform>.from(settings.selectedPlatforms);
    if (updated.contains(platform)) {
      updated.remove(platform);
    } else {
      updated.add(platform);
    }
    settings = settings.copyWith(selectedPlatforms: updated);
    notifyListeners();
  }

  int get selectedPlatformCount => settings.selectedPlatforms.length;

  bool isPlatformSelected(Platform platform) {
    return settings.selectedPlatforms.contains(platform);
  }

  // Content Generation
  Future<void> generatePosts() async {
    if (activeMedia == null || settings.selectedPlatforms.isEmpty) {
      return;
    }

    isGenerating = true;
    notifyListeners();

    try {
      // Simulate generation with status updates
      generatedPosts = [];

      for (var i = 0; i < settings.selectedPlatforms.length; i++) {
        generationStatus = _getStatusMessage(i);
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 600));

        final platform = settings.selectedPlatforms.elementAt(i);
        final post = _generatePostForPlatform(platform);
        generatedPosts.add(post);
        notifyListeners();
      }

      generationStatus = 'Complete!';
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 300));
      navigateToScreen(AppScreen.results);
    } catch (e) {
      generationStatus = 'Error generating posts';
      notifyListeners();
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  String _getStatusMessage(int index) {
    const messages = [
      'Analyzing media content...',
      'Tailoring LinkedIn caption...',
      'Creating Instagram post...',
      'Generating Reddit discussion...',
      'Crafting X thread...',
    ];
    return messages[index % messages.length];
  }

  SocialPost _generatePostForPlatform(Platform platform) {
    final fileName = activeMedia!.name.split('.').first;
    final customPromptText =
        settings.customPrompt.isNotEmpty ? ' ${settings.customPrompt}' : '';

    switch (platform) {
      case Platform.linkedin:
        return _generateLinkedInPost(fileName, customPromptText);
      case Platform.instagram:
        return _generateInstagramPost(fileName, customPromptText);
      case Platform.reddit:
        return _generateRedditPost(fileName, customPromptText);
      case Platform.twitter:
        return _generateTwitterPost(fileName, customPromptText);
    }
  }

  SocialPost _generateLinkedInPost(String fileName, String prompt) {
    final baseContent = _getToneAdjustedContent(
      'professional',
      'I just created something amazing: $fileName.$prompt\n\nCheck out this incredible creation and let me know what you think!',
    );

    return SocialPost(
      platform: 'LinkedIn',
      title: 'LinkedIn Post',
      content: baseContent,
      hashtags: settings.includeHashtags
          ? ['#innovation', '#creativity', '#creators']
          : null,
    );
  }

  SocialPost _generateInstagramPost(String fileName, String prompt) {
    final baseContent = _getToneAdjustedContent(
      'hype',
      '✨ Check out $fileName! 🎨\n\n$prompt\n\nWhat do you think? Drop a comment! 💬',
    );

    return SocialPost(
      platform: 'Instagram',
      title: 'Instagram Post',
      content: baseContent,
      mediaUrl: activeMedia?.path,
      hashtags: settings.includeHashtags
          ? ['#creator', '#content', '#instagram', '#explore']
          : null,
    );
  }

  SocialPost _generateRedditPost(String fileName, String prompt) {
    final baseContent = _getToneAdjustedContent(
      'informative',
      'Just finished working on $fileName. Here\'s what I learned:\n\n• Point 1: Key insight about the creation\n• Point 2: Technical details\n• Point 3: Results and feedback\n\n$prompt',
    );

    return SocialPost(
      platform: 'Reddit',
      title: 'r/artificial - Created something with AI',
      content: baseContent,
      subreddit: 'r/artificial',
      upvotes: 1200,
      downvotes: 15,
    );
  }

  SocialPost _generateTwitterPost(String fileName, String prompt) {
    final baseContent = _getToneAdjustedContent(
      'hype',
      'Just shipped: $fileName 🚀\n\n$prompt\n\nFeel free to check it out and share your thoughts! #ai #creators',
    );

    return SocialPost(
      platform: 'X (Twitter)',
      title: 'Tweet',
      content: baseContent,
    );
  }

  String _getToneAdjustedContent(String platform, String baseContent) {
    switch (settings.toneOfVoice) {
      case ToneOfVoice.professional:
        return baseContent.replaceAll(
          RegExp(r'🚀|✨|💬|🎨'),
          '',
        );
      case ToneOfVoice.hype:
        return baseContent.replaceAll(RegExp(r'(\.)'), '! 🔥');
      case ToneOfVoice.informative:
        return baseContent;
    }
  }

  // Reset state
  void resetApp() {
    currentScreen = AppScreen.upload;
    activeMedia = null;
    settings = AppSettings();
    generatedPosts = [];
    isGenerating = false;
    generationStatus = '';
    notifyListeners();
  }
}