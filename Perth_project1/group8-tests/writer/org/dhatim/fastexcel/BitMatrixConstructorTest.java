/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

/**
 * Suite 1 - {@code BitMatrix(int width, int height)}, All Combinations Coverage (ACoC).
 * <p>
 * C1 (IB) sign of height: negative | zero | positive<br>
 * C2 (FB) words needed per row for width: invalid (&lt; 1) | 1 word (1-32) | 2 words (33-64)<br>
 * 3 x 3 = 9 test cases.
 */
class BitMatrixConstructorTest {

    // TR1 (negative, invalid)
    @Test
    void constructor_NegHeightInvalidWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(0, -1));
    }

    // TR2 (negative, 1 word)
    @Test
    void constructor_NegHeightOneWordWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(32, -1));
    }

    // TR3 (negative, 2 words)
    @Test
    void constructor_NegHeightTwoWordWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(33, -1));
    }

    // TR4 (zero, invalid)
    @Test
    void constructor_ZeroHeightInvalidWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(0, 0));
    }

    // TR5 (zero, 1 word)
    @Test
    void constructor_ZeroHeightOneWordWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(32, 0));
    }

    // TR6 (zero, 2 words)
    @Test
    void constructor_ZeroHeightTwoWordWidth() {
        assertThrows(IllegalArgumentException.class, () -> new BitMatrix(33, 0));
    }

    // TR7 (positive, invalid)
    @Test
    void constructor_PosHeightInvalidWidth() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class, () -> new BitMatrix(0, 10));
        assertEquals("Both dimensions must be greater than 0", e.getMessage());
    }

    // TR8 (positive, 1 word)
    @Test
    void constructor_PosHeightOneWordWidth() {
        BitMatrix m = new BitMatrix(32, 10);
        assertEquals(32, m.getWidth());
        assertEquals(10, m.getHeight());
        assertEquals(1, m.getRowSize());
    }

    // TR9 (positive, 2 words)
    @Test
    void constructor_PosHeightTwoWordWidth() {
        BitMatrix m = new BitMatrix(33, 10);
        assertEquals(33, m.getWidth());
        assertEquals(10, m.getHeight());
        assertEquals(2, m.getRowSize());
    }
}
