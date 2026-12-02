namespace QaSmoke;

public sealed class Calc
{
    public int Multiply(int a, int b) => a * b;

    public int Square(int value) => Multiply(value, value);
}
