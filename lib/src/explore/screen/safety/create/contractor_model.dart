class ContractorModel {
  int? id;
  String? name;

  ContractorModel({this.id, this.name});

  ContractorModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int
        ? json['id']
        : int.tryParse(json['id']?.toString() ?? '');
    name = (json['name'] ??
            json['company_name'] ??
            json['contractor_name'] ??
            json['username'] ??
            '')
        .toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
