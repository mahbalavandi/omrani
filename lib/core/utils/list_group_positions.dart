class ListGroupPosition {
  const ListGroupPosition({required this.groupIndex, required this.itemIndex});

  final int groupIndex;
  final int itemIndex;
}

List<ListGroupPosition> consecutiveGroupPositions<T>(
  List<T> items,
  Object? Function(T item) groupKey,
) {
  final positions = <ListGroupPosition>[];
  Object? previousKey;
  var groupIndex = -1;
  var itemIndex = 0;

  for (var index = 0; index < items.length; index++) {
    final key = groupKey(items[index]);
    if (index == 0 || key != previousKey) {
      groupIndex++;
      itemIndex = 0;
    } else {
      itemIndex++;
    }

    positions.add(
      ListGroupPosition(groupIndex: groupIndex, itemIndex: itemIndex),
    );
    previousKey = key;
  }

  return positions;
}
