package com.campusoverflow.reputation.application;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

import com.campusoverflow.reputation.api.ReputationSummary;
import com.campusoverflow.reputation.domain.ReputationAccount;
import com.campusoverflow.reputation.domain.ReputationAccountRepository;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ReputationApiImplTest {

    @Mock
    ReputationAccountRepository accounts;

    private ReputationApiImpl api;

    @BeforeEach
    void setUp() {
        api = new ReputationApiImpl(accounts);
    }

    @Test
    void summaryFallsBackToZeroWhenAccountMissing() {
        when(accounts.findByUserId(7L)).thenReturn(Optional.of(ReputationAccount.reconstitute(7L, 88, 0, 0, 1)));
        when(accounts.findByUserId(8L)).thenReturn(Optional.empty());

        assertThat(api.summary(7L)).isEqualTo(new ReputationSummary(7L, 88));
        assertThat(api.summary(8L)).isEqualTo(new ReputationSummary(8L, 0));
    }

    @Test
    void batchReputationsSkipsUnknownUsers() {
        when(accounts.findAllByUserId(List.of(1L, 2L, 3L))).thenReturn(List.of(
                ReputationAccount.reconstitute(1L, 10, 0, 0, 1),
                ReputationAccount.reconstitute(3L, 30, 0, 0, 1)));

        Map<Long, Integer> reputations = api.reputations(List.of(1L, 2L, 3L));

        assertThat(reputations).containsExactlyInAnyOrderEntriesOf(Map.of(1L, 10, 3L, 30));
        assertThat(reputations).doesNotContainKey(2L);
    }
}
