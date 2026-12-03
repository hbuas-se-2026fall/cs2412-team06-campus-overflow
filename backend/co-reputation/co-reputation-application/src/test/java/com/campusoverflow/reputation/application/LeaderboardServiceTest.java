package com.campusoverflow.reputation.application;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.campusoverflow.identity.api.IdentityApi;
import com.campusoverflow.identity.api.UserSummary;
import com.campusoverflow.reputation.api.event.ReputationChangedEvent;
import com.campusoverflow.reputation.domain.ReputationAccount;
import com.campusoverflow.reputation.domain.ReputationAccountRepository;
import com.campusoverflow.shared.event.ProcessedEventStore;
import com.campusoverflow.shared.security.Role;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class LeaderboardServiceTest {

    private static final Instant NOW = Instant.parse("2026-10-08T02:00:00Z");

    @Mock
    LeaderboardStore store;
    @Mock
    ReputationAccountRepository accounts;
    @Mock
    IdentityApi identity;
    @Mock
    ProcessedEventStore processed;

    private LeaderboardService service;

    @BeforeEach
    void setUp() {
        service = new LeaderboardService(store, accounts, identity, processed, Clock.fixed(NOW, ZoneOffset.UTC));
    }

    @Test
    void reputationChangeIncrementsPeriodBuckets() {
        service.on(new ReputationChangedEvent("evt-1", NOW, 7L, 5, 120, "ANSWER_VOTE"));
        verify(store).increment(7L, 5, NOW);
    }

    @Test
    void allPeriodReadsAccountsTableAndRanksFromOne() {
        when(accounts.topByReputation(2)).thenReturn(List.of(
                ReputationAccount.reconstitute(11L, 300, 10, 0, 1),
                ReputationAccount.reconstitute(12L, 200, 5, 0, 1)));
        when(identity.findUsers(any())).thenReturn(Map.of(
                11L, new UserSummary(11L, "甲", Role.STUDENT, true, "计科"),
                12L, new UserSummary(12L, "乙", Role.STUDENT, false, "计科")));

        List<LeaderboardEntryView> top = service.top(LeaderboardPeriod.ALL, 2);

        assertThat(top).hasSize(2);
        assertThat(top.get(0).rank()).isEqualTo(1);
        assertThat(top.get(0).userId()).isEqualTo(11L);
        assertThat(top.get(0).displayName()).isEqualTo("甲");
        assertThat(top.get(0).verified()).isTrue();
        assertThat(top.get(0).score()).isEqualTo(300);
        assertThat(top.get(1).rank()).isEqualTo(2);
        assertThat(top.get(1).verified()).isFalse();
    }

    @Test
    void periodBoardReadsStoreAndToleratesMissingProfile() {
        when(store.top(eq(LeaderboardPeriod.WEEK), eq(NOW), eq(10)))
                .thenReturn(List.of(new LeaderboardStore.Entry(21L, 40)));
        when(identity.findUsers(any())).thenReturn(Map.of());

        List<LeaderboardEntryView> top = service.top(LeaderboardPeriod.WEEK, 10);

        assertThat(top).hasSize(1);
        assertThat(top.get(0).rank()).isEqualTo(1);
        assertThat(top.get(0).displayName()).isEqualTo("?");
        assertThat(top.get(0).verified()).isFalse();
        assertThat(top.get(0).score()).isEqualTo(40);
    }

    @Test
    void periodsAreDeclared() {
        assertThat(LeaderboardPeriod.values())
                .containsExactly(LeaderboardPeriod.WEEK, LeaderboardPeriod.MONTH,
                        LeaderboardPeriod.TERM, LeaderboardPeriod.ALL);
    }
}
