import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/mappers/event_mapper.dart';
import 'package:hexablock_suite/application/dtos/event_dtos.dart';
import 'package:hexablock_suite/domain/events/goal_reached.dart';

void main() {
  group('HexEventMapper for Hexa Merge', () {
    test('should_tell_the_view_the_goal_value_when_the_goal_is_reached', () {
      // Given
      const mapper = HexEventMapper();

      // When
      final events = mapper.toView(const [GoalReached(value: 256)]);

      // Then
      expect(events, hasLength(1));
      expect(events.single, isA<GoalReachedDto>());
      expect((events.single as GoalReachedDto).value, 256);
    });
  });
}
