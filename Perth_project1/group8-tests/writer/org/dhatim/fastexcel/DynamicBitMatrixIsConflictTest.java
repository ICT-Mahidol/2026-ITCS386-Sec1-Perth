/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 4 - {@code DynamicBitMatrix.isConflict(int top, int left, int bottom, int right)},
 * Multiple Base Choice Coverage (MBCC).
 * <p>
 * Fixture: rows 5-10, columns 60-70 are occupied; this spans the 64-column tiles 0 and 1.<br>
 * C1 (IB) number of rows in the query: several [base] | single<br>
 * C2 (FB) query rows vs occupied rows 5-10: inside [base] | above | overlaps top edge | below | encloses<br>
 * C3 (FB) tile(s) the query columns fall in: left tile [base A] | spans seam 63/64 [base B] | right tile | never created<br>
 * 2 + 2 x (1 + 4 + 2) = 16, minus 2 duplicates = 14 test cases.
 */
class DynamicBitMatrixIsConflictTest {

    private DynamicBitMatrix matrix;

    @BeforeEach
    void setUp() {
        matrix = new DynamicBitMatrix(Worksheet.MAX_COLS, Worksheet.MAX_ROWS);
        matrix.setRegion(5, 60, 10, 70);
    }

    // TR1 Base A (several, inside, left tile)
    @Test
    void isConflict_SeveralRowsInsideLeftTile() {
        assertTrue(matrix.isConflict(6, 61, 8, 62));
    }

    // TR2 Base B (several, inside, seam)
    @Test
    void isConflict_SeveralRowsInsideAcrossSeam() {
        assertTrue(matrix.isConflict(6, 63, 8, 64));
    }

    // TR3 (single row, inside, left tile)
    @Test
    void isConflict_SingleRowInsideLeftTile() {
        assertTrue(matrix.isConflict(7, 61, 7, 62));
    }

    // TR4 (single row, inside, seam)
    @Test
    void isConflict_SingleRowInsideAcrossSeam() {
        assertTrue(matrix.isConflict(7, 63, 7, 64));
    }

    // TR5 (several, above, left tile)
    @Test
    void isConflict_AboveLeftTile() {
        assertFalse(matrix.isConflict(0, 61, 3, 62));
    }

    // TR6 (several, overlaps top, left tile)
    @Test
    void isConflict_OverlapsTopLeftTile() {
        assertTrue(matrix.isConflict(3, 61, 6, 62));
    }

    // TR7 (several, below, left tile)
    @Test
    void isConflict_BelowLeftTile() {
        assertFalse(matrix.isConflict(12, 61, 14, 62));
    }

    // TR8 (several, encloses, left tile) - all four corners are free, the interior scan finds the hit
    @Test
    void isConflict_EnclosesLeftTile() {
        assertFalse(matrix.get(0, 61));
        assertFalse(matrix.get(20, 62));
        assertTrue(matrix.isConflict(0, 61, 20, 62));
    }

    // TR9 (several, above, seam)
    @Test
    void isConflict_AboveAcrossSeam() {
        assertFalse(matrix.isConflict(0, 63, 3, 64));
    }

    // TR10 (several, overlaps top, seam)
    @Test
    void isConflict_OverlapsTopAcrossSeam() {
        assertTrue(matrix.isConflict(3, 63, 6, 64));
    }

    // TR11 (several, below, seam)
    @Test
    void isConflict_BelowAcrossSeam() {
        assertFalse(matrix.isConflict(12, 63, 14, 64));
    }

    // TR12 (several, encloses, seam)
    @Test
    void isConflict_EnclosesAcrossSeam() {
        assertTrue(matrix.isConflict(0, 63, 20, 64));
    }

    // TR13 (several, inside, right tile)
    @Test
    void isConflict_InsideRightTile() {
        assertTrue(matrix.isConflict(6, 65, 8, 66));
    }

    // TR14 (several, inside, never-created tile)
    @Test
    void isConflict_NeverCreatedTile() {
        assertFalse(matrix.isConflict(6, 200, 8, 201));
    }
}
