package bigloo.lib.srfi230;

import java.util.concurrent.atomic.AtomicInteger;

public class AtomicFxbox {
    private final AtomicInteger val;

    public AtomicFxbox(int initial) { val = new AtomicInteger(initial); }

    public int ref() { return val.get(); }
    public void set(int v) { val.set(v); }
    public int swap(int v) { return val.getAndSet(v); }

    public int compareAndSwap(int expected, int desired) {
        return val.compareAndExchange(expected, desired);
    }

    public int addFetch(int v) { return val.getAndAdd(v); }
    public int subFetch(int v) { return val.getAndAdd(-v); }

    public int andFetch(int v) {
        int prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev & v));
        return prev;
    }

    public int iorFetch(int v) {
        int prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev | v));
        return prev;
    }

    public int xorFetch(int v) {
        int prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev ^ v));
        return prev;
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicFxbox;
    }
}
