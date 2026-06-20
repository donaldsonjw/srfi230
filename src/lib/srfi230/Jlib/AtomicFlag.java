package bigloo.lib.srfi230;

import java.util.concurrent.atomic.AtomicBoolean;

public class AtomicFlag {
    private final AtomicBoolean val = new AtomicBoolean(false);

    public boolean testAndSet() {
        return val.getAndSet(true);
    }

    public void clear() {
        val.set(false);
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicFlag;
    }
}
