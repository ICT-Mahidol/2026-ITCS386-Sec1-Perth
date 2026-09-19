/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertThrows;

/**
 * Suite 9 - {@code CellAddress.format(StringBuilder sb, int row, int col)}, Pair-Wise Coverage (PWC).
 * <p>
 * C1 (IB) value of row: -1 | 0 | MAX_ROWS - 1 (1048575)<br>
 * C2 (FB) how the column name is produced: cached 1 letter (0) | last cached (1023) |
 * first calculated (1024) | overflow (18278)<br>
 * C3 (IB) state of sb: empty | already has text ("X")<br>
 * 3 x 4 = 12 test cases.
 */
class CellAddressFormatTest {

    private static final int LAST_ROW = Worksheet.MAX_ROWS - 1;

    private static void assertFormat(String expected, String before, int row, int col) {
        StringBuilder sb = new StringBuilder(before);
        StringBuilder result = CellAddress.format(sb, row, col);
        assertSame(sb, result);
        assertEquals(expected, result.toString());
    }

    private static void assertOverflow(String before, int row, int col) {
        StringBuilder sb = new StringBuilder(before);
        assertThrows(ArrayIndexOutOfBoundsException.class, () -> CellAddress.format(sb, row, col));
    }

    // TR1 (-1, col 0, empty) - finding: negative row gives the invalid address "A0"
    @Test
    void format_NegRowFirstColEmpty() {
        assertFormat("A0", "", -1, 0);
    }

    // TR2 (-1, col 1023, has text)
    @Test
    void format_NegRowLastCachedColAppends() {
        assertFormat("XAMJ0", "X", -1, 1023);
    }

    // TR3 (-1, col 1024, empty)
    @Test
    void format_NegRowFirstCalculatedCol() {
        assertFormat("AMK0", "", -1, 1024);
    }

    // TR4 (-1, col 18278, has text)
    @Test
    void format_NegRowOverflowColThrows() {
        assertOverflow("X", -1, 18278);
    }

    // TR5 (0, col 0, has text)
    @Test
    void format_FirstRowFirstColAppends() {
        assertFormat("XA1", "X", 0, 0);
    }

    // TR6 (0, col 1023, empty)
    @Test
    void format_FirstRowLastCachedCol() {
        assertFormat("AMJ1", "", 0, 1023);
    }

    // TR7 (0, col 1024, has text)
    @Test
    void format_FirstRowFirstCalculatedColAppends() {
        assertFormat("XAMK1", "X", 0, 1024);
    }

    // TR8 (0, col 18278, empty) - finding: 4-letter column overflows the 3-byte buffer
    @Test
    void format_FirstRowOverflowColThrows() {
        assertOverflow("", 0, 18278);
    }

    // TR9 (1048575, col 0, empty)
    @Test
    void format_LastRowFirstCol() {
        assertFormat("A1048576", "", LAST_ROW, 0);
    }

    // TR10 (1048575, col 1023, has text)
    @Test
    void format_LastRowLastCachedColAppends() {
        assertFormat("XAMJ1048576", "X", LAST_ROW, 1023);
    }

    // TR11 (1048575, col 1024, empty)
    @Test
    void format_LastRowFirstCalculatedCol() {
        assertFormat("AMK1048576", "", LAST_ROW, 1024);
    }

    // TR12 (1048575, col 18278, has text)
    @Test
    void format_LastRowOverflowColThrows() {
        assertOverflow("X", LAST_ROW, 18278);
    }
}
