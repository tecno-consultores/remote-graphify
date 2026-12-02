package qasmoke;

public final class Calc {
    public int add(int a, int b) {
        return a + b;
    }

    public int addThree(int a, int b, int c) {
        return add(add(a, b), c);
    }
}
