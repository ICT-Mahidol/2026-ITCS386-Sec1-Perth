/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

/**
 * Suite 5 - {@code DynamicByteArray.increase(int index)}, Base Choice Coverage (BCC).
 * <p>
 * C1 (IB) value of index: 10 [base] | 0 | 64 | -1 | = MAX (100) | &gt; MAX (150)<br>
 * C2 (FB) number of calls on the same index: 1 [base] | 7 (at the cap) | 8 (over the cap)<br>
 * 1 + 5 + 2 = 8 test cases.
 */
class DynamicByteArrayIncreaseTest {

    private DynamicByteArray array;

    @BeforeEach
    void setUp() {
        array = new DynamicByteArray(100);
    }

    // TR1 base (10, 1 call)
    @Test
    void increase_OnceInFirstBlock() {
        array.increase(10);
        assertEquals(1, array.get(10));
    }

    // TR2 (0, 1 call)
    @Test
    void increase_FirstIndex() {
        array.increase(0);
        assertEquals(1, array.get(0));
    }

    // TR3 (64, 1 call) - first index of the second 64-byte block
    @Test
    void increase_NewBlock() {
        array.increase(64);
        assertEquals(1, array.get(64));
    }

    // TR4 (-1, 1 call) - finding: negative index is not checked
    @Test
    void increase_NegativeIndexThrows() {
        assertThrows(ArrayIndexOutOfBoundsException.class, () -> array.increase(-1));
    }

    // TR5 (100, 1 call)
    @Test
    void increase_IndexEqualsMaxThrows() {
        assertThrows(IllegalArgumentException.class, () -> array.increase(100));
    }

    // TR6 (150, 1 call)
    @Test
    void increase_IndexAboveMaxThrows() {
        assertThrows(IllegalArgumentException.class, () -> array.increase(150));
    }

    // TR7 (10, 7 calls)
    @Test
    void increase_SevenTimesReachesCap() {
        for (int i = 0; i < 7; i++) {
            array.increase(10);
        }
        assertEquals(7, array.get(10));
    }

    // TR8 (10, 8 calls)
    @Test
    void increase_EighthTimeThrows() {
        for (int i = 0; i < 7; i++) {
            array.increase(10);
        }
        assertThrows(IllegalStateException.class, () -> array.increase(10));
    }
}
