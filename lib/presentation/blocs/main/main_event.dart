abstract class MainEvent {}

class LoadMainData extends MainEvent {}

class SetSelectedGroup extends MainEvent {
  final dynamic group;
  final List<dynamic> students;
  SetSelectedGroup(this.group, this.students);
}
