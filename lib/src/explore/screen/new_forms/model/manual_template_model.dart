class ManualTemplateModel {
  int? id;
  CategoryDetail? categoryDetail;
  List<Sections>? sections;
  String? name;
  String? description;
  int? createdById;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  int? category;

  ManualTemplateModel(
      {this.id,
        this.categoryDetail,
        this.sections,
        this.name,
        this.description,
        this.createdById,
        this.isActive,
        this.createdAt,
        this.updatedAt,
        this.category});

  ManualTemplateModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryDetail = json['category_detail'] != null
        ? new CategoryDetail.fromJson(json['category_detail'])
        : null;
    if (json['sections'] != null) {
      sections = <Sections>[];
      json['sections'].forEach((v) {
        sections!.add(new Sections.fromJson(v));
      });
    }
    name = json['name'];
    description = json['description'];
    createdById = json['created_by_id'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    category = json['category'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (categoryDetail != null) {
      data['category_detail'] = categoryDetail!.toJson();
    }
    if (sections != null) {
      data['sections'] = sections!.map((v) => v.toJson()).toList();
    }
    data['name'] = name;
    data['description'] = description;
    data['created_by_id'] = createdById;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['category'] = category;
    return data;
  }
}

class CategoryDetail {
  int? id;
  String? name;
  String? code;
  bool? isActive;
  String? createdAt;
  String? updatedAt;

  CategoryDetail(
      {this.id,
        this.name,
        this.code,
        this.isActive,
        this.createdAt,
        this.updatedAt});

  CategoryDetail.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    code = json['code'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['code'] = code;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Sections {
  int? id;
  List<Questions>? questions;
  String? title;
  String? description;
  int? sequence;
  String? createdAt;
  String? updatedAt;
  int? template;

  Sections(
      {this.id,
        this.questions,
        this.title,
        this.description,
        this.sequence,
        this.createdAt,
        this.updatedAt,
        this.template});

  Sections.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['questions'] != null) {
      questions = <Questions>[];
      json['questions'].forEach((v) {
        questions!.add(new Questions.fromJson(v));
      });
    }
    title = json['title'];
    description = json['description'];
    sequence = json['sequence'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    template = json['template'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (questions != null) {
      data['questions'] = questions!.map((v) => v.toJson()).toList();
    }
    data['title'] = title;
    data['description'] = description;
    data['sequence'] = sequence;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['template'] = template;
    return data;
  }
}

class Questions {
  int? id;
  List<Options>? options;
  String? title;
  bool? photoRequired;
  int? sequence;
  String? createdAt;
  String? updatedAt;
  int? section;

  Questions(
      {this.id,
        this.options,
        this.title,
        this.photoRequired,
        this.sequence,
        this.createdAt,
        this.updatedAt,
        this.section});

  Questions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['options'] != null) {
      options = <Options>[];
      json['options'].forEach((v) {
        options!.add(new Options.fromJson(v));
      });
    }
    title = json['title'];
    photoRequired = json['photo_required'];
    sequence = json['sequence'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    section = json['section'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (options != null) {
      data['options'] = options!.map((v) => v.toJson()).toList();
    }
    data['title'] = title;
    data['photo_required'] = photoRequired;
    data['sequence'] = sequence;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['section'] = section;
    return data;
  }
}

class Options {
  int? id;
  String? name;
  String? choice;
  String? createdAt;
  String? updatedAt;
  int? question;

  Options(
      {this.id,
        this.name,
        this.choice,
        this.createdAt,
        this.updatedAt,
        this.question});

  Options.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    choice = json['choice'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    question = json['question'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['choice'] = choice;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['question'] = question;
    return data;
  }
}
