package dev.sanguine.ascension.core;

import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

final class IntentGateTest {

    @Test
    void admitsFirstValidTickIncludingZeroAndSubsequentIncreasingTicks() {
        IntentGate gate = new IntentGate();
        UUID player = UUID.randomUUID();

        assertTrue(gate.admit(player, 0L));
        assertFalse(gate.admit(player, 0L));
        assertTrue(gate.admit(player, 1L));
        assertTrue(gate.admit(player, 250L));
        assertTrue(gate.admit(player, Long.MAX_VALUE));
        assertFalse(gate.admit(player, Long.MAX_VALUE));
    }

    @Test
    void deniesNullSenderAndNegativeTicksWithoutCorruptingState() {
        IntentGate gate = new IntentGate();
        UUID player = UUID.randomUUID();

        assertFalse(gate.admit(null, 0L));
        assertFalse(gate.admit(null, 10L));
        assertFalse(gate.admit(null, -1L));

        assertFalse(gate.admit(player, -1L));
        assertFalse(gate.admit(player, -100L));
        assertFalse(gate.admit(player, Long.MIN_VALUE));

        // Prior negative ticks must not record state or block tick 0
        assertTrue(gate.admit(player, 0L));

        // Invalid calls after valid state must not alter recorded tick
        assertFalse(gate.admit(null, 1L));
        assertFalse(gate.admit(player, -5L));
        assertFalse(gate.admit(player, 0L));
        assertTrue(gate.admit(player, 1L));
    }

    @Test
    void deniesDuplicateAndBackwardsTicksThenAllowsNextHigherTick() {
        IntentGate gate = new IntentGate();
        UUID player = UUID.randomUUID();

        assertTrue(gate.admit(player, 50L));
        assertFalse(gate.admit(player, 50L));
        assertFalse(gate.admit(player, 49L));
        assertFalse(gate.admit(player, 1L));
        assertFalse(gate.admit(player, 0L));
        assertFalse(gate.admit(player, -1L));

        assertTrue(gate.admit(player, 51L));
        assertFalse(gate.admit(player, 51L));
    }

    @Test
    void rateGuardAppliesBeforeFeaturePolicyAcrossBothIntentKinds() {
        IntentGate gate = new IntentGate();
        ServerPolicy policy = ServerPolicy.disabled();
        UUID player = UUID.randomUUID();

        // First intent on tick 10 consumes the per-tick gate even though Stage 01 policy denies execution
        Intent first = Intent.decode(Intent.AURA.wire());
        assertTrue(gate.admit(player, 10L));
        assertFalse(policy.allows(first));

        // Second intent of the other kind on the same tick is denied by the rate guard before policy check
        Intent second = Intent.decode(Intent.THROW.wire());
        assertFalse(gate.admit(player, 10L));
        assertFalse(policy.allows(second));

        // Next tick permits a fresh intent again
        assertTrue(gate.admit(player, 11L));
        assertFalse(policy.allows(second));
    }

    @Test
    void isolatesStatePerPlayer() {
        IntentGate gate = new IntentGate();
        UUID alice = UUID.randomUUID();
        UUID bob = UUID.randomUUID();

        assertTrue(gate.admit(alice, 20L));
        assertFalse(gate.admit(alice, 20L));

        assertTrue(gate.admit(bob, 20L));
        assertFalse(gate.admit(bob, 20L));
        assertTrue(gate.admit(bob, 21L));

        // Alice's state is unaffected by Bob advancing to tick 21
        assertFalse(gate.admit(alice, 19L));
        assertFalse(gate.admit(alice, 20L));
        assertTrue(gate.admit(alice, 21L));

        // Logging out Alice does not affect Bob
        gate.logout(alice);
        assertFalse(gate.admit(bob, 21L));
        assertTrue(gate.admit(bob, 22L));
    }

    @Test
    void logoutRemovesSenderStateForRejoinAndHandlesNullOrUnknownSafely() {
        IntentGate gate = new IntentGate();
        UUID player = UUID.randomUUID();
        UUID unknown = UUID.randomUUID();

        assertDoesNotThrow(() -> gate.logout(null));
        assertDoesNotThrow(() -> gate.logout(unknown));

        assertTrue(gate.admit(player, 100L));
        assertFalse(gate.admit(player, 100L));

        gate.logout(player);
        assertDoesNotThrow(() -> gate.logout(player));

        // After logout/rejoin, sender starts with clean state (no stale tick blocking)
        assertTrue(gate.admit(player, 100L));
        assertFalse(gate.admit(player, 100L));

        gate.logout(player);
        assertTrue(gate.admit(player, 0L));
    }

    @Test
    void clearResetsAllPlayersState() {
        IntentGate gate = new IntentGate();
        UUID alice = UUID.randomUUID();
        UUID bob = UUID.randomUUID();

        assertDoesNotThrow(gate::clear);

        assertTrue(gate.admit(alice, 100L));
        assertTrue(gate.admit(bob, 200L));
        assertFalse(gate.admit(alice, 100L));
        assertFalse(gate.admit(bob, 200L));

        gate.clear();

        assertTrue(gate.admit(alice, 0L));
        assertTrue(gate.admit(bob, 0L));
        assertFalse(gate.admit(alice, 0L));
        assertFalse(gate.admit(bob, 0L));
    }

    @Test
    void singlePlayerBurstFlooding15kAttemptsAdmitsOnlyFirstPerTick() {
        IntentGate gate = new IntentGate();
        UUID flooder = UUID.randomUUID();
        final int attempts = 15_000;

        int admitted = 0;
        for (int i = 0; i < attempts; i++) {
            if (gate.admit(flooder, 42L)) {
                admitted++;
            }
        }

        assertEquals(1, admitted, "Only the first attempt in a same-tick burst may be admitted");
        assertTrue(gate.admit(flooder, 43L), "Gate must remain functional on the next tick after burst");
    }

    @Test
    void multiPlayerBurstFlooding12kAttemptsIsolatesAndCleansUpOnLogout() {
        IntentGate gate = new IntentGate();
        final int playerCount = 200;
        final int attemptsPerPlayer = 60; // 12,000 total attempts
        List<UUID> players = new ArrayList<>(playerCount);
        for (int p = 0; p < playerCount; p++) {
            players.add(UUID.randomUUID());
        }

        int admitted = 0;
        for (int attempt = 0; attempt < attemptsPerPlayer; attempt++) {
            for (UUID player : players) {
                if (gate.admit(player, 500L)) {
                    admitted++;
                }
            }
        }
        assertEquals(playerCount, admitted, "Exactly one intent per player should be admitted on tick 500");

        // Logout all players and verify no stale entries remain
        for (UUID player : players) {
            gate.logout(player);
        }

        int admittedAfterRejoin = 0;
        for (UUID player : players) {
            if (gate.admit(player, 0L)) {
                admittedAfterRejoin++;
            }
        }
        assertEquals(playerCount, admittedAfterRejoin, "All players should be clean after logout");
    }

    @Test
    void interleavedValidMalformedAndBackwardsFlood12kAttemptsMaintainsExactCount() {
        IntentGate gate = new IntentGate();
        UUID player = UUID.randomUUID();

        int admitted = 0;
        int expectedAdmitted = 0;
        long tick = 0L;

        // 2,000 rounds x 6 attempts = 12,000 attempts
        for (int round = 0; round < 2_000; round++) {
            tick++;
            if (gate.admit(player, tick)) {
                admitted++;
            }
            expectedAdmitted++;

            // Duplicate
            if (gate.admit(player, tick)) {
                admitted++;
            }
            // Backwards
            if (gate.admit(player, tick - 1L)) {
                admitted++;
            }
            // Negative
            if (gate.admit(player, -tick)) {
                admitted++;
            }
            // Null sender
            if (gate.admit(null, tick + 1L)) {
                admitted++;
            }
            // Zero backwards after tick >= 1
            if (gate.admit(player, 0L)) {
                admitted++;
            }
        }

        assertEquals(expectedAdmitted, admitted);
    }
}
