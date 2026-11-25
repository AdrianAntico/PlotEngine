"""histogram_bins counts supplied values. Histogram still does not bin by itself."""
import plotengine as pe


def test_equal_width_bins_include_the_maximum_and_keep_every_finite_value():
    frame = pe.histogram_bins([0, 1, 2, 3, 4], bins=2)
    assert frame["count"].sum() == 5
    assert frame["lower"][0] == 0
    assert frame["upper"][-1] == 4
    assert frame["closure"].to_list() == ["[)", "[]"]


def test_a_single_value_is_one_bin():
    frame = pe.histogram_bins([2.5, 2.5], bins=4)
    assert frame.height == 1
    assert frame["count"][0] == 2
