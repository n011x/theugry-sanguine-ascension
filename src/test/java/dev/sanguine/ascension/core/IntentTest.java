package dev.sanguine.ascension.core;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

final class IntentTest {

    @Test
    void enumConstantsHaveExpectedWireValues() {
        assertEquals(2, Intent.values().length);
        assertEquals(0, Intent.AURA.wire());
        assertEquals(1, Intent.THROW.wire());
    }

    @Test
    void decodeKnownWireValues() {
        assertEquals(Intent.AURA, Intent.decode(0));
        assertEquals(Intent.THROW, Intent.decode(1));
    }

    @Test
    void roundTripAllIntents() {
        for (Intent intent : Intent.values()) {
            assertEquals(intent, Intent.decode(intent.wire()),
                () -> "Round trip failed for " + intent);
        }
    }

    @Test
    void exhaustiveSignedByteSpaceRejectsAllMalformedValues() {
        for (int wire = Byte.MIN_VALUE; wire <= Byte.MAX_VALUE; wire++) {
            final int candidate = wire;
            if (candidate == 0) {
                assertEquals(Intent.AURA, Intent.decode(candidate));
            } else if (candidate == 1) {
                assertEquals(Intent.THROW, Intent.decode(candidate));
            } else {
                assertThrows(IllegalArgumentException.class, () -> Intent.decode(candidate),
                    () -> "Expected IllegalArgumentException for signed byte wire value " + candidate);
            }
        }
    }

    @Test
    void exhaustiveUnsignedByteSpaceRejectsAllMalformedValues() {
        for (int wire = 0; wire <= 0xFF; wire++) {
            final int candidate = wire;
            if (candidate == 0) {
                assertEquals(Intent.AURA, Intent.decode(candidate));
            } else if (candidate == 1) {
                assertEquals(Intent.THROW, Intent.decode(candidate));
            } else {
                assertThrows(IllegalArgumentException.class, () -> Intent.decode(candidate),
                    () -> "Expected IllegalArgumentException for unsigned byte wire value " + candidate);
            }
        }
    }

    @Test
    void outOfByteRangeIntWireValuesThrowIllegalArgumentException() {
        int[] malformed = {
            Integer.MIN_VALUE,
            -65536,
            -256,
            -129,
            -2,
            -1,
            2,
            128,
            255,
            256,
            65535,
            Integer.MAX_VALUE
        };
        for (int wire : malformed) {
            assertThrows(IllegalArgumentException.class, () -> Intent.decode(wire),
                () -> "Expected IllegalArgumentException for wire value " + wire);
        }
    }
}
