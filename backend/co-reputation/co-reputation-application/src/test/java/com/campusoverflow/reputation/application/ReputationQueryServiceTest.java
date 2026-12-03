package com.campusoverflow.reputation.application;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

import com.campusoverflow.identity.api.IdentityApi;
import com.campusoverflow.identity.api.UserSummary;
import com.campusoverflow.reputation.domain.BadgeAward;
import com.campusoverflow.reputation.domain.BadgeRepository;
import com.campusoverflow.reputation.domain.BadgeType;
import com.campusoverflow.reputation.domain.LedgerEntry;
import com.campusoverflow.reputation.domain.LedgerRepository;
import com.campusoverflow.reputation.domain.ReputationAccount;
import com.campusoverflow.reputation.domain.ReputationAccountRepository;
import com.campusoverflow.reputation.domain.ReputationReason;
import com.campusoverflow.shared.domain.ForbiddenException;
import com.campusoverflow.shared.domain.NotFoundException;
import com.campusoverflow.shared.page.PageRequest;
import com.campusoverflow.shared.page.PageResult;
import com.campusoverflow.shared.security.Actor;
import com.campusoverflow.shared.security.Role;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ReputationQueryServiceTest {

    private static final Instant NOW = Instant.parse("2026-10-08T02:00:00Z");
    private static final Actor SELF = new Actor(7L, "本人", Role.STUDENT);
    private static final Actor OTHER = new Actor(8L, "同学", Role.STUDENT);
    private static final Actor ADMIN = new Actor(9L, "管理员", Role.ADMIN);

    @Mock
    ReputationAccountRepository accounts;
    @Mock
    LedgerRepository ledger;
    @Mock
    BadgeRepository badges;
    @Mock
    IdentityApi identity;

    private ReputationQueryService service;

    @BeforeEach
    void setUp() {
        service = new ReputationQueryService(accounts, ledger, badges, identity);
    }

    @Test
    void ownerSeesPointBalances() {
        when(accounts.findByUserId(7L)).thenReturn(Optional.of(ReputationAccount.reconstitute(7L, 120, 30, 10, 2)));
        when(identity.findUser(7L)).thenReturn(Optional.of(new UserSummary(7L, "本人", Role.STUDENT, true, "计科")));
        when(badges.findByUser(7L)).thenReturn(List.of(new BadgeAward(7L, BadgeType.FIRST_ANSWER, NOW)));

        ReputationProfileView view = service.profile(7L, SELF);

        assertThat(view.userId()).isEqualTo(7L);
        assertThat(view.displayName()).isEqualTo("本人");
        assertThat(view.reputation()).isEqualTo(120);
        assertThat(view.availablePoints()).isEqualTo(30);
        assertThat(view.frozenPoints()).isEqualTo(10);
        assertThat(view.badges()).hasSize(1);
        assertThat(view.badges().get(0).code()).isEqualTo("FIRST_ANSWER");
        assertThat(view.badges().get(0).name()).isEqualTo("初来乍到");
        assertThat(view.badges().get(0).awardedAt()).isEqualTo(NOW);
    }

    @Test
    void visitorSeesReputationWithoutPoints() {
        when(accounts.findByUserId(7L)).thenReturn(Optional.of(ReputationAccount.reconstitute(7L, 120, 30, 10, 2)));
        when(identity.findUser(7L)).thenReturn(Optional.of(new UserSummary(7L, "本人", Role.STUDENT, true, "计科")));
        when(badges.findByUser(7L)).thenReturn(List.of());

        ReputationProfileView asOther = service.profile(7L, OTHER);
        assertThat(asOther.availablePoints()).isNull();
        assertThat(asOther.frozenPoints()).isNull();
        assertThat(asOther.badges()).isEmpty();

        ReputationProfileView anonymous = service.profile(7L, null);
        assertThat(anonymous.availablePoints()).isNull();
    }

    @Test
    void adminAlsoSeesPoints() {
        when(accounts.findByUserId(7L)).thenReturn(Optional.of(ReputationAccount.reconstitute(7L, 120, 30, 10, 2)));
        when(identity.findUser(7L)).thenReturn(Optional.of(new UserSummary(7L, "本人", Role.STUDENT, true, "计科")));
        when(badges.findByUser(7L)).thenReturn(List.of());

        assertThat(service.profile(7L, ADMIN).availablePoints()).isEqualTo(30);
    }

    @Test
    void missingAccountOrUserIsNotFound() {
        when(accounts.findByUserId(7L)).thenReturn(Optional.empty());
        assertThatThrownBy(() -> service.profile(7L, SELF))
                .isInstanceOf(NotFoundException.class)
                .hasMessageContaining("没有声誉账户");

        when(accounts.findByUserId(8L)).thenReturn(Optional.of(ReputationAccount.open(8L, 0)));
        when(identity.findUser(8L)).thenReturn(Optional.empty());
        assertThatThrownBy(() -> service.profile(8L, SELF))
                .isInstanceOf(NotFoundException.class)
                .hasMessageContaining("不存在");
    }

    @Test
    void ledgerIsPrivateToOwnerAndAdmin() {
        assertThatThrownBy(() -> service.ledger(7L, OTHER, new PageRequest(1, 10)))
                .isInstanceOf(ForbiddenException.class)
                .hasMessageContaining("只能查看自己的声誉流水");

        when(ledger.findByUser(eq(7L), any())).thenReturn(new PageResult<>(
                List.of(new LedgerEntry(1L, 7L, "evt-1", ReputationReason.ANSWER_ACCEPTED, 10, "ANSWER", 5L, NOW)),
                1, 1, 10));
        PageResult<LedgerEntryView> own = service.ledger(7L, SELF, new PageRequest(1, 10));
        assertThat(own.items()).hasSize(1);
        assertThat(own.items().get(0).reason()).isEqualTo("ANSWER_ACCEPTED");
        assertThat(own.items().get(0).reasonLabel()).isEqualTo("回答被采纳");
        assertThat(own.items().get(0).delta()).isEqualTo(10);
        assertThat(own.total()).isEqualTo(1);

        PageResult<LedgerEntryView> byAdmin = service.ledger(7L, ADMIN, new PageRequest(2, 10));
        assertThat(byAdmin.items()).hasSize(1);
        assertThat(byAdmin.total()).isEqualTo(1);
    }
}
