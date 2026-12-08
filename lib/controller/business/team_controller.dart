import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/team_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/team_member.dart';
import 'package:zolan/model/common/load_state.dart';

class TeamController extends GetxController with ZlNotices {
  TeamController(this._team, this._business);

  final TeamRepository _team;
  final BusinessRepository _business;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TeamMember> members = <TeamMember>[].obs;
  final RxList<TeamRole> roles = <TeamRole>[].obs;
  final RxList<BusinessOption> genders = <BusinessOption>[].obs;
  final RxString query = ''.obs;
  final RxnString busyId = RxnString();
  final RxSet<String> collapsingIds = <String>{}.obs;

  List<TeamMember> get visibleMembers {
    final needle = query.value.trim().toLowerCase();
    if (needle.isEmpty) return members;
    return members.where((member) => _searchable(member).contains(needle)).toList();
  }

  TeamMember? memberById(String id) => members.firstWhereOrNull((member) => member.id == id);

  TeamRole? roleOf(String id) => roles.firstWhereOrNull((role) => role.id == id);

  String roleLabel(String id) => roleOf(id)?.label ?? '';

  String genderLabel(String id) => genders.firstWhereOrNull((option) => option.id == id)?.label ?? '';

  Future<void> load() async {
    if (members.isEmpty) state.value = LoadState.loading;
    try {
      final results = await Future.wait([_team.getRoles(), _business.getOptions(), _team.list()]);
      roles.assignAll(results[0] as List<TeamRole>);
      genders.assignAll((results[1] as BusinessOptions).genders);
      members.assignAll(results[2] as List<TeamMember>);
      state.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      state.value = members.isEmpty ? LoadState.failed : LoadState.loaded;
      notifyFailure(error);
    }
  }

  Future<bool> add(TeamMember member) => _run(() async {
    members.add(await _team.add(member));
  });

  Future<bool> edit(TeamMember member) => _run(() async {
    _replace(await _team.edit(member));
  });

  Future<bool> setBlocked(TeamMember member, {required bool isBlocked}) => _run(() async {
    _replace(await _team.setBlocked(id: member.id, isBlocked: isBlocked));
  }, busy: member.id);

  Future<bool> remove(TeamMember member) => _run(() async {
    await _team.remove(member.id);
    busyId.value = null;
    collapsingIds.add(member.id);
    await Future<void>.delayed(ZlMotion.quick);
    members.removeWhere((item) => item.id == member.id);
    collapsingIds.remove(member.id);
  }, busy: member.id);

  Future<bool> _run(Future<void> Function() action, {String? busy}) async {
    busyId.value = busy;
    try {
      await action();
      return true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return false;
    } finally {
      busyId.value = null;
    }
  }

  void _replace(TeamMember member) {
    final index = members.indexWhere((item) => item.id == member.id);
    if (index >= 0) members[index] = member;
  }

  String _searchable(TeamMember member) =>
      '${member.fullName} ${member.email} ${roleLabel(member.roleId)}'.toLowerCase();
}
