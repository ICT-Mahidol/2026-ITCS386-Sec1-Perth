/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.io.ByteArrayOutputStream;
import java.io.IOException;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 7 - {@code Range.contains(int r, int c)}, Multiple Base Choice Coverage (MBCC).
 * <p>
 * Range: rows 5-10, columns 5-10.<br>
 * C1 (IB) r vs the range: inside | = top | &lt; top | = bottom | &gt; bottom<br>
 * C2 (IB) c vs the range: inside | = left | &lt; left | = right | &gt; right<br>
 * C3 (FB) how the range was built: in order range(5,5,10,10) | reversed range(10,10,5,5)<br>
 * Base A = (inside, inside, in order), Base B = (= top, = left, reversed). 2 + 2 x (3 + 3 + 0) = 14 test cases.
 */
class RangeContainsTest {

    private Workbook workbook;
    private Worksheet ws;

    @BeforeEach
    void setUp() {
        workbook = new Workbook(new ByteArrayOutputStream(), "Test", "1.0");
        ws = workbook.newWorksheet("Sheet 1");
    }

    @AfterEach
    void tearDown() throws IOException {
        workbook.finish();
    }

    private Range inOrder() {
        return ws.range(5, 5, 10, 10);
    }

    private Range reversed() {
        return ws.range(10, 10, 5, 5);
    }

    // TR1 Base A (inside, inside, in order)
    @Test
    void contains_InteriorInOrder() {
        assertTrue(inOrder().contains(7, 7));
    }

    // TR2 (< top, inside, in order)
    @Test
    void contains_AboveTopInOrder() {
        assertFalse(inOrder().contains(4, 7));
    }

    // TR3 (= bottom, inside, in order)
    @Test
    void contains_BottomRowInOrder() {
        assertTrue(inOrder().contains(10, 7));
    }

    // TR4 (> bottom, inside, in order)
    @Test
    void contains_BelowBottomInOrder() {
        assertFalse(inOrder().contains(11, 7));
    }

    // TR5 (inside, < left, in order)
    @Test
    void contains_LeftOfLeftInOrder() {
        assertFalse(inOrder().contains(7, 4));
    }

    // TR6 (inside, = right, in order)
    @Test
    void contains_RightColumnInOrder() {
        assertTrue(inOrder().contains(7, 10));
    }

    // TR7 (inside, > right, in order)
    @Test
    void contains_RightOfRightInOrder() {
        assertFalse(inOrder().contains(7, 11));
    }

    // TR8 Base B (= top, = left, reversed)
    @Test
    void contains_TopLeftCornerReversed() {
        assertTrue(reversed().contains(5, 5));
    }

    // TR9 (< top, = left, reversed)
    @Test
    void contains_AboveTopReversed() {
        assertFalse(reversed().contains(4, 5));
    }

    // TR10 (= bottom, = left, reversed)
    @Test
    void contains_BottomRowReversed() {
        assertTrue(reversed().contains(10, 5));
    }

    // TR11 (> bottom, = left, reversed)
    @Test
    void contains_BelowBottomReversed() {
        assertFalse(reversed().contains(11, 5));
    }

    // TR12 (= top, < left, reversed)
    @Test
    void contains_LeftOfLeftReversed() {
        assertFalse(reversed().contains(5, 4));
    }

    // TR13 (= top, = right, reversed)
    @Test
    void contains_RightColumnReversed() {
        assertTrue(reversed().contains(5, 10));
    }

    // TR14 (= top, > right, reversed)
    @Test
    void contains_RightOfRightReversed() {
        assertFalse(reversed().contains(5, 11));
    }
}
