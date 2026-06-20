package bigloo.lib.srfi230;

import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;
import static bigloo.lib.srfi230.Atomic.RELAXED;
import static bigloo.lib.srfi230.Atomic.ACQUIRE;
import static bigloo.lib.srfi230.Atomic.RELEASE;;

public class AtomicBox {
    private volatile Object val;
    private static final VarHandle VH;

    static {
        try {
            VH = MethodHandles.lookup().findVarHandle(AtomicBox.class, "val", Object.class);
        } catch (Exception e) { throw new ExceptionInInitializerError(e); }
    }

    public AtomicBox(Object initial) { val = initial; }

    public Object ref(int order) {
        return switch (order) {
            case RELAXED -> VH.getOpaque(this);
            case ACQUIRE -> VH.getAcquire(this);
            default -> VH.getVolatile(this);
        };
    }

    public void set(Object v, int order) {
        switch (order) {
            case RELAXED -> VH.setOpaque(this, v);
            case RELEASE -> VH.setRelease(this, v);
            default -> VH.setVolatile(this, v);
        }
    }

    public Object swap(Object v, int order) {
        return (Object) VH.getAndSet(this, v);
    }

    public Object compareAndSwap(Object expected, Object desired, int order) {
        return switch (order) {
            case ACQUIRE -> VH.compareAndExchangeAcquire(this, expected, desired);
            case RELEASE -> VH.compareAndExchangeRelease(this, expected, desired);
            default -> VH.compareAndExchange(this, expected, desired);
        };
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicBox;
    }
}
