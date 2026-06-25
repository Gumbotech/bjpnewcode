/// Enum representing different types of media content
enum MediaType {
  /// Video content (mediaType == 'VIDEO' or url ends with .mp4)
  video,

  /// Image / poster content
  image,
}

/// Extension to provide utility methods for MediaType enum
extension MediaTypeExtension on MediaType {
  /// Returns the canonical string representation of the media type
  String get value {
    switch (this) {
      case MediaType.video:
        return 'VIDEO';
      case MediaType.image:
        return 'IMAGE';
    }
  }

  /// Creates a [MediaType] from the raw API string (case-insensitive).
  /// Falls back to [MediaType.image] for any unknown value.
  static MediaType fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'VIDEO':
        return MediaType.video;
      case 'IMAGE':
        return MediaType.image;
      default:
        return MediaType.image;
    }
  }
}
