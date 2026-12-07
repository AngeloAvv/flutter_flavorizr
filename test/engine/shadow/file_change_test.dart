/*
 * Copyright (c) 2026 Angelo Cassano
 *
 * Permission is hereby granted, free of charge, to any person
 * obtaining a copy of this software and associated documentation
 * files (the "Software"), to deal in the Software without
 * restriction, including without limitation the rights to use,
 * copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following
 * conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
 * OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
 * HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
 * WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
 * OTHER DEALINGS IN THE SOFTWARE.
 */

import 'package:flutter_flavorizr/src/engine/ownership.dart';
import 'package:flutter_flavorizr/src/engine/shadow/workspace_diff.dart';
import 'package:test/test.dart';

void main() {
  FileChange change(ChangeDisposition disposition, {String path = 'a.txt'}) =>
      FileChange(
        path: path,
        kind: ChangeKind.modified,
        ownership: Ownership.managed,
        disposition: disposition,
        before: 'x',
        after: 'y',
      );

  group('FileChange.isWrittenWith', () {
    test('an applied change is written, approved or not', () {
      expect(change(ChangeDisposition.apply).isWrittenWith({}), isTrue);
    });

    test('a conflict is written only when it is approved', () {
      final conflict = change(ChangeDisposition.conflict);

      expect(conflict.isWrittenWith({}), isFalse);
      expect(conflict.isWrittenWith({'b.txt'}), isFalse);
      expect(conflict.isWrittenWith({'a.txt'}), isTrue);
    });

    test('a file that is kept or blocked is never written', () {
      for (final disposition in [
        ChangeDisposition.keep,
        ChangeDisposition.blocked,
      ]) {
        expect(change(disposition).isWrittenWith({'a.txt'}), isFalse);
      }
    });
  });
}
