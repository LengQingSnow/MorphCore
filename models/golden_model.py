"""Independent arithmetic reference for MorphCore's signed PE modes."""

from collections.abc import Sequence


def _as_signed(raw: int, width: int) -> int:
    limit = 1 << width
    if type(raw) is not int or not 0 <= raw < limit:
        raise ValueError(f"Expected a raw {width}-bit encoding, got {raw!r}")
    if raw >= limit // 2:
        return raw - limit
    return raw


def int4_dot(a: Sequence[int], b: Sequence[int]) -> int:
    """Return the signed dot product of four pairs of raw 4-bit lanes."""
    if len(a) != 4 or len(b) != 4:
        raise ValueError("INT4 dot product requires four lanes per operand")
    return sum(
        _as_signed(left, 4) * _as_signed(right, 4) for left, right in zip(a, b)
    )


def int8_product(a: int, b: int) -> int:
    """Return the signed product of two raw 8-bit operands."""
    return _as_signed(a, 8) * _as_signed(b, 8)


def int16_product(a: int, b: int) -> int:
    """Return the signed product of two raw 16-bit operands."""
    return _as_signed(a, 16) * _as_signed(b, 16)
