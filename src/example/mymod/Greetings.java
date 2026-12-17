package example.mymod;

/** The pure part of the mod: no Arbor types, so a unit test can run it without a server. */
final class Greetings {
    static final String DEFAULT = "Welcome";

    private Greetings() {}

    /** "Welcome, Steve!". A blank greeting in the config falls back to the default. */
    static String line(String greeting, String who) {
        String word = greeting == null || greeting.isBlank() ? DEFAULT : greeting.strip();
        return word + ", " + who + "!";
    }
}
