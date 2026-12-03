package com.campusoverflow.reputation.application;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

import com.campusoverflow.reputation.domain.LedgerRepository;
import com.campusoverflow.reputation.domain.ReputationAccount;
import com.campusoverflow.reputation.domain.ReputationAccountRepository;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ReconciliationServiceTest {

    @Mock
    ReputationAccountRepository accounts;
    @Mock
    LedgerRepository ledger;

    private ReconciliationService service;

    @BeforeEach
    void setUp() {
        service = new ReconciliationService(accounts, ledger);
    }

    @Test
    void reportsAccountsThatDivergeFromLedgerSum() {
        when(accounts.findAll()).thenReturn(List.of(
                ReputationAccount.reconstitute(1L, 100, 0, 0, 1),
                ReputationAccount.reconstitute(2L, 50, 0, 0, 1),
                ReputationAccount.reconstitute(3L, 7, 0, 0, 1)));
        when(ledger.sumByUser()).thenReturn(Map.of(1L, 100L, 3L, 9L));

        List<ReconciliationService.Mismatch> mismatches = service.reconcile();

        assertThat(mismatches).hasSize(2);
        assertThat(mismatches.get(0).userId()).isEqualTo(2L);
        assertThat(mismatches.get(0).accountReputation()).isEqualTo(50);
        assertThat(mismatches.get(0).ledgerSum()).isZero();
        assertThat(mismatches.get(1).userId()).isEqualTo(3L);
        assertThat(mismatches.get(1).ledgerSum()).isEqualTo(9L);
    }

    @Test
    void balancedBookHasNoMismatch() {
        when(accounts.findAll()).thenReturn(List.of(ReputationAccount.reconstitute(5L, 12, 0, 0, 2)));
        when(ledger.sumByUser()).thenReturn(Map.of(5L, 12L));

        assertThat(service.reconcile()).isEmpty();
    }
}
