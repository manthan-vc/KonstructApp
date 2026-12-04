class ProfileModel {
  String? tokenType;
  int? exp;
  int? iat;
  String? jti;
  int? userId;
  String? username;
  String? email;
  String? phoneNumber;
  bool? hasAccess;
  bool? isClient;
  bool? isManager;
  int? org;
  dynamic company;
  dynamic entity;
  bool? superadmin;
  String? photo;
  String? profileImage;
  String? signatureUrl;
  dynamic signatureWidth;
  dynamic signatureHeight;
  bool? isSafetyOfficer;
  String? userType;
  String? contractorName;
  List<String>? roles;
  List<Accesses>? accesses;

  ProfileModel({
    this.tokenType,
    this.exp,
    this.iat,
    this.jti,
    this.userId,
    this.username,
    this.email,
    this.phoneNumber,
    this.hasAccess,
    this.isClient,
    this.isManager,
    this.org,
    this.company,
    this.entity,
    this.superadmin,
    this.photo,
    this.profileImage,
    this.signatureUrl,
    this.signatureWidth,
    this.signatureHeight,
    this.isSafetyOfficer,
    this.userType,
    this.contractorName,
    this.roles,
    this.accesses,
  });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    tokenType = json['token_type'];
    exp = json['exp'];
    iat = json['iat'];
    jti = json['jti'];
    userId = json['user_id'];
    username = json['username'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    hasAccess = json['has_access'];
    isClient = json['is_client'];
    isManager = json['is_manager'];
    org = json['org'];
    company = json['company'];
    entity = json['entity'];
    superadmin = json['superadmin'];
    photo = json['photo'];
    profileImage = json['profile_image'];
    signatureUrl = json['signature_url'];
    signatureWidth = json['signature_width'];
    signatureHeight = json['signature_height'];
    isSafetyOfficer = json['is_safetyOfficer'];
    userType = json['user_type'];
    contractorName = json['contractor_name'];
    roles = json['roles'] != null ? json['roles'].cast<String>() : null;
    if (json['accesses'] != null) {
      accesses = <Accesses>[];
      json['accesses'].forEach((v) {
        accesses!.add(Accesses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token_type'] = tokenType;
    data['exp'] = exp;
    data['iat'] = iat;
    data['jti'] = jti;
    data['user_id'] = userId;
    data['username'] = username;
    data['email'] = email;
    data['phone_number'] = phoneNumber;
    data['has_access'] = hasAccess;
    data['is_client'] = isClient;
    data['is_manager'] = isManager;
    data['org'] = org;
    data['company'] = company;
    data['entity'] = entity;
    data['superadmin'] = superadmin;
    data['photo'] = photo;
    data['profile_image'] = profileImage;
    data['signature_url'] = signatureUrl;
    data['signature_width'] = signatureWidth;
    data['signature_height'] = signatureHeight;
    data['is_safetyOfficer'] = isSafetyOfficer;
    data['user_type'] = userType;
    data['contractor_name'] = contractorName;
    data['roles'] = roles;
    if (accesses != null) {
      data['accesses'] = accesses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Accesses {
  int? projectId;
  String? projectName;
  dynamic buildingId;
  String? buildingName;
  dynamic zoneId;
  String? zoneName;
  dynamic flatId;
  String? flatName;
  int? category;
  dynamic categoryDetail;
  dynamic categoryLevel1;
  String? categoryLevel1Name;
  dynamic categoryLevel2;
  String? categoryLevel2Name;
  dynamic categoryLevel3;
  String? categoryLevel3Name;
  dynamic categoryLevel4;
  String? categoryLevel4Name;
  dynamic categoryLevel5;
  String? categoryLevel5Name;
  dynamic categoryLevel6;
  String? categoryLevel6Name;
  List<String>? roles;
  bool? active;
  bool? allCat;

  Accesses({
    this.projectId,
    this.projectName,
    this.buildingId,
    this.buildingName,
    this.zoneId,
    this.zoneName,
    this.flatId,
    this.flatName,
    this.category,
    this.categoryDetail,
    this.categoryLevel1,
    this.categoryLevel1Name,
    this.categoryLevel2,
    this.categoryLevel2Name,
    this.categoryLevel3,
    this.categoryLevel3Name,
    this.categoryLevel4,
    this.categoryLevel4Name,
    this.categoryLevel5,
    this.categoryLevel5Name,
    this.categoryLevel6,
    this.categoryLevel6Name,
    this.roles,
    this.active,
    this.allCat,
  });

  Accesses.fromJson(Map<String, dynamic> json) {
    projectId = json['project_id'] ?? json['id'];
    projectName = (json['project_name'] != null &&
            json['project_name'].toString().trim().isNotEmpty)
        ? json['project_name'].toString()
        : (json['name'] != null && json['name'].toString().trim().isNotEmpty)
            ? json['name'].toString()
            : (json['projectName'] != null &&
                    json['projectName'].toString().trim().isNotEmpty)
                ? json['projectName'].toString()
                : null;
    buildingId = json['building_id'];
    buildingName = json['building_name'];
    zoneId = json['zone_id'];
    zoneName = json['zone_name'];
    flatId = json['flat_id'];
    flatName = json['flat_name'];
    category = json['category'];
    categoryDetail = json['category_detail'];
    categoryLevel1 = json['category_level1'];
    categoryLevel1Name = json['category_level1_name'];
    categoryLevel2 = json['category_level2'];
    categoryLevel2Name = json['category_level2_name'];
    categoryLevel3 = json['category_level3'];
    categoryLevel3Name = json['category_level3_name'];
    categoryLevel4 = json['category_level4'];
    categoryLevel4Name = json['category_level4_name'];
    categoryLevel5 = json['category_level5'];
    categoryLevel5Name = json['category_level5_name'];
    categoryLevel6 = json['category_level6'];
    categoryLevel6Name = json['category_level6_name'];
    roles = json['roles'] != null ? json['roles'].cast<String>() : null;
    active = json['active'];
    allCat = json['all_cat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['project_id'] = projectId;
    data['project_name'] = projectName;
    data['building_id'] = buildingId;
    data['building_name'] = buildingName;
    data['zone_id'] = zoneId;
    data['zone_name'] = zoneName;
    data['flat_id'] = flatId;
    data['flat_name'] = flatName;
    data['category'] = category;
    data['category_detail'] = categoryDetail;
    data['category_level1'] = categoryLevel1;
    data['category_level1_name'] = categoryLevel1Name;
    data['category_level2'] = categoryLevel2;
    data['category_level2_name'] = categoryLevel2Name;
    data['category_level3'] = categoryLevel3;
    data['category_level3_name'] = categoryLevel3Name;
    data['category_level4'] = categoryLevel4;
    data['category_level4_name'] = categoryLevel4Name;
    data['category_level5'] = categoryLevel5;
    data['category_level5_name'] = categoryLevel5Name;
    data['category_level6'] = categoryLevel6;
    data['category_level6_name'] = categoryLevel6Name;
    data['roles'] = roles;
    data['active'] = active;
    data['all_cat'] = allCat;
    return data;
  }
}
