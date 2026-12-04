class ApplicationUrl {
  static const String baseUrl = 'https://konstruct.world/';
  static const String baseUrlUser = 'https://konstruct.world/users/';
  static const String baseUrlProject = 'https://konstruct.world/projects/';
  static const String baseUrlOrg = 'https://konstruct.world/organizations/';
  static const String baseUrlCheckList = 'https://konstruct.world/checklists/';

  static const String login = '${baseUrlUser}token/';
  static const String tokenRefresh = '${baseUrlUser}token/refresh/';
  static const String projectByUser =
      '${baseUrlProject}user-stage-role/get-projects-by-user/';
  static const String firebaseToken =
      '${baseUrlCheckList}notifications/devices/register/';
  static const String userDeviceRegister =
      '${baseUrlUser}devices/register/';
  static const String notifications = '${baseUrlCheckList}notifications/';
  static const String userGroups = '${baseUrlUser}user-groups/';

  //checklist
  static const String checkList = '${baseUrlCheckList}transfer-getchchklist/?';
  static const String checkListStatus = '${baseUrlCheckList}flat-report/';
  static const String checkListTFU = '${baseUrlProject}projects/';
  static const String checkListQuestion = '${baseUrlCheckList}checklist-items/';
  static const String roomTypeList = '${baseUrlProject}rooms/';
  static const String checkListPurpose =
      '${baseUrlProject}purpose/get-purpose-details-by-project-id/';
  static const String checkListPhase = '${baseUrlProject}phases/by-purpose/';
  static const String checkListStage = '${baseUrlProject}stages/by_phase/';
  static const String checkListCategory =
      '${baseUrlProject}category-tree-by-project/?project=';
  static const String checkListRooms =
      '${baseUrlProject}rooms/by_project/?project_id=';
  static const String submitUserCreatedChecklist =
      '${baseUrlCheckList}user-generated-checklists/';

  static const String towerByProject = '${baseUrlProject}';
  static const String levelByFlat = '${baseUrlProject}levels-with-flats/';

  //Forms
  static const String projectListForms =
      '${baseUrlProject}projects/by_ownership/?organization_id=';

  static const String fetchSchedule =
      "${baseUrlCheckList}scheduling/my/?project_id=";
  static const String submitSchedule =
      "${baseUrlCheckList}Decsion-makeing-forSuer-Inspector/";

  static const String phaseByProject = "${baseUrlProject}phases/by-project/";
}
