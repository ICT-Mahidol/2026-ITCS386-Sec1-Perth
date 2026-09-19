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
 * Suite 6 - {@code DynamicByteArray.get(int index)}, Each Choice Coverage (ECC).
 * <p>
 * Fixture: MAX_LENGTH 100; set(0,1), set(63,2), set(64,3), set(99,4).<br>
 * C1 (IB) value of index: -1 | 0 | 63 | 64 | 99 | 100 | 500<br>
 * C2 (FB) what the index points to: written slot | unwritten slot in an existing block |
 * block never created | no valid slot<br>
 * max(7, 4) = 7 test cases.
 */
class DynamicByteArrayGetTest {

    private DynamicByteArray array;

    @BeforeEach
    void setUp() {
        array = new DynamicByteArray(100);
        array.set(0, (byte) 1);
        array.set(63, (byte) 2);
        array.set(64, (byte) 3);
        array.set(99, (byte) 4);
    }

    // TR1 (negative, no valid slot)
    @Test
    void get_NegativeIndexThrows() {
        assertThrows(ArrayIndexOutOfBoundsException.class, () -> array.get(-1));
    }

    // TR2 (0, written)
    @Test
    void get_FirstIndex() {
        assertEquals(1, array.get(0));
    }

    // TR3 (63, written)
    @Test
    void get_LastOfFirstBlock() {
        assertEquals(2, array.get(63));
    }

    // TR4 (64, written)
    @Test
    void get_FirstOfSecondBlock() {
        assertEquals(3, array.get(64));
    }

    // TR5 (99, written)
    @Test
    void get_LastValidIndex() {
        assertEquals(4, array.get(99));
    }

    // TR6 (100, unwritten slot in existing block) - finding: no MAX_LENGTH check in get
    @Test
    void get_IndexAtMaxReturnsZero() {
        assertEquals(0, array.get(100));
        assertThrows(IllegalArgumentException.class, () -> array.set(100, (byte) 1));
    }

    // TR7 (500, block never created)
    @Test
    void get_NeverCreatedBlockReturnsZero() {
        assertEquals(0, array.get(500));
    }
}
