package bigloo.lib.srfi230;

import java.util.concurrent.atomic.AtomicLong;

public class AtomicFxbox {
    private final AtomicLong val;

    public AtomicFxbox(long initial) { val = new AtomicLong(initial); }

    public long ref() { return val.get(); }
    public void set(long v) { val.set(v); }
    public long swap(long v) { return val.getAndSet(v); }

    public long compareAndSwap(long expected, long desired) {
        return val.compareAndExchange(expected, desired);
    }

    public long addFetch(long v) { return val.getAndAdd(v); }
    public long subFetch(long v) { return val.getAndAdd(-v); }

    public long andFetch(long v) {
        long prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev & v));
        return prev;
    }

    public long iorFetch(long v) {
        long prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev | v));
        return prev;
    }

    public long xorFetch(long v) {
        long prev;
        do { prev = val.get(); } while (!val.compareAndSet(prev, prev ^ v));
        return prev;
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicFxbox;
    }
}
