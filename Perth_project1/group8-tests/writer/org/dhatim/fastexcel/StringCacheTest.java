/* Copyright (C) 2026 Korawit Chantavilaiying, Apinut Cotivongsa, Sarach Islam, Passakorn Piboonmahachotikul - All Rights Reserved
 * You may use, distribute and modify this code under the terms of
 * the Apache 2.0 license.
 */
package org.dhatim.fastexcel;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Suite 10 - {@code StringCache.cacheString(String s)}, All Combinations Coverage (ACoC).
 * <p>
 * C1 (IB) content of s: empty "" | ordinary text "hello" | XML special characters "&lt;tag&gt;&amp;"<br>
 * C2 (FB) what the cache already holds: nothing | a different string ("a") | the same string<br>
 * 3 x 3 = 9 test cases.
 */
class StringCacheTest {

    private static final String EMPTY = "";
    private static final String TEXT = "hello";
    private static final String XML = "<tag>&";

    private StringCache cache;

    @BeforeEach
    void setUp() {
        cache = new StringCache();
    }

    /** Writes the cache as shared-strings XML and returns it as a String. */
    private String toXml() throws IOException {
        ByteArrayOutputStream os = new ByteArrayOutputStream();
        Writer w = new Writer(os);
        cache.write(w);
        w.flush();
        return new String(os.toByteArray(), StandardCharsets.UTF_8);
    }

    private void assertCounts(int count, int uniqueCount) throws IOException {
        assertTrue(toXml().contains("count=\"" + count + "\" uniqueCount=\"" + uniqueCount + "\""));
    }

    // TR1 (empty, nothing)
    @Test
    void cacheString_EmptyOnEmptyCache() {
        CachedString cs = cache.cacheString(EMPTY);
        assertEquals(0, cs.getIndex());
        assertEquals(EMPTY, cs.getString());
    }

    // TR2 (empty, different string)
    @Test
    void cacheString_EmptyAfterOtherString() {
        cache.cacheString("a");
        CachedString cs = cache.cacheString(EMPTY);
        assertEquals(1, cs.getIndex());
        assertEquals(EMPTY, cs.getString());
    }

    // TR3 (empty, same string)
    @Test
    void cacheString_EmptyRepeated() throws IOException {
        CachedString first = cache.cacheString(EMPTY);
        CachedString second = cache.cacheString(EMPTY);
        assertSame(first, second);
        assertEquals(0, second.getIndex());
        assertCounts(2, 1);
    }

    // TR4 (ordinary, nothing)
    @Test
    void cacheString_TextOnEmptyCache() {
        CachedString cs = cache.cacheString(TEXT);
        assertEquals(0, cs.getIndex());
        assertEquals(TEXT, cs.getString());
    }

    // TR5 (ordinary, different string)
    @Test
    void cacheString_TextAfterOtherString() {
        cache.cacheString("a");
        CachedString cs = cache.cacheString(TEXT);
        assertEquals(1, cs.getIndex());
        assertEquals(TEXT, cs.getString());
    }

    // TR6 (ordinary, same string)
    @Test
    void cacheString_TextRepeated() throws IOException {
        CachedString first = cache.cacheString(TEXT);
        CachedString second = cache.cacheString(TEXT);
        assertSame(first, second);
        assertEquals(0, second.getIndex());
        assertCounts(2, 1);
    }

    // TR7 (XML special, nothing)
    @Test
    void cacheString_XmlCharsOnEmptyCache() throws IOException {
        CachedString cs = cache.cacheString(XML);
        assertEquals(0, cs.getIndex());
        assertEquals(XML, cs.getString());
        assertTrue(toXml().contains("&lt;tag&gt;&amp;"));
    }

    // TR8 (XML special, different string)
    @Test
    void cacheString_XmlCharsAfterOtherString() {
        cache.cacheString("a");
        CachedString cs = cache.cacheString(XML);
        assertEquals(1, cs.getIndex());
        assertEquals(XML, cs.getString());
    }

    // TR9 (XML special, same string)
    @Test
    void cacheString_XmlCharsRepeated() throws IOException {
        CachedString first = cache.cacheString(XML);
        CachedString second = cache.cacheString(XML);
        assertSame(first, second);
        assertEquals(0, second.getIndex());
        assertCounts(2, 1);
    }
}
