import 'package:zolan/model/business/team_member.dart';

abstract interface class TeamRepository {
  Future<List<TeamRole>> getRoles();

  Future<List<TeamMember>> list();

  Future<TeamMember> add(TeamMember member);

  Future<TeamMember> edit(TeamMember member);

  Future<TeamMember> setBlocked({required String id, required bool isBlocked});

  Future<void> remove(String id);
}
