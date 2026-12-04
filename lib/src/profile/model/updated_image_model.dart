class UploadImageModel {
  int? userId;
  int? templatesCount;
  String? mode;
  String? photoUrl;

  UploadImageModel({
    this.userId,
    this.templatesCount,
    this.mode,
    this.photoUrl,
  });

  UploadImageModel.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    templatesCount = json['templates_count'];
    mode = json['mode'];
    photoUrl = json['photo_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['templates_count'] = templatesCount;
    data['mode'] = mode;
    data['photo_url'] = photoUrl;
    return data;
  }
}
