package bigloo.lib.srfi230;

import java.util.concurrent.atomic.AtomicReference;
import bigloo.foreign;

public class AtomicPair {
    private final AtomicReference<Object[]> val;

    public AtomicPair(Object car, Object cdr) {
        val = new AtomicReference<>(new Object[]{car, cdr});
    }

    public Object ref() {
        Object[] cur = val.get();
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
        return cur[0];
    }

    public void set(Object car, Object cdr) {
        val.set(new Object[]{car, cdr});
    }

    public Object swap(Object car, Object cdr) {
        Object[] old = val.getAndSet(new Object[]{car, cdr});
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, old[1]);
        return old[0];
    }

    public Object compareAndSwap(Object expCar, Object expCdr, Object desCar, Object desCdr) {
        Object[] cur;
        do {
            cur = val.get();
            if (cur[0] != expCar || cur[1] != expCdr) {
                foreign.BGL_MVALUES_NUMBER_SET(2);
                foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
                return cur[0];
            }
        } while (!val.compareAndSet(cur, new Object[]{desCar, desCdr}));
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
        return cur[0];
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicPair;
    }
}
