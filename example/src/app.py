"""Python AST sample for sinfallas/remote-graphify."""


def compute_tax(amount: int) -> int:
    return (amount * 15) // 100


def total_with_tax(amount: int) -> int:
    return amount + compute_tax(amount)
