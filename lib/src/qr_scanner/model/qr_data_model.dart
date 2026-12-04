class QRDataModel {
  final String rawData;
  final String? title;
  final String? description;
  final DateTime? scannedAt;

  QRDataModel({
    required this.rawData,
    this.title,
    this.description,
    this.scannedAt,
  });

  factory QRDataModel.fromJson(Map<String, dynamic> json) {
    return QRDataModel(
      rawData: json['rawData'] ?? '',
      title: json['title'],
      description: json['description'],
      scannedAt:
          json['scannedAt'] != null ? DateTime.parse(json['scannedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rawData': rawData,
      'title': title,
      'description': description,
      'scannedAt': scannedAt?.toIso8601String(),
    };
  }

  // Parse different types of QR data
  static QRDataModel parseQRData(String data) {
    // Check if it's a URL
    if (data.startsWith('http://') || data.startsWith('https://')) {
      return QRDataModel(
        rawData: data,
        title: 'URL',
        description: 'Web link',
        scannedAt: DateTime.now(),
      );
    }

    // Check if it's an email
    if (data.startsWith('mailto:')) {
      return QRDataModel(
        rawData: data,
        title: 'Email',
        description: 'Email address',
        scannedAt: DateTime.now(),
      );
    }

    // Check if it's a phone number
    if (data.startsWith('tel:')) {
      return QRDataModel(
        rawData: data,
        title: 'Phone Number',
        description: 'Phone number',
        scannedAt: DateTime.now(),
      );
    }

    // Default to text
    return QRDataModel(
      rawData: data,
      title: 'Text',
      description: 'Plain text',
      scannedAt: DateTime.now(),
    );
  }
}
