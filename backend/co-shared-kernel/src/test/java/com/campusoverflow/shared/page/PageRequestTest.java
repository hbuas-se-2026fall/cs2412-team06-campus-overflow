package com.campusoverflow.shared.page;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.List;
import org.junit.jupiter.api.Test;

class PageRequestTest {

    @Test
    void clampsPageToOneAndSizeIntoRange() {
        assertThat(new PageRequest(0, 0)).isEqualTo(new PageRequest(1, 1));
        assertThat(new PageRequest(-5, 200)).isEqualTo(new PageRequest(1, PageRequest.MAX_SIZE));
        assertThat(new PageRequest(3, 20)).isEqualTo(new PageRequest(3, 20));
    }

    @Test
    void computesZeroBasedOffset() {
        assertThat(new PageRequest(1, 10).offset()).isZero();
        assertThat(new PageRequest(3, 10).offset()).isEqualTo(20);
    }

    @Test
    void resultCopiesItemsAndMapsThem() {
        PageResult<String> page = new PageResult<>(List.of("a", "b"), 3, 2, 2);
        assertThat(page.items()).containsExactly("a", "b");
        assertThatThrownBy(() -> page.items().add("c"))
                .isInstanceOf(UnsupportedOperationException.class);

        PageResult<Integer> mapped = page.map(String::length);
        assertThat(mapped.items()).containsExactly(1, 1);
        assertThat(mapped.total()).isEqualTo(3);
        assertThat(mapped.page()).isEqualTo(2);
        assertThat(mapped.size()).isEqualTo(2);
    }

    @Test
    void emptyAndTotalPages() {
        PageResult<String> empty = PageResult.empty(1, 10);
        assertThat(empty.items()).isEmpty();
        assertThat(empty.total()).isZero();
        assertThat(empty.totalPages()).isZero();

        assertThat(new PageResult<>(List.of("x"), 100, 1, 20).totalPages()).isEqualTo(5);
        assertThat(new PageResult<>(List.of("x"), 41, 1, 20).totalPages()).isEqualTo(3);
        assertThat(new PageResult<>(List.of("x"), 5, 1, 0).totalPages()).isZero();
    }
}
