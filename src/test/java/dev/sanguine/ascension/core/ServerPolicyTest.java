package dev.sanguine.ascension.core;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

final class ServerPolicyTest {

    @Test
    void disabledFactoryReturnsFailClosedPolicy() {
        ServerPolicy policy = ServerPolicy.disabled();
        assertNotNull(policy);
        assertTrue(ServerPolicy.class.isRecord(), "ServerPolicy must be a record");
        assertFalse(policy.aura());
        assertFalse(policy.caneThrow());
        assertEquals(new ServerPolicy(false, false), policy);
    }

    @Test
    void disabledPolicyDeniesEveryIntentWithoutMutation() {
        ServerPolicy policy = ServerPolicy.disabled();
        int initialHash = policy.hashCode();

        for (int i = 0; i < 10; i++) {
            for (Intent intent : Intent.values()) {
                assertFalse(policy.allows(intent),
                    () -> "Stage 01 must fail closed for intent " + intent);
            }
        }

        assertFalse(policy.aura());
        assertFalse(policy.caneThrow());
        assertEquals(initialHash, policy.hashCode());
        assertEquals(ServerPolicy.disabled(), policy);
    }

    @Test
    void nullIntentNeverAllowed() {
        ServerPolicy policy = ServerPolicy.disabled();
        try {
            assertFalse(policy.allows(null), "Null intent must never be allowed");
        } catch (NullPointerException | IllegalArgumentException expected) {
            // Failing closed by rejecting null intent is also acceptable
        }
    }

    @Test
    void allUnsupportedTrueConfigsAreRejected() {
        assertThrows(IllegalArgumentException.class, () -> new ServerPolicy(true, false),
            "aura=true must be rejected in Stage 01");
        assertThrows(IllegalArgumentException.class, () -> new ServerPolicy(false, true),
            "caneThrow=true must be rejected in Stage 01");
        assertThrows(IllegalArgumentException.class, () -> new ServerPolicy(true, true),
            "aura=true, caneThrow=true must be rejected in Stage 01");
    }

    @Test
    void explicitAllFalseConstructorSucceedsAndFailsClosed() {
        ServerPolicy policy = new ServerPolicy(false, false);
        assertFalse(policy.aura());
        assertFalse(policy.caneThrow());
        assertFalse(policy.allows(Intent.AURA));
        assertFalse(policy.allows(Intent.THROW));
    }
}
