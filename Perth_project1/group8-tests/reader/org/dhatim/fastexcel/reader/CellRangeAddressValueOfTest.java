/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel.reader;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 8 - {@code CellRangeAddress.valueOf(String ref)}, Each Choice Coverage (ECC).
 * <p>
 * C1 (IB) colon separator: none | one colon<br>
 * C2 (IB) '$' absolute markers: none | present<br>
 * C3 (FB) what valueOf does with the string: parses &amp; in order | parses &amp; reversed |
 * unexpected character | missing row number<br>
 * max(2, 2, 4) = 4 test cases.
 */
class CellRangeAddressValueOfTest {

    // TR1 (none, none, parses & in order)
    @Test
    void valueOf_SingleCell() {
        CellRangeAddress range = CellRangeAddress.valueOf("B2");
        assertEquals(1, range.getFirstRow());
        assertEquals(1, range.getLastRow());
        assertEquals(1, range.getFirstColumn());
        assertEquals(1, range.getLastColumn());
    }

    // TR2 (one colon, present, parses & reversed)
    @Test
    void valueOf_ReversedAbsoluteRangeThrows() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> CellRangeAddress.valueOf("$C$3:A1"));
        assertTrue(e.getMessage().startsWith("Invalid cell range"));
    }

    // TR3 (none, none, unexpected character)
    @Test
    void valueOf_UnexpectedCharThrows() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> CellRangeAddress.valueOf("A!1"));
        assertEquals("Unexpected char: !", e.getMessage());
    }

    // TR4 (none, none, missing row number)
    @Test
    void valueOf_MissingRowThrows() {
        assertThrows(NumberFormatException.class, () -> CellRangeAddress.valueOf("A"));
    }
}
