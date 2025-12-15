class MasterFilter {
  String name;
  String value;
  bool isSelected;
  Filter? selectedFilter;
  List<Filter> filters;

  MasterFilter({
    required this.name,
    this.value = '',
    this.isSelected = false,
    this.filters = const [],
    this.selectedFilter,
  });
}

class Filter {
  String name;
  String value;
  String path;
  String designation;
  int id;
  int count;
  bool isSelected;

  Filter({
    required this.name,
    required this.value,
    this.path = '',
    this.designation = '',
    this.count = 0,
    this.id = -1,
    this.isSelected = false,
  });
}
