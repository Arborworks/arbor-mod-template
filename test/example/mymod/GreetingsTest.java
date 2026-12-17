package example.mymod;

/** A plain main() test (no JUnit): throws when a check fails. scripts/unit-test.sh runs every *Test class. */
public final class GreetingsTest {
    private static void eq(String expected, String actual) {
        if (!expected.equals(actual)) throw new AssertionError("expected \"" + expected + "\" but got \"" + actual + "\"");
    }

    public static void main(String[] args) {
        eq("Welcome, Steve!", Greetings.line("Welcome", "Steve"));
        eq("Hi, Alex!", Greetings.line("  Hi ", "Alex"));
        eq("Welcome, Alex!", Greetings.line("", "Alex"));
        eq("Welcome, Alex!", Greetings.line("   ", "Alex"));
        eq("Welcome, Alex!", Greetings.line(null, "Alex"));
        System.out.println("GreetingsTest: ok");
    }
}
