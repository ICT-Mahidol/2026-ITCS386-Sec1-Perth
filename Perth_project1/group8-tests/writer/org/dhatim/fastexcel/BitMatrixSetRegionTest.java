/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 2 - {@code BitMatrix.setRegion(int left, int top, int width, int height)}, Pair-Wise Coverage (PWC).
 * <p>
 * C1 (IB) sign of left: negative | zero | positive<br>
 * C2 (IB) size of width: &lt; 1 | = 1 | &gt; 1<br>
 * C3 (FB) where the region lands: inside one word | crosses the x = 31/32 word boundary | outside the matrix<br>
 * 9 test cases (3-level orthogonal array).
 */
class BitMatrixSetRegionTest {

    private static final String NONNEGATIVE = "Left and top must be nonnegative";
    private static final String MIN_SIZE = "Height and width must be at least 1";
    private static final String FIT = "The region must fit inside the matrix";

    private BitMatrix matrix;

    @BeforeEach
    void setUp() {
        matrix = new BitMatrix(64, 64);
    }

    private void assertRejected(String message, int left, int top, int width, int height) {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> matrix.setRegion(left, top, width, height));
        assertEquals(message, e.getMessage());
    }

    /** Counts the set bits in the whole 64 x 64 matrix. */
    private int countSetBits() {
        int n = 0;
        for (int y = 0; y < 64; y++) {
            for (int x = 0; x < 64; x++) {
                if (matrix.get(x, y)) {
                    n++;
                }
            }
        }
        return n;
    }

    // TR1 (negative, < 1, inside word)
    @Test
    void setRegion_NegLeftZeroWidth() {
        assertRejected(NONNEGATIVE, -1, 5, 0, 2);
    }

    // TR2 (negative, = 1, crosses word)
    @Test
    void setRegion_NegLeftUnitWidth() {
        assertRejected(NONNEGATIVE, -1, 5, 1, 2);
    }

    // TR3 (negative, > 1, outside)
    @Test
    void setRegion_NegLeftTooWide() {
        assertRejected(NONNEGATIVE, -1, 5, 70, 2);
    }

    // TR4 (zero, < 1, crosses word)
    @Test
    void setRegion_ZeroLeftZeroWidth() {
        assertRejected(MIN_SIZE, 0, 5, 0, 2);
    }

    // TR5 (zero, = 1, outside)
    @Test
    void setRegion_ZeroLeftOutsideMatrix() {
        assertRejected(FIT, 0, 63, 1, 2);
    }

    // TR6 (zero, > 1, inside word)
    @Test
    void setRegion_ZeroLeftInsideWord() {
        matrix.setRegion(0, 5, 4, 2);
        for (int y = 5; y <= 6; y++) {
            for (int x = 0; x <= 3; x++) {
                assertTrue(matrix.get(x, y), "bit (" + x + ", " + y + ")");
            }
        }
        assertFalse(matrix.get(4, 5));
        assertFalse(matrix.get(0, 7));
        assertEquals(8, countSetBits());
    }

    // TR7 (positive, < 1, outside) - rows 63..64 run off the matrix, but the min-size guard fires first
    @Test
    void setRegion_PosLeftZeroWidthOutside() {
        assertRejected(MIN_SIZE, 60, 63, 0, 2);
    }

    // TR8 (positive, = 1, inside word)
    @Test
    void setRegion_SingleCell() {
        matrix.setRegion(5, 5, 1, 1);
        assertTrue(matrix.get(5, 5));
        assertEquals(1, countSetBits());
    }

    // TR9 (positive, > 1, crosses word)
    @Test
    void setRegion_CrossesWordBoundary() {
        matrix.setRegion(30, 5, 4, 2);
        for (int y = 5; y <= 6; y++) {
            for (int x = 30; x <= 33; x++) {
                assertTrue(matrix.get(x, y), "bit (" + x + ", " + y + ")");
            }
        }
        assertFalse(matrix.get(29, 5));
        assertFalse(matrix.get(34, 5));
        assertEquals(8, countSetBits());
    }
}
