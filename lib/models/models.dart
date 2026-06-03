import 'dart:io';

enum MediaType { image, video, unknown }

enum ToneOfVoice { professional, hype, informative }

enum Platform { linkedin, instagram, reddit, twitter }

class MediaFile {
  final String id;
  final String name;
  final String path;
  final File file;
  final MediaType type;
  final int sizeInBytes;
  final DateTime uploadedAt;
  final String? duration; // For videos

  MediaFile({
    required this.id,
    required this.name,
    required this.path,
    required this.file,
    required this.type,
    required this.sizeInBytes,
    required this.uploadedAt,
    this.duration,
  });

  String get displaySize {
    if (sizeInBytes < 1024) return '${sizeInBytes}B';
    if (sizeInBytes < 1024 * 1024) return '${(sizeInBytes / 1024).toStringAsFixed(1)}KB';
    return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  factory MediaFile.fromFile(File file, {String? duration}) {
    final name = file.path.split('/').last;
    final ext = name.split('.').last.toLowerCase();
    
    MediaType type = MediaType.unknown;
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext)) {
      type = MediaType.image;
    } else if (['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext)) {
      type = MediaType.video;
    }

    return MediaFile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      path: file.path,
      file: file,
      type: type,
      sizeInBytes: file.lengthSync(),
      uploadedAt: DateTime.now(),
      duration: duration,
    );
  }
}

class SocialPost {
  final String platform;
  final String title;
  final String content;
  final String? mediaUrl;
  final List<String>? hashtags;
  final int? upvotes;
  final int? downvotes;
  final String? subreddit;

  SocialPost({
    required this.platform,
    required this.title,
    required this.content,
    this.mediaUrl,
    this.hashtags,
    this.upvotes,
    this.downvotes,
    this.subreddit,
  });
}

class AppSettings {
  final String customPrompt;
  final ToneOfVoice toneOfVoice;
  final bool includeHashtags;
  final Set<Platform> selectedPlatforms;

  AppSettings({
    this.customPrompt = '',
    this.toneOfVoice = ToneOfVoice.professional,
    this.includeHashtags = true,
    Set<Platform>? selectedPlatforms,
  }) : selectedPlatforms = selectedPlatforms ?? {};

  AppSettings copyWith({
    String? customPrompt,
    ToneOfVoice? toneOfVoice,
    bool? includeHashtags,
    Set<Platform>? selectedPlatforms,
  }) {
    return AppSettings(
      customPrompt: customPrompt ?? this.customPrompt,
      toneOfVoice: toneOfVoice ?? this.toneOfVoice,
      includeHashtags: includeHashtags ?? this.includeHashtags,
      selectedPlatforms: selectedPlatforms ?? this.selectedPlatforms,
    );
  }
}