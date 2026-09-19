/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 3 - {@code BitMatrix.flip(int x, int y)}, Base Choice Coverage (BCC).
 * <p>
 * C1 (IB) value of x: interior (5) | 0 | width - 1 (63) | negative (-1) | = width (64)<br>
 * C2 (IB) value of y: interior (5) | negative (-1) | = height (64)<br>
 * C3 (FB) state of the bit before flipping: clear | already set<br>
 * Base = (interior, interior, clear). 1 + 4 + 2 + 1 = 8 test cases.
 */
class BitMatrixFlipTest {

    private BitMatrix matrix;

    @BeforeEach
    void setUp() {
        matrix = new BitMatrix(64, 64);
    }

    // TR1 base (interior, interior, clear)
    @Test
    void flip_InteriorClearBit() {
        matrix.flip(5, 5);
        assertTrue(matrix.get(5, 5));
    }

    // TR2 (0, interior, clear)
    @Test
    void flip_FirstColumn() {
        matrix.flip(0, 5);
        assertTrue(matrix.get(0, 5));
    }

    // TR3 (63, interior, clear)
    @Test
    void flip_LastColumn() {
        matrix.flip(63, 5);
        assertTrue(matrix.get(63, 5));
    }

    // TR4 (-1, interior, clear) - finding: no bounds check, bit (31, 5) is flipped instead
    @Test
    void flip_NegativeXFlipsWrongBit() {
        assertDoesNotThrow(() -> matrix.flip(-1, 5));
        assertTrue(matrix.get(31, 5));
    }

    // TR5 (64, interior, clear) - finding: wraps round to bit (0, 6) on the next row
    @Test
    void flip_XEqualsWidthWrapsToNextRow() {
        assertDoesNotThrow(() -> matrix.flip(64, 5));
        assertTrue(matrix.get(0, 6));
    }

    // TR6 (interior, -1, clear)
    @Test
    void flip_NegativeYThrows() {
        assertThrows(ArrayIndexOutOfBoundsException.class, () -> matrix.flip(5, -1));
    }

    // TR7 (interior, 64, clear)
    @Test
    void flip_YEqualsHeightThrows() {
        assertThrows(ArrayIndexOutOfBoundsException.class, () -> matrix.flip(5, 64));
    }

    // TR8 (interior, interior, already set)
    @Test
    void flip_SetBitTurnsOff() {
        matrix.set(5, 5);
        matrix.flip(5, 5);
        assertFalse(matrix.get(5, 5));
    }
}
