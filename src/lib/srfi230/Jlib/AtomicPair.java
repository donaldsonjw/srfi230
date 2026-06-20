package bigloo.lib.srfi230;

import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;
import static bigloo.lib.srfi230.Atomic.RELAXED;
import static bigloo.lib.srfi230.Atomic.ACQUIRE;
import static bigloo.lib.srfi230.Atomic.RELEASE;;
import bigloo.foreign;

public class AtomicPair {
    private volatile Object[] val;
    private static final VarHandle VH;

    static {
        try {
            VH = MethodHandles.lookup().findVarHandle(AtomicPair.class, "val", Object[].class);
        } catch (Exception e) { throw new ExceptionInInitializerError(e); }
    }

    public AtomicPair(Object car, Object cdr) {
        val = new Object[]{car, cdr};
    }

    public Object ref(int order) {
        Object[] cur = (Object[]) switch (order) {
            case RELAXED -> VH.getOpaque(this);
            case ACQUIRE -> VH.getAcquire(this);
            default -> VH.getVolatile(this);
        };
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
        return cur[0];
    }

    public void set(Object car, Object cdr, int order) {
        Object[] nv = new Object[]{car, cdr};
        switch (order) {
            case RELAXED -> VH.setOpaque(this, nv);
            case RELEASE -> VH.setRelease(this, nv);
            default -> VH.setVolatile(this, nv);
        }
    }

    public Object swap(Object car, Object cdr, int order) {
        Object[] old = (Object[]) VH.getAndSet(this, new Object[]{car, cdr});
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, old[1]);
        return old[0];
    }

    public Object compareAndSwap(Object expCar, Object expCdr, Object desCar, Object desCdr, int order) {
        Object[] cur;
        do {
            cur = (Object[]) VH.getVolatile(this);
            if (cur[0] != expCar || cur[1] != expCdr) {
                foreign.BGL_MVALUES_NUMBER_SET(2);
                foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
                return cur[0];
            }
        } while (!VH.compareAndSet(this, cur, new Object[]{desCar, desCdr}));
        foreign.BGL_MVALUES_NUMBER_SET(2);
        foreign.BGL_MVALUES_VAL_SET(1, cur[1]);
        return cur[0];
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicPair;
    }
}
