package com.campusoverflow.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class ActorTest {

    @Test
    void adminFlag() {
        assertThat(new Actor(1, "管理员", Role.ADMIN).isAdmin()).isTrue();
        assertThat(new Actor(2, "学生", Role.STUDENT).isAdmin()).isFalse();
    }

    @Test
    void teacherOrAdminFlag() {
        assertThat(new Actor(1, "教师", Role.TEACHER).isTeacherOrAdmin()).isTrue();
        assertThat(new Actor(1, "管理员", Role.ADMIN).isTeacherOrAdmin()).isTrue();
        assertThat(new Actor(1, "助教", Role.TA).isTeacherOrAdmin()).isFalse();
        assertThat(new Actor(1, "学生", Role.STUDENT).isTeacherOrAdmin()).isFalse();
    }

    @Test
    void identityComparison() {
        Actor actor = new Actor(42, "张同学", Role.STUDENT);
        assertThat(actor.is(42)).isTrue();
        assertThat(actor.is(43)).isFalse();
        assertThat(actor.userId()).isEqualTo(42);
        assertThat(actor.displayName()).isEqualTo("张同学");
    }

    @Test
    void roleLabels() {
        assertThat(Role.values()).hasSize(4);
        assertThat(Role.STUDENT.label()).isEqualTo("学生");
        assertThat(Role.TA.label()).isEqualTo("助教");
        assertThat(Role.TEACHER.label()).isEqualTo("教师");
        assertThat(Role.ADMIN.label()).isEqualTo("管理员");
    }
}
