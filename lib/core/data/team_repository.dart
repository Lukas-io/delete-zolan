import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_business_rules.dart';
import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/business/team_member.dart';

abstract interface class TeamRepository {
  Future<List<TeamRole>> getRoles();

  Future<List<TeamMember>> list();

  Future<TeamMember> add(TeamMember member);

  Future<TeamMember> edit(TeamMember member);

  Future<TeamMember> setBlocked({required String id, required bool isBlocked});

  Future<void> remove(String id);
}

class MockTeamRepository implements TeamRepository {
  MockTeamRepository(this._store);

  final MockAccountStore _store;

  List<TeamMember> get _team => _store.business.team;

  @override
  Future<List<TeamRole>> getRoles() async {
    // TODO(api): GAPS BZ4 no team role and permission endpoint
    await MockLatency.wait(MockCall.list);
    return MockBusinessCatalog.roles;
  }

  @override
  Future<List<TeamMember>> list() async {
    // TODO(api): GAPS BZ4 no team members endpoint
    await MockLatency.wait(MockCall.list);
    if (MockSwitches.teamEmpty.value) return const [];
    return List.unmodifiable(_team);
  }

  @override
  Future<TeamMember> add(TeamMember member) async {
    await MockLatency.wait(MockCall.action);
    if (MockSwitches.teamAddFails.value) {
      throw const ZlApiException(MockCopy.teamAddFailed, statusCode: 500);
    }
    _validate(member);
    if (_team.any((item) => item.email.toLowerCase() == member.email.trim().toLowerCase())) {
      throw ZlApiException(
        MockCopy.teamEmailExists,
        code: ZlErrorCode.validation,
        statusCode: 409,
        fieldErrors: const [ZlFieldError(field: 'email', message: MockCopy.teamEmailExists)],
      );
    }
    final saved = member.copyWith(id: _store.business.nextId('tm'), status: TeamMemberStatus.active);
    _team.add(saved);
    return saved;
  }

  @override
  Future<TeamMember> edit(TeamMember member) async {
    await MockLatency.wait(MockCall.action);
    _validate(member);
    final index = _indexOf(member.id);
    _team[index] = member.copyWith(status: _team[index].status);
    return _team[index];
  }

  @override
  Future<TeamMember> setBlocked({required String id, required bool isBlocked}) async {
    await MockLatency.wait(MockCall.action);
    final index = _indexOf(id);
    _requireNotOwner(_team[index]);
    _team[index] = _team[index].copyWith(status: isBlocked ? TeamMemberStatus.blocked : TeamMemberStatus.active);
    return _team[index];
  }

  @override
  Future<void> remove(String id) async {
    await MockLatency.wait(MockCall.action);
    final index = _indexOf(id);
    _requireNotOwner(_team[index]);
    _team.removeAt(index);
  }

  int _indexOf(String id) {
    final index = _team.indexWhere((item) => item.id == id);
    if (index < 0) throw const ZlApiException(MockCopy.teamMemberNotFound, statusCode: 404);
    return index;
  }

  void _requireNotOwner(TeamMember member) {
    if (member.roleId == MockBusinessCatalog.roleOwner) {
      throw const ZlApiException(MockCopy.teamOwnerLocked, statusCode: 403);
    }
  }

  void _validate(TeamMember member) {
    final isRoleKnown = MockBusinessCatalog.roles.any((role) => role.id == member.roleId);
    if (!isRoleKnown) {
      throw const ZlApiException(MockCopy.teamMemberInvalid, code: ZlErrorCode.validation, statusCode: 400);
    }
    final fields = MockBusinessRules.teamMember(member);
    if (fields.isNotEmpty) throw MockBusinessRules.invalid(MockCopy.checkHighlightedFields, fields);
  }
}
