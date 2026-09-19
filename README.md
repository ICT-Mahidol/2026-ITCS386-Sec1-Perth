# 2026-ITCS386-Sec1-Group8

## Project 1 — Unit Tests for fastexcel using Input Space Partitioning

| Item | Value |
|---|---|
| **Team members (Group 8)** | 6688013 Korawit Chantavilaiying, 6688021 Apinut Cotivongsa, 6688030 Sarach Islam, 6688173 Passakorn Piboonmahachotikul |
| **Project under test** | [dhatim/fastexcel](https://github.com/dhatim/fastexcel) — a Java library that reads and writes Excel `.xlsx` files (local copy: `fastexcel-master/`) |
| **Build / test framework** | Maven (multi-module) + JUnit 5 (Jupiter) |
| **Our tests** | 10 test classes, **94 test cases**, all passing — all kept together in the folder `fastexcel-master/group8-tests/` |

This README documents **every unit test we created**. For each of the 10 test suites it shows the full
Input Space Partitioning (ISP) process from the Week 3 and Week 4 slides:

1. **Identify the testable function** (step 7a)
2. **Identify parameters, return type, return values and exceptional behaviour** (step 7b)
3. **Model the input domain** — characteristics and their blocks (step 7c)
4. **Combine partitions into test requirements** with ACoC, ECC, PWC, BCC or MBCC (step 7d)
5. **Derive test values and expected values** (step 7e) — these are exactly the values used in the JUnit code
6. **Test case descriptions** — for every test case: its name, its goal and the characteristic blocks it covers (step 6)

---

## Contents

1. [Where our unit tests are](#1-where-our-unit-tests-are)
2. [Overview of the 10 test suites](#2-overview-of-the-10-test-suites)
3. [ISP vocabulary used in this README](#3-isp-vocabulary-used-in-this-readme)
4. [Suite 1 — BitMatrixConstructorTest (ACoC)](#suite-1--bitmatrixconstructortest-acoc)
5. [Suite 2 — BitMatrixSetRegionTest (PWC)](#suite-2--bitmatrixsetregiontest-pwc)
6. [Suite 3 — BitMatrixFlipTest (BCC)](#suite-3--bitmatrixfliptest-bcc)
7. [Suite 4 — DynamicBitMatrixIsConflictTest (MBCC)](#suite-4--dynamicbitmatrixisconflicttest-mbcc)
8. [Suite 5 — DynamicByteArrayIncreaseTest (BCC)](#suite-5--dynamicbytearrayincreasetest-bcc)
9. [Suite 6 — DynamicByteArrayGetTest (ECC)](#suite-6--dynamicbytearraygettest-ecc)
10. [Suite 7 — RangeContainsTest (MBCC)](#suite-7--rangecontainstest-mbcc)
11. [Suite 8 — CellRangeAddressValueOfTest (ECC)](#suite-8--cellrangeaddressvalueoftest-ecc)
12. [Suite 9 — CellAddressFormatTest (PWC)](#suite-9--celladdressformattest-pwc)
13. [Suite 10 — StringCacheTest (ACoC)](#suite-10--stringcachetest-acoc)
14. [Defects and surprising behaviour found](#defects-and-surprising-behaviour-found)

---

## 1. Where our unit tests are

All of our test classes are kept together in **one new folder**, `fastexcel-master/group8-tests/`, separate from the
project's own tests in `src/test/java`. There are **10 test classes with 94 test cases** in total.

```
Perth_project1/
├── group8-tests/                                  <- ALL of our unit tests
│   ├── writer/org/dhatim/fastexcel/               <- suites 1-7, 9, 10 (tests for fastexcel-writer)
│   │   ├── BitMatrixConstructorTest.java          Suite 1  (ACoC)   9 tests
│   │   ├── BitMatrixSetRegionTest.java            Suite 2  (PWC)    9 tests
│   │   ├── BitMatrixFlipTest.java                 Suite 3  (BCC)    8 tests
│   │   ├── DynamicBitMatrixIsConflictTest.java    Suite 4  (MBCC)  14 tests
│   │   ├── DynamicByteArrayIncreaseTest.java      Suite 5  (BCC)    8 tests
│   │   ├── DynamicByteArrayGetTest.java           Suite 6  (ECC)    7 tests
│   │   ├── RangeContainsTest.java                 Suite 7  (MBCC)  14 tests
│   │   ├── CellAddressFormatTest.java             Suite 9  (PWC)   12 tests
│   │   └── StringCacheTest.java                   Suite 10 (ACoC)   9 tests
│   └── reader/org/dhatim/fastexcel/reader/        <- suite 8 (test for fastexcel-reader)
│       └── CellRangeAddressValueOfTest.java       Suite 8  (ECC)    4 tests
├── fastexcel-writer/                              <- project module (its own tests are in src/test/java)
└── fastexcel-reader/                              <- project module (its own tests are in src/test/java)
```

**Why the folder has a `writer` and a `reader` part.** Most of the classes we test are **package-private**, so a test
class must be declared in the **same Java package** as the class it tests (`org.dhatim.fastexcel`, or
`org.dhatim.fastexcel.reader` for Suite 8). The folders under `writer/` and `reader/` follow those package names.
Suite 8 tests a class from the reader module, so it sits under `reader/`.

The `group8-tests` folder is registered as a test source folder in `fastexcel-writer/pom.xml` and
`fastexcel-reader/pom.xml`, so our tests are part of the project's test suite. None of the ten test class names
existed in the project before.

---

## 2. Overview of the 10 test suites

Each suite tests **exactly one function**. Other methods of the same class are used only to build the fixture
or to read the result (for example `get(x, y)` is used to observe what `setRegion` did).

| # | Test class | Function under test | Approach | Interface-based characteristics | Functionality-based characteristics | Tests |
|---|---|---|---|---|---|---|
| 1 | `BitMatrixConstructorTest` | `BitMatrix(int, int)` | **ACoC** | sign of `height` | words needed per row | 9 |
| 2 | `BitMatrixSetRegionTest` | `BitMatrix.setRegion(int, int, int, int)` | **PWC** | sign of `left`, size of `width` | where the region lands | 9 |
| 3 | `BitMatrixFlipTest` | `BitMatrix.flip(int, int)` | **BCC** | value of `x`, value of `y` | state of the bit before flipping | 8 |
| 4 | `DynamicBitMatrixIsConflictTest` | `DynamicBitMatrix.isConflict(int, int, int, int)` | **MBCC** | number of rows in the query | query rows vs occupied rows; tile(s) the query falls in | 14 |
| 5 | `DynamicByteArrayIncreaseTest` | `DynamicByteArray.increase(int)` | **BCC** | value of `index` | number of calls on the same index | 8 |
| 6 | `DynamicByteArrayGetTest` | `DynamicByteArray.get(int)` | **ECC** | value of `index` | what the index points to | 7 |
| 7 | `RangeContainsTest` | `Range.contains(int, int)` | **MBCC** | `r` vs range, `c` vs range | how the range was built | 14 |
| 8 | `CellRangeAddressValueOfTest` | `CellRangeAddress.valueOf(String)` (reader) | **ECC** | colon separator, `$` markers | what `valueOf` does with the string | 4 |
| 9 | `CellAddressFormatTest` | `CellAddress.format(StringBuilder, int, int)` | **PWC** | value of `row`, state of `sb` | how the column name is produced | 12 |
| 10 | `StringCacheTest` | `StringCache.cacheString(String)` | **ACoC** | content of `s` | what the cache already holds | 9 |
| | | | | | **Total** | **94** |

**Each of the five combination approaches is used in exactly two suites:**

| Approach | Suites |
|---|---|
| ACoC — All Combinations Coverage | 1, 10 |
| ECC — Each Choice Coverage | 6, 8 |
| PWC — Pair-Wise Coverage | 2, 9 |
| BCC — Base Choice Coverage | 3, 5 |
| MBCC — Multiple Base Choice Coverage | 4, 7 |

**Why these classes?** `BitMatrix`, `DynamicBitMatrix`, `DynamicByteArray`, `StringCache` and the reader's
`CellRangeAddress` have **no** existing tests in the project. `Range.contains` and `CellAddress.format` have no
existing assertions either (`CorrectnessTest.colToName` only checks `convertNumToColString` with columns 26, 702 and
16383; our Suite 9 tests `format` with different columns). The functions take primitives or `String`s and return a
value or throw, which suits Input Space Partitioning well.

---

## 3. ISP vocabulary used in this README

- **Characteristic** — one way of splitting the input domain, for example "the sign of `height`".
- **Block** — one part of a characteristic, for example "negative", "zero" or "positive". The blocks of one
  characteristic are **disjoint** (no value is in two blocks) and **complete** (every value is in some block).
- **Interface-based characteristic (IB)** — built from the **parameters alone** (their type, sign, size, content),
  without knowing what the function does.
- **Functionality-based characteristic (FB)** — built from the **behaviour** of the function: what it computes, the
  state of the object, the internal rules (for example "the value is capped at 7").
- **Test requirement (TR)** — one combination of blocks that must be covered.
- **Combination approaches:**
  - **ACoC** — every combination of blocks: number of tests = ∏ Bᵢ.
  - **ECC** — every block of every characteristic at least once: number of tests = max Bᵢ.
  - **PWC** — every pair of blocks from any two characteristics at least once: at least (max Bᵢ) × (second-largest Bᵢ).
  - **BCC** — pick one base block per characteristic; the base test uses all base blocks; then change **one**
    characteristic at a time to each of its other blocks: 1 + Σ (Bᵢ − 1).
  - **MBCC** — like BCC but with **m** base tests; from each base, change one characteristic at a time to each of its
    **non-base** blocks: m + Σ m × (Bᵢ − bᵢ), where bᵢ is the number of base blocks of characteristic i.

In the tables, each test case `Tn` implements test requirement `TRn`, and the JUnit method has the name shown in the
"Test case name" column. Every JUnit method also has a `// TRn (...)` comment so the code can be traced back to this
README.

---

## Suite 1 — BitMatrixConstructorTest (ACoC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/BitMatrixConstructorTest.java`

`BitMatrix` is a 2-D grid of bits. It stores 32 bits in each `int`, so each row needs `(width + 31) / 32` ints
("words"). It is used by fastexcel to remember which cells are already merged.

### 1.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `public BitMatrix(int width, int height)` | A constructor with two primitive inputs, a precise validation rule and an observable result (`getWidth()`, `getHeight()`, `getRowSize()`). |

### 1.2 Parameters, return type, return values, exceptional behaviour (7b)

| Item | Description |
|---|---|
| Parameters | `width (int)` — number of columns; `height (int)` — number of rows |
| Return type | a new `BitMatrix` object |
| Return value | a matrix with `getWidth() == width`, `getHeight() == height` and `getRowSize() == (width + 31) / 32` |
| Exceptional behaviour | `IllegalArgumentException("Both dimensions must be greater than 0")` when `width < 1` or `height < 1` |

### 1.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 |
|---|---|---|---|---|
| **C1 = sign of `height`** | **Interface-based** | negative | zero | positive |
| **C2 = words needed per row for `width`** | **Functionality-based** | invalid (`width < 1`) | 1 word (1–32) | 2 words (33–64) |

- **Why C1 is interface-based:** it looks only at the value of the `height` parameter (its sign). We do not need to
  know anything about bit packing to split an `int` into negative, zero and positive.
- **Why C2 is functionality-based:** the split points 32/33 come from the **behaviour** of the constructor, which
  packs 32 bits into one `int`. A width of 32 needs one word, but 33 needs two. This characteristic only makes sense
  if you know how the constructor works.
- **Disjoint and complete:** every `int` is exactly one of negative / zero / positive. For C2 we restrict the valid
  widths to 1–64 (the domain of interest), and every width in that range is in exactly one block.

### 1.4 Combine partitions to define test requirements — ACoC (7d)

**ACoC** uses every combination of blocks. C1 has 3 blocks and C2 has 3 blocks, so we need **3 × 3 = 9** test
requirements. ACoC is affordable here because the model is small, and it lets us check that the constructor rejects
*every* invalid combination (a bad height with a good width, a good height with a bad width, and both bad).

| TR | C1 (height) | C2 (width) |
|---|---|---|
| TR1 | negative | invalid |
| TR2 | negative | 1 word |
| TR3 | negative | 2 words |
| TR4 | zero | invalid |
| TR5 | zero | 1 word |
| TR6 | zero | 2 words |
| TR7 | positive | invalid |
| TR8 | positive | 1 word |
| TR9 | positive | 2 words |

### 1.5 Derive test values and expected values (7e)

Chosen values: height **−1** (the negative value closest to the boundary), **0** (the boundary), **10** (an
ordinary positive). Width **0** (just below the valid range), **32** (the largest width that still fits in one word)
and **33** (the smallest width that needs a second word). The 32/33 pair sits exactly on the boundary between the two
C2 blocks, so an off-by-one mistake in `(width + 31) / 32` would be caught.

| Test | width | height | Expected result |
|---|---|---|---|
| T1 | 0 | −1 | `IllegalArgumentException` |
| T2 | 32 | −1 | `IllegalArgumentException` |
| T3 | 33 | −1 | `IllegalArgumentException` |
| T4 | 0 | 0 | `IllegalArgumentException` |
| T5 | 32 | 0 | `IllegalArgumentException` |
| T6 | 33 | 0 | `IllegalArgumentException` |
| T7 | 0 | 10 | `IllegalArgumentException("Both dimensions must be greater than 0")` |
| T8 | 32 | 10 | `getWidth() == 32`, `getHeight() == 10`, `getRowSize() == 1` |
| T9 | 33 | 10 | `getWidth() == 33`, `getHeight() == 10`, `getRowSize() == 2` |

### 1.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2) |
|---|---|---|---|
| T1 | `constructor_NegHeightInvalidWidth` | The goal of the test case is to verify that when the height is negative **and** the width is 0, the constructor throws `IllegalArgumentException`. | (negative, invalid) |
| T2 | `constructor_NegHeightOneWordWidth` | The goal of the test case is to verify that a negative height is rejected even when the width (32) is valid. | (negative, 1 word) |
| T3 | `constructor_NegHeightTwoWordWidth` | The goal of the test case is to verify that a negative height is rejected even when the width (33) is valid and needs two words. | (negative, 2 words) |
| T4 | `constructor_ZeroHeightInvalidWidth` | The goal of the test case is to verify that a 0 × 0 matrix is rejected with `IllegalArgumentException`. | (zero, invalid) |
| T5 | `constructor_ZeroHeightOneWordWidth` | The goal of the test case is to verify that a height of 0 (the boundary of the rule `height < 1`) is rejected even when the width is valid. | (zero, 1 word) |
| T6 | `constructor_ZeroHeightTwoWordWidth` | The goal of the test case is to verify that a height of 0 is rejected for a two-word width as well. | (zero, 2 words) |
| T7 | `constructor_PosHeightInvalidWidth` | The goal of the test case is to verify that a width of 0 is rejected even when the height is valid, and that the message is `"Both dimensions must be greater than 0"`. | (positive, invalid) |
| T8 | `constructor_PosHeightOneWordWidth` | The goal of the test case is to verify that a 32 × 10 matrix is created with width 32, height 10 and exactly one 32-bit word per row. | (positive, 1 word) |
| T9 | `constructor_PosHeightTwoWordWidth` | The goal of the test case is to verify that a width of 33 needs a second word, so `getRowSize()` returns 2. | (positive, 2 words) |

---

## Suite 2 — BitMatrixSetRegionTest (PWC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/BitMatrixSetRegionTest.java`

### 2.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `public void setRegion(int left, int top, int width, int height)` | It has four `int` inputs, three validation rules checked in a fixed order, and an effect we can observe with `get(x, y)`. |

### 2.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates a fresh `new BitMatrix(64, 64)` (all bits clear, 2 words per row).
Unless a test says otherwise, `top = 5` and `height = 2`, so the tests focus on `left` and `width`.

| Item | Description |
|---|---|
| Parameters | `left (int)`, `top (int)`, `width (int)`, `height (int)` |
| Return type | `void` |
| Return value | none — every bit with `left ≤ x < left + width` and `top ≤ y < top + height` becomes `true`; observed with `get(x, y)` |
| Exceptional behaviour (checked **in this order**) | 1. `left < 0 \|\| top < 0` → `IllegalArgumentException("Left and top must be nonnegative")` <br> 2. `width < 1 \|\| height < 1` → `IllegalArgumentException("Height and width must be at least 1")` <br> 3. region goes past the matrix → `IllegalArgumentException("The region must fit inside the matrix")` |

### 2.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 |
|---|---|---|---|---|
| **C1 = sign of `left`** | **Interface-based** | negative | zero | positive |
| **C2 = size of `width`** | **Interface-based** | `< 1` | `= 1` | `> 1` |
| **C3 = where the region lands** | **Functionality-based** | inside one 32-bit word | crosses the x = 31/32 word boundary | goes outside the matrix |

- **Why C1 and C2 are interface-based:** each looks at a single parameter value on its own (sign of `left`, size of
  `width`). No knowledge of the implementation is needed.
- **Why C3 is functionality-based:** "inside one word" and "crosses the word boundary" only matter because the
  method packs 32 bits per `int` and has to write into two different ints when the region crosses x = 31/32.
  "Outside the matrix" comes from the method's third guard. So C3 is based on the behaviour of `setRegion`.
- **Disjoint and complete:** every region either fits in one word, crosses a word, or does not fit.

### 2.4 Combine partitions to define test requirements — PWC (7d)

**PWC** requires every **pair** of blocks from any two characteristics to appear together in at least one test.
With three characteristics of 3 blocks each, All Combinations would need 27 tests; PWC needs only
**3 × 3 = 9**. We built the 9 rows as a 3-level orthogonal array (a Latin square): C1 and C2 go through all 9
pairs, and C3 is placed so that each C3 block appears exactly once with every C1 block and every C2 block.

| TR | C1 (left) | C2 (width) | C3 (region) |
|---|---|---|---|
| TR1 | negative | < 1 | inside word |
| TR2 | negative | = 1 | crosses word |
| TR3 | negative | > 1 | outside |
| TR4 | zero | < 1 | crosses word |
| TR5 | zero | = 1 | outside |
| TR6 | zero | > 1 | inside word |
| TR7 | positive | < 1 | outside |
| TR8 | positive | = 1 | inside word |
| TR9 | positive | > 1 | crosses word |

**Pair check:** C1×C2 — all 9 pairs ✓ · C1×C3 — all 9 pairs ✓ · C2×C3 — all 9 pairs ✓

**Infeasible combinations.** Some rows combine an invalid parameter with a placement block. When `left` is negative
or `width < 1` the method stops at a guard **before** it places anything, so the C3 block only describes the region
that *would* have been set. TR4 (zero, < 1, crosses word) is truly infeasible: a region with no columns cannot cross a
word boundary. We kept TR4 to keep the pairs (zero, < 1) and (< 1, crosses word) in the table, and used the closest
feasible values (`left = 0`, `width = 0`). This is the standard way to handle an infeasible pair in PWC: the test is
still run, and it checks the guard that the input actually reaches.

### 2.5 Derive test values and expected values (7e)

Chosen values: `left` **−1** (closest negative), **0** (boundary), **5 / 30 / 60** (positive values picked to place
the region inside a word, across the 31/32 boundary, or near the right edge). `width` **0** (boundary below 1), **1**
(the smallest valid width), **4** or **70** (> 1; 70 is wider than the 64-bit matrix). To land "outside" with a small
width we moved the region down to `top = 63`, so rows 63–64 run off the bottom of the 64-row matrix.

| Test | left | top | width | height | Expected result |
|---|---|---|---|---|---|
| T1 | −1 | 5 | 0 | 2 | IAE *"Left and top must be nonnegative"* |
| T2 | −1 | 5 | 1 | 2 | IAE *"Left and top must be nonnegative"* |
| T3 | −1 | 5 | 70 | 2 | IAE *"Left and top must be nonnegative"* |
| T4 | 0 | 5 | 0 | 2 | IAE *"Height and width must be at least 1"* |
| T5 | 0 | 63 | 1 | 2 | IAE *"The region must fit inside the matrix"* (63 + 2 > 64) |
| T6 | 0 | 5 | 4 | 2 | bits x = 0..3, y = 5..6 are set — exactly 8 bits in the matrix |
| T7 | 60 | 63 | 0 | 2 | IAE *"Height and width must be at least 1"* (the region would also be outside) |
| T8 | 5 | 5 | 1 | 1 | only bit (5, 5) is set — exactly 1 bit in the matrix |
| T9 | 30 | 5 | 4 | 2 | bits x = 30..33, y = 5..6 are set — exactly 8 bits, split across two words |

For the valid cases (T6, T8, T9) the test also counts all set bits in the 64 × 64 matrix, so it proves that **no
extra** bits were set, and checks the neighbours just outside the region (for example (29, 5) and (34, 5) in T9).

### 2.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `setRegion_NegLeftZeroWidth` | The goal of the test case is to verify the guard order: when `left` is negative **and** `width` is 0, the non-negative guard fires first. | (negative, < 1, inside word) |
| T2 | `setRegion_NegLeftUnitWidth` | The goal of the test case is to verify that a negative `left` is rejected with a 1-wide region. | (negative, = 1, crosses word) |
| T3 | `setRegion_NegLeftTooWide` | The goal of the test case is to verify that a negative `left` is reported before the fit check, even though the 70-wide region is also too wide. | (negative, > 1, outside) |
| T4 | `setRegion_ZeroLeftZeroWidth` | The goal of the test case is to verify that a width of 0 is rejected with the min-size message when `left` is on its boundary (0). | (zero, < 1, crosses word) |
| T5 | `setRegion_ZeroLeftOutsideMatrix` | The goal of the test case is to verify that a region that runs off the bottom of the matrix (rows 63–64) is rejected by the fit guard. | (zero, = 1, outside) |
| T6 | `setRegion_ZeroLeftInsideWord` | The goal of the test case is to verify that a valid 4 × 2 region at the left edge sets exactly those 8 bits and nothing else. | (zero, > 1, inside word) |
| T7 | `setRegion_PosLeftZeroWidthOutside` | The goal of the test case is to verify the guard order: the min-size guard fires before the fit guard. | (positive, < 1, outside) |
| T8 | `setRegion_SingleCell` | The goal of the test case is to verify that a 1 × 1 region sets only bit (5, 5). | (positive, = 1, inside word) |
| T9 | `setRegion_CrossesWordBoundary` | The goal of the test case is to verify that a region spanning x = 30..33 sets bits in both the first and the second 32-bit word. | (positive, > 1, crosses word) |

---

## Suite 3 — BitMatrixFlipTest (BCC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/BitMatrixFlipTest.java`

### 3.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `public void flip(int x, int y)` | Two `int` inputs and an effect we can observe with `get(x, y)`. It computes an array offset from `x` and `y` **without any bounds check**, so out-of-range values are interesting. |

### 3.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates a fresh `new BitMatrix(64, 64)` — all bits clear, 2 words per row, 128 ints in total.

| Item | Description |
|---|---|
| Parameters | `x (int)` — column, `y (int)` — row |
| Return type | `void` |
| Return value | none — the bit at (x, y) is inverted: `bits[y * 2 + x / 32] ^= 1 << (x & 31)`; observed with `get(x, y)` |
| Exceptional behaviour | none declared. Because there is no bounds check, an out-of-range `y` makes the array index invalid → `ArrayIndexOutOfBoundsException`; an out-of-range `x` can silently flip **a different bit**. |

### 3.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 | b5 |
|---|---|---|---|---|---|---|
| **C1 = value of `x`** | **Interface-based** | interior (5) **[base]** | 0 | width − 1 (63) | negative (−1) | = width (64) |
| **C2 = value of `y`** | **Interface-based** | interior (5) **[base]** | negative (−1) | = height (64) | | |
| **C3 = state of the bit before flipping** | **Functionality-based** | clear **[base]** | already set | | | |

- **Why C1 and C2 are interface-based:** they only look at where the parameter value lies relative to the valid
  index range `[0, 63]` (below it, on its edges, inside it, or just above it).
- **Why C3 is functionality-based:** the result of `flip` depends on the **state** of the matrix: XOR turns a
  clear bit on and a set bit off. This is behaviour, not a property of the parameters.
- **Why only 3 blocks for `y`:** the first-row / last-row cases for `y` behave like the interior case (the offset is
  just `y * 2`), so we focused `y` on the two invalid neighbours. `x` gets both edges because `x` decides the word
  and the bit inside the word.

### 3.4 Combine partitions to define test requirements — BCC (7d)

**Base choice:** (interior x, interior y, clear bit) — the most common, normal use of `flip`.
BCC keeps the base and changes **one** characteristic at a time to each of its other blocks.

Number of tests = 1 + (5 − 1) + (3 − 1) + (2 − 1) = **8**.

| TR | C1 (x) | C2 (y) | C3 (bit) | Changed from base |
|---|---|---|---|---|
| TR1 | interior | interior | clear | — (base test) |
| TR2 | 0 | interior | clear | C1 |
| TR3 | 63 | interior | clear | C1 |
| TR4 | −1 | interior | clear | C1 |
| TR5 | 64 | interior | clear | C1 |
| TR6 | interior | −1 | clear | C2 |
| TR7 | interior | 64 | clear | C2 |
| TR8 | interior | interior | already set | C3 |

### 3.5 Derive test values and expected values (7e)

The interior value is 5 for both `x` and `y`. The expected results for the invalid `x` values come from working out
the formula by hand:

- `flip(-1, 5)`: `-1 / 32 = 0` (Java rounds toward zero) and `-1 & 31 = 31`, so the method flips word 10, bit 31 —
  that is the bit **(31, 5)**.
- `flip(64, 5)`: `64 / 32 = 2`, so the offset is `5 * 2 + 2 = 12`, which is the first word of row 6; `64 & 31 = 0`,
  so the method flips bit **(0, 6)**.
- `flip(5, -1)`: offset `-2` → `ArrayIndexOutOfBoundsException`. `flip(5, 64)`: offset `128` (array length 128) →
  `ArrayIndexOutOfBoundsException`.

| Test | Setup | Call | Expected result |
|---|---|---|---|
| T1 | — | `flip(5, 5)` | `get(5, 5) == true` |
| T2 | — | `flip(0, 5)` | `get(0, 5) == true` |
| T3 | — | `flip(63, 5)` | `get(63, 5) == true` |
| T4 | — | `flip(-1, 5)` | no exception; bit **(31, 5)** is now on |
| T5 | — | `flip(64, 5)` | no exception; bit **(0, 6)** is now on |
| T6 | — | `flip(5, -1)` | `ArrayIndexOutOfBoundsException` |
| T7 | — | `flip(5, 64)` | `ArrayIndexOutOfBoundsException` |
| T8 | `set(5, 5)` | `flip(5, 5)` | `get(5, 5) == false` |

### 3.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `flip_InteriorClearBit` | The goal of the test case is to verify that flipping a clear interior bit turns it on. | (interior, interior, clear) |
| T2 | `flip_FirstColumn` | The goal of the test case is to verify that the first column (x = 0) is flipped correctly. | (0, interior, clear) |
| T3 | `flip_LastColumn` | The goal of the test case is to verify that the last column (x = 63), the top bit of the second word, is flipped correctly. | (63, interior, clear) |
| T4 | `flip_NegativeXFlipsWrongBit` | The goal of the test case is to verify (and document) that a negative `x` is not rejected: no exception is thrown and bit (31, 5) is flipped instead. | (−1, interior, clear) |
| T5 | `flip_XEqualsWidthWrapsToNextRow` | The goal of the test case is to verify (and document) that `x == width` is not rejected: no exception is thrown and bit (0, 6) on the next row is flipped instead. | (64, interior, clear) |
| T6 | `flip_NegativeYThrows` | The goal of the test case is to verify that a negative `y` throws `ArrayIndexOutOfBoundsException`. | (interior, −1, clear) |
| T7 | `flip_YEqualsHeightThrows` | The goal of the test case is to verify that `y == height` throws `ArrayIndexOutOfBoundsException`. | (interior, 64, clear) |
| T8 | `flip_SetBitTurnsOff` | The goal of the test case is to verify that flipping a bit that is already on turns it off. | (interior, interior, already set) |

---

## Suite 4 — DynamicBitMatrixIsConflictTest (MBCC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/DynamicBitMatrixIsConflictTest.java`

`DynamicBitMatrix` is a very large bit grid (up to 16,384 columns × 1,048,576 rows) that is stored as small
64-column × 1024-row `BitMatrix` **tiles**. A tile is only created when a region is set inside it. fastexcel uses
`isConflict` to check that a new merged-cell range does not overlap a range that was already merged.

### 4.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `boolean isConflict(int top, int left, int bottom, int right)` (package-private) | It returns a `boolean` for a query rectangle, has two clear internal paths (a four-corner check, then an interior scan) and depends on how the data is split into tiles. |

### 4.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates `new DynamicBitMatrix(Worksheet.MAX_COLS, Worksheet.MAX_ROWS)`
(16,384 × 1,048,576) and occupies **rows 5–10, columns 60–70** with `setRegion(5, 60, 10, 70)`. These columns fall in
**two tiles**: tile 0 (columns 0–63) and tile 1 (columns 64–127). No other tile exists.

| Item | Description |
|---|---|
| Parameters | `top`, `left`, `bottom`, `right` (all `int`) — the query rectangle, all bounds inclusive |
| Return type | `boolean` |
| Return value | `true` if any cell of the query rectangle is already occupied, otherwise `false` |
| How it works | First it checks the four **corners** of the rectangle. If none is occupied, it scans every other cell in a double loop (**interior scan**). It returns `true` at the first occupied cell. |
| Exceptional behaviour | None for non-negative arguments: a query in a tile that was never created simply returns `false`. Negative coordinates are not validated and give unpredictable results (an exception for a negative `top`, a silent wrong answer for a negative `left`), so negative values are **excluded** from our domain. |

### 4.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 | b5 |
|---|---|---|---|---|---|---|
| **C1 = number of rows in the query** | **Interface-based** | several rows (`top < bottom`) **[base]** | single row (`top == bottom`) | | | |
| **C2 = query rows compared with the occupied rows 5–10** | **Functionality-based** | inside **[base]** | above | overlaps the top edge | below | encloses (starts above and ends below) |
| **C3 = which tile(s) the query columns fall in** | **Functionality-based** | left tile only **[base A]** | spans the tile seam 63/64 **[base B]** | right tile only | a tile never created | |

- **Why C1 is interface-based:** it depends only on the two parameters `top` and `bottom` — no fixture and no
  knowledge of the method is needed.
- **Why C2 is functionality-based:** it compares the query with the occupied area, which is **state of the object**,
  not a parameter. The "encloses" block is special: all four corners of the query are free, but occupied cells lie
  inside, so it is the only block that forces the method into the **interior scan**. Every other "true" answer is
  found by the corner check.
- **Why C3 is functionality-based:** it comes from the internal **64-column tiling** and the rule that tiles are
  created only when used. A query inside one tile, a query across two tiles, and a query in a missing tile go through
  different code (`isInNullArea` returns `true` for the missing tile).

### 4.4 Combine partitions to define test requirements — MBCC (7d)

**Base choices:** C1 = several rows, C2 = inside, and **two** base blocks for C3 (left tile only, spans the seam).
We use two bases because "inside one tile" and "across two tiles" are both normal uses and they run through
different code. So there are **m = 2 base tests**:

- **Base A** = (several rows, inside, left tile)
- **Base B** = (several rows, inside, spans seam)

From each base we change one characteristic at a time to each of its **non-base** blocks:

Number of TRs = m + Σ m × (Bᵢ − bᵢ) = 2 + 2 × [(2 − 1) + (5 − 1) + (4 − 2)] = 2 + 2 × 7 = **16**.

When C3 changes to "right tile only" or "never-created tile", the result is the **same** test from base A and from
base B (C1 and C2 have only one base block, so the rest of the row is identical). These 2 duplicates are merged →
**14 tests**.

| TR | C1 (rows) | C2 (vs occupied) | C3 (tile) | Derived from |
|---|---|---|---|---|
| TR1 | several | inside | left tile | **Base A** |
| TR2 | several | inside | seam | **Base B** |
| TR3 | single | inside | left tile | A, change C1 |
| TR4 | single | inside | seam | B, change C1 |
| TR5 | several | above | left tile | A, change C2 |
| TR6 | several | overlaps top | left tile | A, change C2 |
| TR7 | several | below | left tile | A, change C2 |
| TR8 | several | encloses | left tile | A, change C2 |
| TR9 | several | above | seam | B, change C2 |
| TR10 | several | overlaps top | seam | B, change C2 |
| TR11 | several | below | seam | B, change C2 |
| TR12 | several | encloses | seam | B, change C2 |
| TR13 | several | inside | right tile | A and B, change C3 (merged) |
| TR14 | several | inside | never-created tile | A and B, change C3 (merged) |

### 4.5 Derive test values and expected values (7e)

Columns: **61–62** are inside the left tile and inside the occupied columns; **63–64** cross the seam between tile 0
and tile 1; **65–66** are inside the right tile; **200–201** are in tile 3, which was never created.
Rows: **6–8** inside, **7** a single row inside, **0–3** above, **3–6** overlaps the top edge (row 5), **12–14**
below, **0–20** encloses rows 5–10.

| Test | Query (top, left, bottom, right) | Expected | Decided by |
|---|---|---|---|
| T1 | (6, 61, 8, 62) | `true` | corner check |
| T2 | (6, 63, 8, 64) | `true` | corner check |
| T3 | (7, 61, 7, 62) | `true` | corner check |
| T4 | (7, 63, 7, 64) | `true` | corner check |
| T5 | (0, 61, 3, 62) | `false` | full scan finds nothing |
| T6 | (3, 61, 6, 62) | `true` | corner check (the bottom corners in row 6) |
| T7 | (12, 61, 14, 62) | `false` | full scan finds nothing |
| T8 | (0, 61, 20, 62) | `true` | **interior scan** (all 4 corners are free) |
| T9 | (0, 63, 3, 64) | `false` | full scan finds nothing |
| T10 | (3, 63, 6, 64) | `true` | corner check |
| T11 | (12, 63, 14, 64) | `false` | full scan finds nothing |
| T12 | (0, 63, 20, 64) | `true` | **interior scan** across two tiles |
| T13 | (6, 65, 8, 66) | `true` | corner check in tile 1 |
| T14 | (6, 200, 8, 201) | `false` | every lookup lands in a tile that was never created |

In T8 the test also asserts that the corners (0, 61) and (20, 62) are free, which proves the `true` really comes
from the interior scan.

### 4.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `isConflict_SeveralRowsInsideLeftTile` | The goal of the test case is to verify that a query fully inside the occupied area, in the left tile, is reported as a conflict. | (several, inside, left) |
| T2 | `isConflict_SeveralRowsInsideAcrossSeam` | The goal of the test case is to verify that a query inside the occupied area that crosses the tile seam (columns 63–64) is reported as a conflict. | (several, inside, seam) |
| T3 | `isConflict_SingleRowInsideLeftTile` | The goal of the test case is to verify that a one-row query is handled as a valid rectangle and detected. | (single, inside, left) |
| T4 | `isConflict_SingleRowInsideAcrossSeam` | The goal of the test case is to verify that a one-row query across the seam is detected. | (single, inside, seam) |
| T5 | `isConflict_AboveLeftTile` | The goal of the test case is to verify that a query above the occupied rows, in the left tile, is not a conflict. | (several, above, left) |
| T6 | `isConflict_OverlapsTopLeftTile` | The goal of the test case is to verify that a query overlapping only the top edge, in the left tile, is a conflict. | (several, overlaps top, left) |
| T7 | `isConflict_BelowLeftTile` | The goal of the test case is to verify that a query below the occupied rows, in the left tile, is not a conflict. | (several, below, left) |
| T8 | `isConflict_EnclosesLeftTile` | The goal of the test case is to verify that the interior scan finds occupied cells when all four corners of the query are free. | (several, encloses, left) |
| T9 | `isConflict_AboveAcrossSeam` | The goal of the test case is to verify that a query crossing the seam but above the occupied rows is not a conflict. | (several, above, seam) |
| T10 | `isConflict_OverlapsTopAcrossSeam` | The goal of the test case is to verify that a query crossing the seam and overlapping the top edge is a conflict. | (several, overlaps top, seam) |
| T11 | `isConflict_BelowAcrossSeam` | The goal of the test case is to verify that a query crossing the seam but below the occupied rows is not a conflict. | (several, below, seam) |
| T12 | `isConflict_EnclosesAcrossSeam` | The goal of the test case is to verify that the interior scan also works when the query spans two tiles. | (several, encloses, seam) |
| T13 | `isConflict_InsideRightTile` | The goal of the test case is to verify that the part of the region stored in the second tile (columns 64+) is also detected. | (several, inside, right) |
| T14 | `isConflict_NeverCreatedTile` | The goal of the test case is to verify that a query in a tile that was never created returns `false` and does not throw. | (several, inside, never created) |

---

## Suite 5 — DynamicByteArrayIncreaseTest (BCC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/DynamicByteArrayIncreaseTest.java`

`DynamicByteArray` is a byte array that grows in 64-byte **blocks** (block 0 = indexes 0–63, block 1 = 64–127, …).
Blocks are created only when written. fastexcel uses `increase` to count the outline (grouping) level of a row or
column, and Excel allows at most 7 levels.

### 5.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `void increase(int index)` (package-private) | One `int` input, two explicit error rules (index limit and level cap), and an effect we can read with `get(index)`. |

### 5.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates `new DynamicByteArray(100)`, so `MAX_LENGTH = 100`.

| Item | Description |
|---|---|
| Parameters | `index (int)` |
| Return type | `void` |
| Return value | none — the byte at `index` goes up by 1; observed with `get(index)` |
| Exceptional behaviour | `IllegalArgumentException` when `index >= MAX_LENGTH`; `IllegalStateException("…has reached the maximum 7…")` when the value would go above 7; a negative index is **not checked** and throws `ArrayIndexOutOfBoundsException` |

### 5.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 | b5 | b6 |
|---|---|---|---|---|---|---|---|
| **C1 = value of `index`** | **Interface-based** | positive inside block 0 (10) **[base]** | 0 | 64 (first index of a new block) | negative (−1) | = MAX (100) | > MAX (150) |
| **C2 = number of calls on the same index** | **Functionality-based** | 1 **[base]** | 7 (at the cap) | 8 (over the cap) | | | |

- **Why C1 is interface-based:** it is about the value of the single parameter `index` compared with its valid range
  0 … MAX − 1 (the lower edge 0, a normal value, a value just below 0, the upper limit and a value beyond it).
  64 is included as a boundary value where a new storage block starts.
- **Why C2 is functionality-based:** the number 7 comes from the **behaviour** of `increase` — the grouping level is
  capped at 7. It describes the state that repeated calls build up, not a parameter value.

### 5.4 Combine partitions to define test requirements — BCC (7d)

**Base choice:** (index 10, 1 call) — the normal use: one increase at a valid index.
Change one characteristic at a time to each of its other blocks; the other one stays at its base block.

Number of tests = 1 + (6 − 1) + (3 − 1) = **8**.

| TR | C1 (index) | C2 (calls) | Changed from base |
|---|---|---|---|
| TR1 | 10 | 1 | — (base test) |
| TR2 | 0 | 1 | C1 |
| TR3 | 64 | 1 | C1 |
| TR4 | −1 | 1 | C1 |
| TR5 | 100 | 1 | C1 |
| TR6 | 150 | 1 | C1 |
| TR7 | 10 | 7 | C2 |
| TR8 | 10 | 8 | C2 |

### 5.5 Derive test values and expected values (7e)

| Test | index | Calls | Expected result |
|---|---|---|---|
| T1 | 10 | 1 | `get(10) == 1` |
| T2 | 0 | 1 | `get(0) == 1` |
| T3 | 64 | 1 | `get(64) == 1` (a second block is created) |
| T4 | −1 | 1 | `ArrayIndexOutOfBoundsException` (negative index is not checked) |
| T5 | 100 | 1 | `IllegalArgumentException` |
| T6 | 150 | 1 | `IllegalArgumentException` |
| T7 | 10 | 7 | `get(10) == 7`, no exception |
| T8 | 10 | 8 | the first 7 calls succeed; the 8th call throws `IllegalStateException` |

### 5.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2) |
|---|---|---|---|
| T1 | `increase_OnceInFirstBlock` | The goal of the test case is to verify that one call raises the value at index 10 from 0 to 1. | (10, 1) |
| T2 | `increase_FirstIndex` | The goal of the test case is to verify that index 0, the first position of the array, can be increased. | (0, 1) |
| T3 | `increase_NewBlock` | The goal of the test case is to verify that index 64 creates a second storage block and stores 1 there. | (64, 1) |
| T4 | `increase_NegativeIndexThrows` | The goal of the test case is to verify (and document) that a negative index is not checked and throws `ArrayIndexOutOfBoundsException`. | (−1, 1) |
| T5 | `increase_IndexEqualsMaxThrows` | The goal of the test case is to verify that `index == MAX_LENGTH` is rejected with `IllegalArgumentException`. | (100, 1) |
| T6 | `increase_IndexAboveMaxThrows` | The goal of the test case is to verify that an index above `MAX_LENGTH` is rejected with `IllegalArgumentException`. | (150, 1) |
| T7 | `increase_SevenTimesReachesCap` | The goal of the test case is to verify that 7 calls on the same index reach the maximum level 7 without an exception. | (10, 7) |
| T8 | `increase_EighthTimeThrows` | The goal of the test case is to verify that the 8th call on the same index throws `IllegalStateException`. | (10, 8) |

---

## Suite 6 — DynamicByteArrayGetTest (ECC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/DynamicByteArrayGetTest.java`

### 6.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `byte get(int index)` (package-private) | One `int` input, a `byte` result, and different behaviour depending on whether the storage block exists. |

### 6.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates `new DynamicByteArray(100)` (`MAX_LENGTH = 100`) and stores
`set(0, 1)`, `set(63, 2)`, `set(64, 3)`, `set(99, 4)`. After this, block 0 (indexes 0–63) and block 1 (64–127) exist.
The four different stored values let each test prove that it read the right slot.

| Item | Description |
|---|---|
| Parameters | `index (int)` |
| Return type | `byte` |
| Return value | the stored byte, or `0` if that slot or block was never written |
| Exceptional behaviour | **no check against `MAX_LENGTH`** (unlike `set` and `increase`); a negative index throws `ArrayIndexOutOfBoundsException` |

### 6.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 | b5 | b6 | b7 |
|---|---|---|---|---|---|---|---|---|
| **C1 = value of `index`** | **Interface-based** | negative (−1) | 0 | 63 | 64 | MAX − 1 (99) | = MAX (100) | far beyond MAX (500) |
| **C2 = what the index points to** | **Functionality-based** | a written slot | an unwritten slot in an existing block | a block never created | no valid slot (before the start of block 0) | | | |

- **Why C1 is interface-based:** it only uses the value of `index` against the numbers that define the valid range
  and the block edges (0, 63/64, 99/100).
- **Why C2 is functionality-based:** it depends on the **lazy block storage** — whether the block exists and
  whether the slot inside it was written. That is internal state and behaviour.

### 6.4 Combine partitions to define test requirements — ECC (7d)

**ECC** needs every block of every characteristic in at least one test. The largest characteristic has 7 blocks,
so we need **max(7, 4) = 7** tests. We paired the blocks so that every C2 block also appears at least once:

| TR | C1 (index) | C2 (points to) |
|---|---|---|
| TR1 | −1 | no valid slot |
| TR2 | 0 | written |
| TR3 | 63 | written |
| TR4 | 64 | written |
| TR5 | 99 | written |
| TR6 | 100 | unwritten slot in an existing block |
| TR7 | 500 | block never created |

**Block check:** all 7 C1 blocks ✓; C2 — written (TR2–TR5), unwritten (TR6), never created (TR7), no valid slot
(TR1) ✓. Index 100 lands in block 1 at position 36, which exists but was never written; index 500 is in block 7,
which does not exist.

### 6.5 Derive test values and expected values (7e)

| Test | index | Expected result |
|---|---|---|
| T1 | −1 | `ArrayIndexOutOfBoundsException` |
| T2 | 0 | `1` |
| T3 | 63 | `2` |
| T4 | 64 | `3` |
| T5 | 99 | `4` |
| T6 | 100 | `0` — no exception, even though `set(100, …)` throws `IllegalArgumentException` |
| T7 | 500 | `0` — no exception |

T6 also calls `set(100, 1)` and checks that it throws, to show the inconsistency between `get` and `set`.

### 6.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2) |
|---|---|---|---|
| T1 | `get_NegativeIndexThrows` | The goal of the test case is to verify that a negative index, which points to no valid slot, throws `ArrayIndexOutOfBoundsException`. | (−1, no valid slot) |
| T2 | `get_FirstIndex` | The goal of the test case is to verify that index 0 returns the value stored there (1). | (0, written) |
| T3 | `get_LastOfFirstBlock` | The goal of the test case is to verify that index 63, the last byte of block 0, returns its stored value (2). | (63, written) |
| T4 | `get_FirstOfSecondBlock` | The goal of the test case is to verify that index 64, the first byte of block 1, returns its stored value (3). | (64, written) |
| T5 | `get_LastValidIndex` | The goal of the test case is to verify that the last valid index (99) returns its stored value (4). | (99, written) |
| T6 | `get_IndexAtMaxReturnsZero` | The goal of the test case is to verify (and document) that reading `index == MAX_LENGTH` returns 0 instead of throwing. | (100, unwritten slot) |
| T7 | `get_NeverCreatedBlockReturnsZero` | The goal of the test case is to verify that reading from a block that was never created returns 0 without an exception. | (500, block never created) |

---

## Suite 7 — RangeContainsTest (MBCC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/RangeContainsTest.java`

### 7.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `public boolean contains(int r, int c)` | Two `int` inputs, a `boolean` result, and four inclusive boundaries (`top`, `bottom`, `left`, `right`) to test. |

### 7.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** `@BeforeEach` creates `new Workbook(new ByteArrayOutputStream(), "Test", "1.0")` and a worksheet
`"Sheet 1"`; `@AfterEach` calls `workbook.finish()`. Ranges are built with `ws.range(top, left, bottom, right)`.
The `Range` constructor **reorders** the corners so that `top ≤ bottom` and `left ≤ right`.

| Item | Description |
|---|---|
| Parameters | `r (int)` — row, `c (int)` — column (both 0-based) |
| Return type | `boolean` |
| Return value | `true` if `top ≤ r ≤ bottom` and `left ≤ c ≤ right` (edges included) |
| Exceptional behaviour | none in `contains` |

### 7.3 Model the input domain (7c)

The range used is rows 5–10, columns 5–10.

| Characteristic | Type | b1 | b2 | b3 | b4 | b5 |
|---|---|---|---|---|---|---|
| **C1 = `r` compared with the range** | **Interface-based** | inside | = top | < top | = bottom | > bottom |
| **C2 = `c` compared with the range** | **Interface-based** | inside | = left | < left | = right | > right |
| **C3 = how the range was built** | **Functionality-based** | in order `range(5, 5, 10, 10)` | reversed `range(10, 10, 5, 5)` | | | |

- **Why C1 and C2 are interface-based:** each looks at one parameter and places its value relative to the range
  limits: below, on the lower edge, inside, on the upper edge, above.
- **Why C3 is functionality-based:** the corner-reordering is **behaviour** of the `Range` constructor. A reversed
  range must behave exactly like an in-order one, and only someone who knows about the reordering would think of
  this characteristic.

### 7.4 Combine partitions to define test requirements — MBCC (7d)

**Two base choices:**

- **Base A** = (inside, inside, in order) — a normal interior query on a normally built range.
- **Base B** = (= top, = left, reversed) — the top-left corner of a range built "the wrong way round". This is a
  second important normal case: it checks the edges after reordering.

Non-base blocks: C1 → {< top, = bottom, > bottom}; C2 → {< left, = right, > right}; C3 → none (both of its blocks
are base blocks).

Number of TRs = m + Σ m × (Bᵢ − bᵢ) = 2 + 2 × (3 + 3 + 0) = **14**.

| TR | C1 (r) | C2 (c) | C3 (built) | Derived from |
|---|---|---|---|---|
| TR1 | inside | inside | in order | **Base A** |
| TR2 | < top | inside | in order | A, change C1 |
| TR3 | = bottom | inside | in order | A, change C1 |
| TR4 | > bottom | inside | in order | A, change C1 |
| TR5 | inside | < left | in order | A, change C2 |
| TR6 | inside | = right | in order | A, change C2 |
| TR7 | inside | > right | in order | A, change C2 |
| TR8 | = top | = left | reversed | **Base B** |
| TR9 | < top | = left | reversed | B, change C1 |
| TR10 | = bottom | = left | reversed | B, change C1 |
| TR11 | > bottom | = left | reversed | B, change C1 |
| TR12 | = top | < left | reversed | B, change C2 |
| TR13 | = top | = right | reversed | B, change C2 |
| TR14 | = top | > right | reversed | B, change C2 |

(Note: the non-base blocks "= top" of C1 and "= left" of C2 are covered by Base B, and "inside" is covered by
Base A, so every block is used.)

### 7.5 Derive test values and expected values (7e)

Boundary values: **4** (just below 5), **5** (top / left), **7** (inside), **10** (bottom / right), **11** (just
above 10).

| Test | Range built as | r | c | Expected |
|---|---|---|---|---|
| T1 | `range(5, 5, 10, 10)` | 7 | 7 | `true` |
| T2 | `range(5, 5, 10, 10)` | 4 | 7 | `false` |
| T3 | `range(5, 5, 10, 10)` | 10 | 7 | `true` |
| T4 | `range(5, 5, 10, 10)` | 11 | 7 | `false` |
| T5 | `range(5, 5, 10, 10)` | 7 | 4 | `false` |
| T6 | `range(5, 5, 10, 10)` | 7 | 10 | `true` |
| T7 | `range(5, 5, 10, 10)` | 7 | 11 | `false` |
| T8 | `range(10, 10, 5, 5)` | 5 | 5 | `true` |
| T9 | `range(10, 10, 5, 5)` | 4 | 5 | `false` |
| T10 | `range(10, 10, 5, 5)` | 10 | 5 | `true` |
| T11 | `range(10, 10, 5, 5)` | 11 | 5 | `false` |
| T12 | `range(10, 10, 5, 5)` | 5 | 4 | `false` |
| T13 | `range(10, 10, 5, 5)` | 5 | 10 | `true` |
| T14 | `range(10, 10, 5, 5)` | 5 | 11 | `false` |

### 7.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `contains_InteriorInOrder` | The goal of the test case is to verify that an interior cell of a normally built range is contained. | (inside, inside, in order) |
| T2 | `contains_AboveTopInOrder` | The goal of the test case is to verify that the row just above the range is not contained. | (< top, inside, in order) |
| T3 | `contains_BottomRowInOrder` | The goal of the test case is to verify that the bottom row is contained (inclusive edge). | (= bottom, inside, in order) |
| T4 | `contains_BelowBottomInOrder` | The goal of the test case is to verify that the row just below the range is not contained. | (> bottom, inside, in order) |
| T5 | `contains_LeftOfLeftInOrder` | The goal of the test case is to verify that the column just left of the range is not contained. | (inside, < left, in order) |
| T6 | `contains_RightColumnInOrder` | The goal of the test case is to verify that the right column is contained (inclusive edge). | (inside, = right, in order) |
| T7 | `contains_RightOfRightInOrder` | The goal of the test case is to verify that the column just right of the range is not contained. | (inside, > right, in order) |
| T8 | `contains_TopLeftCornerReversed` | The goal of the test case is to verify that after building the range with reversed corners, the top-left corner (5, 5) is contained. | (= top, = left, reversed) |
| T9 | `contains_AboveTopReversed` | The goal of the test case is to verify that a reversed range still excludes the row above its top. | (< top, = left, reversed) |
| T10 | `contains_BottomRowReversed` | The goal of the test case is to verify that a reversed range still includes its bottom row. | (= bottom, = left, reversed) |
| T11 | `contains_BelowBottomReversed` | The goal of the test case is to verify that a reversed range still excludes the row below its bottom. | (> bottom, = left, reversed) |
| T12 | `contains_LeftOfLeftReversed` | The goal of the test case is to verify that a reversed range still excludes the column left of its left edge. | (= top, < left, reversed) |
| T13 | `contains_RightColumnReversed` | The goal of the test case is to verify that a reversed range still includes its right column. | (= top, = right, reversed) |
| T14 | `contains_RightOfRightReversed` | The goal of the test case is to verify that a reversed range still excludes the column right of its right edge. | (= top, > right, reversed) |

---

## Suite 8 — CellRangeAddressValueOfTest (ECC)

**File:** `group8-tests/reader/org/dhatim/fastexcel/reader/CellRangeAddressValueOfTest.java` (the only suite in the **reader** module)

### 8.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `public static CellRangeAddress valueOf(String ref)` | It parses a text reference such as `"B2"` or `"A1:C3"` into numbers, and it has three different error outcomes. |

### 8.2 Parameters, return type, return values, exceptional behaviour (7b)

| Item | Description |
|---|---|
| Parameters | `ref (String)` — one cell like `"B2"` or a range like `"A1:C3"`; letters are the column, digits the row, `$` marks an absolute reference |
| Return type | `CellRangeAddress` |
| Return value | the range, read with `getFirstRow()`, `getLastRow()`, `getFirstColumn()`, `getLastColumn()` (all 0-based) |
| Exceptional behaviour | `IllegalArgumentException("Unexpected char: …")` for a character that is not a letter, digit or `$`; `IllegalArgumentException("Invalid cell range…")` when the last cell comes before the first; `NumberFormatException` when the row number is missing |

### 8.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 |
|---|---|---|---|---|---|
| **C1 = colon separator** | **Interface-based** | none | one colon | | |
| **C2 = `$` absolute markers** | **Interface-based** | none | present | | |
| **C3 = what `valueOf` does with the string** | **Functionality-based** | parses, ends in order → returns the range | parses, ends reversed → "Invalid cell range" | unexpected character → "Unexpected char" | missing row number → `NumberFormatException` |

- **Why C1 and C2 are interface-based:** they describe the **shape** of the `ref` string (does it contain `:`? does
  it contain `$`?). You can decide the block by looking at the text alone.
- **Why C3 is functionality-based:** it describes the **outcome of the parsing logic**. `valueOf` first parses both
  ends and only then compares their order.
- **Why C3 is a single characteristic:** we first tried two characteristics ("order of the two ends" and "parsing
  outcome"), but a string that fails to parse never reaches the order check, which forced "n/a" values. Merging them
  gives four blocks that are **disjoint** (each input has exactly one outcome) and **complete** (these are all the
  outcomes).

### 8.4 Combine partitions to define test requirements — ECC (7d)

**ECC:** each block of each characteristic at least once → **max(2, 2, 4) = 4** tests.

| TR | C1 (colon) | C2 (`$`) | C3 (outcome) |
|---|---|---|---|
| TR1 | none | none | parses & in order |
| TR2 | one colon | present | parses & reversed |
| TR3 | none | none | unexpected character |
| TR4 | none | none | missing row number |

**Block check:** C1 none (TR1) · one colon (TR2) ✓ — C2 none (TR1) · present (TR2) ✓ — C3 all four blocks
(TR1–TR4) ✓.

### 8.5 Derive test values and expected values (7e)

- `"B2"`: column B = 1, row 2 → 0-based row 1, so all four getters return 1.
- `"$C$3:A1"`: the first end is `$C$3` (row 2, column 2) and the second end is `A1` (row 0, column 0). The last row
  is before the first row → "Invalid cell range". It uses both a colon and `$` markers, so it covers C1-b2 and C2-b2.
- `"A!1"`: `!` is not a letter, digit or `$` → "Unexpected char: !".
- `"A"`: there are no digits after the column letters, so `Integer.parseUnsignedInt("")` fails → `NumberFormatException`.

| Test | ref | Expected result |
|---|---|---|
| T1 | `"B2"` | firstRow 1, lastRow 1, firstColumn 1, lastColumn 1 |
| T2 | `"$C$3:A1"` | `IllegalArgumentException`, message starts with `"Invalid cell range"` |
| T3 | `"A!1"` | `IllegalArgumentException("Unexpected char: !")` |
| T4 | `"A"` | `NumberFormatException` |

### 8.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `valueOf_SingleCell` | The goal of the test case is to verify that the single cell reference `"B2"` becomes a one-cell range at row 1, column 1. | (none, none, parses & in order) |
| T2 | `valueOf_ReversedAbsoluteRangeThrows` | The goal of the test case is to verify that `$` markers are accepted but a range whose end (A1) comes before its start (C3) is rejected with `IllegalArgumentException`. | (one colon, present, parses & reversed) |
| T3 | `valueOf_UnexpectedCharThrows` | The goal of the test case is to verify that a character such as `!` is rejected with `IllegalArgumentException("Unexpected char: !")`. | (none, none, unexpected character) |
| T4 | `valueOf_MissingRowThrows` | The goal of the test case is to verify that a reference with no row number throws `NumberFormatException`. | (none, none, missing row number) |

---

## Suite 9 — CellAddressFormatTest (PWC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/CellAddressFormatTest.java`

### 9.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `static StringBuilder format(StringBuilder sb, int row, int col)` (package-private) | It turns 0-based numbers into an Excel name such as `"A1"`, appends it to `sb` and returns `sb`. It has two ways of producing the column name (a cache and a calculation) and a hidden 3-letter limit. |

### 9.2 Parameters, return type, return values, exceptional behaviour (7b)

| Item | Description |
|---|---|
| Parameters | `sb (StringBuilder)`, `row (int)` — 0-based, `col (int)` — 0-based |
| Return type | `StringBuilder` (the **same** object that was passed in) |
| Return value | `sb` with the column letters and then `row + 1` appended, e.g. `(0, 0)` → `"A1"` |
| How the column name is made | columns 0–1023 come from a pre-built cache (`CACHED_COLS`); columns ≥ 1024 are calculated |
| Exceptional behaviour | none declared, but: a negative row is not checked (row −1 gives row number 0); `col ≥ 18278` throws `ArrayIndexOutOfBoundsException` because the internal buffer holds only 3 letters; a negative `col` also throws (we exclude negative columns from the domain, C2 covers `col ≥ 0`) |

### 9.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 | b4 |
|---|---|---|---|---|---|
| **C1 = value of `row`** | **Interface-based** | negative (−1) | 0 | `MAX_ROWS − 1` (1,048,575) | |
| **C2 = how the column name is produced** | **Functionality-based** | cached, 1 letter (0) | cached, last cached column (1023) | calculated, first calculated column (1024) | overflow, needs 4 letters (18278) |
| **C3 = state of `sb`** | **Interface-based** | empty | already has text (`"X"`) | | |

- **Why C1 is interface-based:** it looks only at the value of `row` compared with Excel's valid rows
  (0 … 1,048,575): below the range, the lower edge, the upper edge.
- **Why C3 is interface-based:** it looks only at the content of the `sb` parameter (empty or not).
- **Why C2 is functionality-based:** the blocks come from the **implementation**: the cache size 1024, the switch to
  calculation at 1024, and the 3-letter buffer that overflows at column 18278 (the first column with 4 letters,
  `"AAAA"`).

### 9.4 Combine partitions to define test requirements — PWC (7d)

**PWC:** every pair of blocks from any two characteristics must appear at least once. The two largest
characteristics have 3 and 4 blocks, so at least **3 × 4 = 12** tests are needed (All Combinations would need 24).
We listed all 12 (C1, C2) pairs and then gave C3 the values empty / has text alternately so that all C1×C3 and
C2×C3 pairs are also covered.

| TR | C1 (row) | C2 (col) | C3 (sb) |
|---|---|---|---|
| TR1 | −1 | 0 | empty |
| TR2 | −1 | 1023 | has text |
| TR3 | −1 | 1024 | empty |
| TR4 | −1 | 18278 | has text |
| TR5 | 0 | 0 | has text |
| TR6 | 0 | 1023 | empty |
| TR7 | 0 | 1024 | has text |
| TR8 | 0 | 18278 | empty |
| TR9 | 1048575 | 0 | empty |
| TR10 | 1048575 | 1023 | has text |
| TR11 | 1048575 | 1024 | empty |
| TR12 | 1048575 | 18278 | has text |

**Pair check:** C1×C2 — all 12 ✓ · C1×C3 — all 6 ✓ · C2×C3 — all 8 ✓

### 9.5 Derive test values and expected values (7e)

Column names worked out by hand (Excel numbers columns from 1, so column index `c` is Excel column `c + 1`):
0 → `A`; 1023 → Excel column 1024 = 1·26² + 13·26 + 10 → `AMJ`; 1024 → `AMK`; 18278 → Excel column 18279, which is
one past `ZZZ` (18278), so it would need 4 letters → overflow. Row −1 gives `0`, row 0 gives `1`, row 1,048,575
gives `1048576`.

| Test | sb before | row | col | Expected result (`sb.toString()`) |
|---|---|---|---|---|
| T1 | `""` | −1 | 0 | `"A0"` |
| T2 | `"X"` | −1 | 1023 | `"XAMJ0"` |
| T3 | `""` | −1 | 1024 | `"AMK0"` |
| T4 | `"X"` | −1 | 18278 | `ArrayIndexOutOfBoundsException` |
| T5 | `"X"` | 0 | 0 | `"XA1"` |
| T6 | `""` | 0 | 1023 | `"AMJ1"` |
| T7 | `"X"` | 0 | 1024 | `"XAMK1"` |
| T8 | `""` | 0 | 18278 | `ArrayIndexOutOfBoundsException` |
| T9 | `""` | 1048575 | 0 | `"A1048576"` |
| T10 | `"X"` | 1048575 | 1023 | `"XAMJ1048576"` |
| T11 | `""` | 1048575 | 1024 | `"AMK1048576"` |
| T12 | `"X"` | 1048575 | 18278 | `ArrayIndexOutOfBoundsException` |

For every non-exception test, the JUnit code also checks with `assertSame` that the returned object is the same
`StringBuilder` that was passed in.

### 9.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2, C3) |
|---|---|---|---|
| T1 | `format_NegRowFirstColEmpty` | The goal of the test case is to verify (and document) that a negative row is not checked and produces the invalid address `"A0"`. | (−1, 0, empty) |
| T2 | `format_NegRowLastCachedColAppends` | The goal of the test case is to verify that the text is appended after existing content, even with a negative row. | (−1, 1023, has text) |
| T3 | `format_NegRowFirstCalculatedCol` | The goal of the test case is to verify that the calculated column path also accepts a negative row without checking it. | (−1, 1024, empty) |
| T4 | `format_NegRowOverflowColThrows` | The goal of the test case is to verify that column 18278 throws `ArrayIndexOutOfBoundsException` when `sb` already has text. | (−1, 18278, has text) |
| T5 | `format_FirstRowFirstColAppends` | The goal of the test case is to verify that (0, 0) appends `"A1"` after existing text. | (0, 0, has text) |
| T6 | `format_FirstRowLastCachedCol` | The goal of the test case is to verify that the last cached column (1023) is `"AMJ"`. | (0, 1023, empty) |
| T7 | `format_FirstRowFirstCalculatedColAppends` | The goal of the test case is to verify that the first calculated column (1024) is `"AMK"`, so the cache and the calculation agree at the boundary. | (0, 1024, has text) |
| T8 | `format_FirstRowOverflowColThrows` | The goal of the test case is to verify (and document) that a column needing 4 letters throws `ArrayIndexOutOfBoundsException` instead of a clear error. | (0, 18278, empty) |
| T9 | `format_LastRowFirstCol` | The goal of the test case is to verify that Excel's last row is written as `1048576`. | (1048575, 0, empty) |
| T10 | `format_LastRowLastCachedColAppends` | The goal of the test case is to verify the last row with the last cached column, appended after existing text. | (1048575, 1023, has text) |
| T11 | `format_LastRowFirstCalculatedCol` | The goal of the test case is to verify the last row with the first calculated column. | (1048575, 1024, empty) |
| T12 | `format_LastRowOverflowColThrows` | The goal of the test case is to verify that the overflow column throws `ArrayIndexOutOfBoundsException` on the last row as well. | (1048575, 18278, has text) |

---

## Suite 10 — StringCacheTest (ACoC)

**File:** `group8-tests/writer/org/dhatim/fastexcel/StringCacheTest.java`

`StringCache` is the "shared strings table" of an `.xlsx` file: each distinct text is stored once and cells refer
to it by index.

### 10.1 Identify testable functions (7a)

| Function | Why it is testable |
|---|---|
| `CachedString cacheString(String s)` (package-private) | One `String` input, an object result with an index, and a clear rule for new vs. repeated strings. |

### 10.2 Parameters, return type, return values, exceptional behaviour (7b)

**Fixture:** a new, empty `StringCache` in `@BeforeEach`. To observe the counters, the test writes the cache as XML
with `write(new Writer(ByteArrayOutputStream))` and reads the text.

| Item | Description |
|---|---|
| Parameters | `s (String)` |
| Return type | `CachedString` (read with `getIndex()` and `getString()`) |
| Return value | the entry for `s`. A new string gets the next index (0, 1, 2, …); a string that is already cached returns the **same** entry. The cache counts every call (`count`) and every distinct string (`uniqueCount`); both appear in the XML from `write`, and `write` escapes XML characters. |
| Exceptional behaviour | `NullPointerException` when `s` is `null` (excluded from our domain — it is a trivial precondition) |

### 10.3 Model the input domain (7c)

| Characteristic | Type | b1 | b2 | b3 |
|---|---|---|---|---|
| **C1 = content of `s`** | **Interface-based** | empty `""` | ordinary text `"hello"` | XML special characters `"<tag>&"` |
| **C2 = what the cache already holds** | **Functionality-based** | nothing | a different string (`"a"`) | the same string |

- **Why C1 is interface-based:** it only looks at the content of the parameter `s`: empty, plain text, or text with
  characters that are special in XML.
- **Why C2 is functionality-based:** the result (which index is given, and whether a new entry is made) depends on
  the **state** of the cache and on its duplicate-detection behaviour.

### 10.4 Combine partitions to define test requirements — ACoC (7d)

**ACoC:** every combination of blocks: **3 × 3 = 9** tests. The model is small, and every content type really should
be tested with every cache state (for example, is an empty string also de-duplicated? are XML characters stored
raw but escaped on output?).

| TR | C1 (content) | C2 (cache holds) |
|---|---|---|
| TR1 | empty | nothing |
| TR2 | empty | different string |
| TR3 | empty | same string |
| TR4 | ordinary | nothing |
| TR5 | ordinary | different string |
| TR6 | ordinary | same string |
| TR7 | XML special | nothing |
| TR8 | XML special | different string |
| TR9 | XML special | same string |

### 10.5 Derive test values and expected values (7e)

"Nothing" means no setup call; "different string" means `cacheString("a")` first; "same string" means calling
`cacheString(s)` twice.

| Test | Setup | Call | Expected result |
|---|---|---|---|
| T1 | — | `cacheString("")` | index 0, `getString()` is `""` |
| T2 | `cacheString("a")` | `cacheString("")` | index 1 |
| T3 | `cacheString("")` | `cacheString("")` | index 0, same object; XML has `count="2" uniqueCount="1"` |
| T4 | — | `cacheString("hello")` | index 0, `getString()` is `"hello"` |
| T5 | `cacheString("a")` | `cacheString("hello")` | index 1 |
| T6 | `cacheString("hello")` | `cacheString("hello")` | index 0, same object; XML has `count="2" uniqueCount="1"` |
| T7 | — | `cacheString("<tag>&")` | index 0; `getString()` is `"<tag>&"` (stored raw); XML contains `&lt;tag&gt;&amp;` |
| T8 | `cacheString("a")` | `cacheString("<tag>&")` | index 1 |
| T9 | `cacheString("<tag>&")` | `cacheString("<tag>&")` | index 0, same object; XML has `count="2" uniqueCount="1"` |

### 10.6 Test case descriptions (6)

| Test | Test case name | Goal | Characteristics (C1, C2) |
|---|---|---|---|
| T1 | `cacheString_EmptyOnEmptyCache` | The goal of the test case is to verify that an empty string is accepted, gets index 0 and is returned unchanged. | (empty, nothing) |
| T2 | `cacheString_EmptyAfterOtherString` | The goal of the test case is to verify that an empty string added after another string gets the next index, 1. | (empty, different) |
| T3 | `cacheString_EmptyRepeated` | The goal of the test case is to verify that caching `""` twice returns the same entry, and that the XML counts 2 calls but only 1 unique string. | (empty, same) |
| T4 | `cacheString_TextOnEmptyCache` | The goal of the test case is to verify that ordinary text gets index 0 and is returned unchanged. | (ordinary, nothing) |
| T5 | `cacheString_TextAfterOtherString` | The goal of the test case is to verify that ordinary text added after another string gets index 1. | (ordinary, different) |
| T6 | `cacheString_TextRepeated` | The goal of the test case is to verify that repeating the same text returns the same entry instead of adding a new one. | (ordinary, same) |
| T7 | `cacheString_XmlCharsOnEmptyCache` | The goal of the test case is to verify that `"<tag>&"` is stored as-is and escaped as `&lt;tag&gt;&amp;` only when written to XML. | (XML special, nothing) |
| T8 | `cacheString_XmlCharsAfterOtherString` | The goal of the test case is to verify that a string with XML characters added after another string gets index 1. | (XML special, different) |
| T9 | `cacheString_XmlCharsRepeated` | The goal of the test case is to verify that repeating a string with XML characters returns the same entry, with `count="2"` and `uniqueCount="1"`. | (XML special, same) |

---

## Defects and surprising behaviour found

The tests pass because they assert what the code **actually** does. The following behaviours are documented by
specific test cases and are worth reporting to the fastexcel maintainers:

| # | Behaviour | Shown by |
|---|---|---|
| 1 | `BitMatrix.flip` does no bounds checking: `x = -1` silently flips bit (31, y), and `x == width` flips the first bit of the **next row**. | Suite 3 T4, T5 |
| 2 | `DynamicByteArray.increase` does not check for a negative index — it throws a raw `ArrayIndexOutOfBoundsException` instead of the `IllegalArgumentException` it uses for too-large indexes. | Suite 5 T4 |
| 3 | `DynamicByteArray.get` does not check `MAX_LENGTH`: `get(100)` returns 0 while `set(100, …)` throws. | Suite 6 T6 |
| 4 | `CellAddress.format` accepts a negative row and produces `"A0"`, which is not a valid Excel reference. | Suite 9 T1–T3 |
| 5 | `CellAddress` uses a fixed 3-letter buffer, so any column ≥ 18278 throws `ArrayIndexOutOfBoundsException` instead of a meaningful error. | Suite 9 T4, T8, T12 |
| 6 | `BitMatrix.setRegion(left, top, width, height)` and `DynamicBitMatrix.setRegion(top, left, bottom, right)` take their parameters in different orders, which is easy to misuse. | Suites 2 and 4 (fixtures) |
