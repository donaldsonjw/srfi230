package bigloo.lib.srfi230;

import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;
import static bigloo.lib.srfi230.Atomic.RELAXED;
import static bigloo.lib.srfi230.Atomic.ACQUIRE;
import static bigloo.lib.srfi230.Atomic.RELEASE;;

public class AtomicFxbox {
    private volatile int val;
    private static final VarHandle VH;

    static {
        try {
            VH = MethodHandles.lookup().findVarHandle(AtomicFxbox.class, "val", int.class);
        } catch (Exception e) { throw new ExceptionInInitializerError(e); }
    }

    public AtomicFxbox(int initial) { val = initial; }

    public int ref(int order) {
        return (int) switch (order) {
            case RELAXED -> VH.getOpaque(this);
            case ACQUIRE -> VH.getAcquire(this);
            default -> VH.getVolatile(this);
        };
    }

    public void set(int v, int order) {
        switch (order) {
            case RELAXED -> VH.setOpaque(this, v);
            case RELEASE -> VH.setRelease(this, v);
            default -> VH.setVolatile(this, v);
        }
    }

    public int swap(int v, int order) {
        return (int) VH.getAndSet(this, v);
    }

    public int compareAndSwap(int expected, int desired, int order) {
        return (int) switch (order) {
            case ACQUIRE -> VH.compareAndExchangeAcquire(this, expected, desired);
            case RELEASE -> VH.compareAndExchangeRelease(this, expected, desired);
            default -> VH.compareAndExchange(this, expected, desired);
        };
    }

    public int addFetch(int v, int order) { return (int) VH.getAndAdd(this, v); }
    public int subFetch(int v, int order) { return (int) VH.getAndAdd(this, -v); }

    public int andFetch(int v, int order) { return (int) VH.getAndBitwiseAnd(this, v); }
    public int iorFetch(int v, int order) { return (int) VH.getAndBitwiseOr(this, v); }
    public int xorFetch(int v, int order) { return (int) VH.getAndBitwiseXor(this, v); }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicFxbox;
    }
}
