package bigloo.lib.srfi230;

import java.lang.invoke.MethodHandles;
import java.lang.invoke.VarHandle;
import static bigloo.lib.srfi230.Atomic.RELAXED;
import static bigloo.lib.srfi230.Atomic.ACQUIRE;
import static bigloo.lib.srfi230.Atomic.RELEASE;;

public class AtomicFlag {
    private volatile int val;
    private static final VarHandle VH;

    static {
        try {
            VH = MethodHandles.lookup().findVarHandle(AtomicFlag.class, "val", int.class);
        } catch (Exception e) { throw new ExceptionInInitializerError(e); }
    }

    public boolean testAndSet(int order) {
        return (int) VH.getAndSet(this, 1) != 0;
    }

    public void clear(int order) {
        switch (order) {
            case RELAXED -> VH.setOpaque(this, 0);
            case RELEASE -> VH.setRelease(this, 0);
            default -> VH.setVolatile(this, 0);
        }
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicFlag;
    }
}
