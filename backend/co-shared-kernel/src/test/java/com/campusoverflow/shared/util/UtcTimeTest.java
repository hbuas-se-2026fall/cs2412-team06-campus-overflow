package com.campusoverflow.shared.util;

import static org.assertj.core.api.Assertions.assertThat;

import com.campusoverflow.shared.event.EventIds;
import java.time.Instant;
import java.time.LocalDateTime;
import org.junit.jupiter.api.Test;

class UtcTimeTest {

    @Test
    void convertsInstantToUtcWallClock() {
        LocalDateTime value = UtcTime.toDb(Instant.parse("2026-10-08T00:30:00Z"));
        assertThat(value).isEqualTo(LocalDateTime.of(2026, 10, 8, 0, 30));
        assertThat(UtcTime.toDb(null)).isNull();
    }

    @Test
    void convertsUtcWallClockBackToInstant() {
        assertThat(UtcTime.fromDb(LocalDateTime.of(2026, 10, 8, 0, 30)))
                .isEqualTo(Instant.parse("2026-10-08T00:30:00Z"));
        assertThat(UtcTime.fromDb(null)).isNull();
    }

    @Test
    void eventIdsAreUniqueUuids() {
        String first = EventIds.next();
        String second = EventIds.next();
        assertThat(first).isNotEqualTo(second);
        assertThat(first).hasSize(36).contains("-");
    }
}
