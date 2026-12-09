/// Represents a school notice fetched from the REST API.
class NoticeModel {
  /// Unique notice identifier.
  final int id;

  /// Notice headline.
  final String title;

  /// Full notice content.
  final String body;

  const NoticeModel({
    required this.id,
    required this.title,
    required this.body,
  });

  /// Deserializes a [NoticeModel] safely from a JSON map.
  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final int parsedId = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    final String? rawTitle = json['title']?.toString().trim();
    final String? rawBody = json['body']?.toString().trim();

    if (rawTitle == null || rawTitle.isEmpty) {
      throw const FormatException('Notice title is missing or empty.');
    }

    return NoticeModel(
      id: parsedId,
      title: rawTitle,
      body: (rawBody == null || rawBody.isEmpty) ? 'No details provided.' : rawBody,
    );
  }

  /// Serializes this notice to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
    };
  }
}
