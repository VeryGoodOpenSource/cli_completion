import 'package:cli_completion/parser.dart';
import 'package:test/test.dart';

void main() {
  group('CompletionState', () {
    group('fromEnvironment', () {
      test('returns a valid completion state', () {
        final environment = <String, String>{
          'COMP_LINE': 'example_cli some_command --discrete foo',
          'COMP_POINT': '39',
          'COMP_CWORD': '3',
        };
        final state = CompletionState.fromEnvironment(environment);
        expect(state, isNotNull);
        expect(state!.cword, 3);
        expect(state.point, 39);
        expect(state.line, 'example_cli some_command --discrete foo');
        expect(state.args, ['some_command', '--discrete', 'foo']);
      });

      test('equality', () {
        final environment = <String, String>{
          'COMP_LINE': 'example_cli some_command --discrete foo',
          'COMP_POINT': '39',
          'COMP_CWORD': '3',
        };
        final state = CompletionState.fromEnvironment(environment);
        final state2 = CompletionState.fromEnvironment(environment);
        expect(state, equals(state2));
        expect(
          state.toString(),
          'CompletionState('
          '3, '
          '39, '
          'example_cli some_command --discrete foo, '
          '(some_command, --discrete, foo))',
        );
      });

      test('reads the arguments from words when they are given', () {
        // In zsh, COMP_LINE is the whole command line, including commands
        // before a pipe or `&&`. The words only hold the current command.
        const line = 'example_cli foo | example_cli some_command --discrete ';
        final environment = <String, String>{
          'COMP_LINE': line,
          'COMP_POINT': '${line.length}',
          'COMP_CWORD': '3',
        };
        final state = CompletionState.fromEnvironment(environment, [
          'example_cli',
          'some_command',
          '--discrete',
          '',
        ]);
        expect(state, isNotNull);
        expect(state!.line, line);
        expect(state.args, ['some_command', '--discrete', '']);
      });

      test('ignores words after the word being completed', () {
        const line = 'example_cli some_command ';
        final environment = <String, String>{
          'COMP_LINE': line,
          'COMP_POINT': '${line.length}',
          'COMP_CWORD': '1',
        };
        final state = CompletionState.fromEnvironment(environment, [
          'example_cli',
          'some_command',
          '--discrete',
        ]);
        expect(state!.args, ['some_command']);
      });

      test('reads the arguments from COMP_LINE when words are empty', () {
        const line = 'example_cli some_command --discrete foo';
        final environment = <String, String>{
          'COMP_LINE': line,
          'COMP_POINT': '${line.length}',
          'COMP_CWORD': '3',
        };
        final state = CompletionState.fromEnvironment(environment, const []);
        expect(state!.args, ['some_command', '--discrete', 'foo']);
      });

      test(
        'reads the arguments from COMP_LINE when COMP_CWORD is not in words',
        () {
          const line = 'example_cli some_command --discrete foo';
          final environment = <String, String>{
            'COMP_LINE': line,
            'COMP_POINT': '${line.length}',
            'COMP_CWORD': '3',
          };
          final state = CompletionState.fromEnvironment(environment, [
            'example_cli',
          ]);
          expect(state!.args, ['some_command', '--discrete', 'foo']);
        },
      );

      test('returns null when no environment variables are set', () {
        expect(CompletionState.fromEnvironment(), isNull);
      });

      test('returns null when only COMP_LINE is set', () {
        final environment = <String, String>{
          'COMP_LINE': 'example_cli some_command --discrete foo',
        };
        expect(CompletionState.fromEnvironment(environment), isNull);
      });

      test('returns null when only COMP_POINT is set', () {
        final environment = <String, String>{'COMP_POINT': '12'};
        expect(CompletionState.fromEnvironment(environment), isNull);
      });

      test('returns null when only COMP_CWORD is set', () {
        final environment = <String, String>{'COMP_CWORD': '2'};
        expect(CompletionState.fromEnvironment(environment), isNull);
      });

      test('returns null when COMP_CWORD or COMP_POINT are not ints', () {
        final environment = <String, String>{
          'COMP_CWORD': 'sdasdas',
          'COMP_POINT': 'asdasddd',
        };
        expect(CompletionState.fromEnvironment(environment), isNull);
      });

      test('returns null when COMP_POINT is not at the end of the line', () {
        final environment = <String, String>{
          'COMP_LINE': 'example_cli some_command --discrete foo',
          'COMP_POINT': '0',
          'COMP_CWORD': '0',
        };
        expect(CompletionState.fromEnvironment(environment), isNull);
      });

      test('returns null when there an argument terminator', () {
        final environment = <String, String>{
          'COMP_LINE': 'example_cli some_command -- --discrete foo',
          'COMP_POINT': '42',
          'COMP_CWORD': '4',
        };
        expect(CompletionState.fromEnvironment(environment), isNull);
      });
    });
  });
}
