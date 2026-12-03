package com.campusoverflow.shared.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;

class GuardTest {

    @Test
    void acceptsTextInsideBoundsAndStripsWhitespace() {
        String value = Guard.requireText("  合法标题  ", 3, 40, "QA-TITLE", "标题");
        assertThat(value).isEqualTo("合法标题");
    }

    @Test
    void rejectsBlankText() {
        assertThatThrownBy(() -> Guard.requireText("   ", 1, 10, "QA-TITLE", "标题"))
                .isInstanceOf(BusinessRuleException.class)
                .hasMessageContaining("标题不能为空")
                .extracting(e -> ((BusinessRuleException) e).code()).isEqualTo("QA-TITLE");
        assertThatThrownBy(() -> Guard.requireText(null, 1, 10, "QA-TITLE", "标题"))
                .isInstanceOf(BusinessRuleException.class);
    }

    @Test
    void rejectsTextShorterThanMinimum() {
        assertThatThrownBy(() -> Guard.requireText("ab", 3, 10, "QA-TITLE", "标题"))
                .isInstanceOf(BusinessRuleException.class)
                .hasMessageContaining("当前 2");
    }

    @Test
    void rejectsTextLongerThanMaximumCountingCodePoints() {
        String emoji = "🙂".repeat(6);
        assertThatThrownBy(() -> Guard.requireText(emoji, 1, 5, "QA-TITLE", "标题"))
                .isInstanceOf(BusinessRuleException.class)
                .hasMessageContaining("当前 6");
    }

    @Test
    void requireNonNullPassesValueThrough() {
        assertThat(Guard.requireNonNull("ok", "QA-NULL", "内容")).isEqualTo("ok");
        assertThatThrownBy(() -> Guard.requireNonNull(null, "QA-NULL", "内容"))
                .isInstanceOf(BusinessRuleException.class)
                .hasMessageContaining("内容不能为空");
    }

    @Test
    void businessRuleExceptionMapsTo422() {
        BusinessRuleException e = new BusinessRuleException("QA-TITLE", "标题过短");
        assertThat(e.code()).isEqualTo("QA-TITLE");
        assertThat(e.suggestedStatus()).isEqualTo(422);
        assertThat(e.getMessage()).isEqualTo("标题过短");
        assertThat(e).isInstanceOf(DomainException.class);
    }

    @Test
    void otherDomainExceptionsCarryTheirStatus() {
        assertThat(new ConflictException("ID-DUP", "重复注册").suggestedStatus()).isEqualTo(409);
        assertThat(new ForbiddenException("ID-NO", "无权").suggestedStatus()).isEqualTo(403);
        assertThat(new NotFoundException("ID-404", "不存在").suggestedStatus()).isEqualTo(404);
        assertThat(new ConflictException("ID-DUP", "重复注册").code()).isEqualTo("ID-DUP");
    }
}
